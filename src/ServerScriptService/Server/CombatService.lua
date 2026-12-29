local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.GameConfig)
local DataService = require(script.Parent.DataService)
local Ragdoll = require(script.Parent.Ragdoll)
local GamepassService = require(script.Parent.GamepassService)
local Progression = require(script.Parent.ProgressionService)
local Cosmetics = require(script.Parent.CosmeticService)
local ArenaBuilder = require(script.Parent.ArenaBuilder)
local Combat = {}
local states = {}
local activeRuleZones = {}
local activeDomainSession = nil
local domainSequence = 0

-- Creates the authoritative combat state for a player.

-- Per-player authoritative combat state.

local function stateFor(player)
    if not states[player] then
        states[player] = {
        lastM1 = 0,
        combo = 0,
        comboAt = 0,
        dashAt = 0,
        block = false,
        blockAt = 0,
        blockStartedAt = 0,
        blockBrokenUntil = 0,
        blockToken = 0,
        blockStamina = 100,
        blockRegenToken = 0,
        evasiveUntil = 0,
        cooldowns = {},
        awakeningUntil = 0,
        barrierUntil = 0,
        voiceAt = 0,
        yunaWeapon = 0,
        ruleZoneUntil = 0,
        ruleZoneCenter = nil,
        ruleZoneRadius = 0,
        rulePenaltyAt = 0,
        daichiHealAt = 0,
        weakTargetId = nil,
        weakUntil = 0,
        frameCount = 0,
        frameTargetAt = {},
        puppetUntil = 0,
        puppetModel = nil,
        puppetLastStrike = 0,
        rateAt = os.clock(),
        rateCount = 0,
        stunnedUntil = 0,
        lastCombatAt = -math.huge,
        evasion = Config.EvasionMax,
        lastEvasionAt = os.clock(),
        specialAt = 0,
        ultimateAt = 0,
        killstreak = 0,
        }
    end
    return states[player]
end

-- Returns the living character, root part, and humanoid.

local function parts(player)
    local character = player.Character
    if not character then
        return
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not root or not humanoid or humanoid.Health <= 0 then
        return
    end
    return character, root, humanoid
end

-- Validates a target model and resolves its player, if any.

local function validTarget(attacker, model)
    if not model or model == attacker.Character then
        return
    end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local root = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not root or humanoid.Health <= 0 then
        return
    end
    local targetPlayer = Players:GetPlayerFromCharacter(model)
    if targetPlayer == attacker then
        return
    end
    return humanoid, root, targetPlayer
end

-- Sends a visual-only effect to clients.

local function effect(remote, kind, position, color, size, duration)
    remote:FireAllClients("FX", kind, position, color, size, duration or 0.25)
end

-- Sends a short impact burst.

local function burst(remote, position, color, size)
    effect(remote, "Burst", position, color, size, 0.3)
end

-- Finds unique character models inside a server-side box.

local function targetsInBox(attacker, frame, size)
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances = { attacker.Character }
    local seen = {}
    for _, part in ipairs(workspace:GetPartBoundsInBox(frame, size, overlap)) do
        local model = part:FindFirstAncestorOfClass("Model")
        if model and not seen[model] and validTarget(attacker, model) then
            seen[model] = true
        end
    end
    local targets = {}
    for model in pairs(seen) do
        table.insert(targets, model)
    end
    return targets
end

-- Finds living players inside a server-side radius.

local function targetsInRadius(attacker, center, radius)
    local targets = {}
    for _, targetPlayer in ipairs(Players:GetPlayers()) do
        if targetPlayer ~= attacker and targetPlayer.Character then
            local root = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            local humanoid = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0
            and (root.Position - center).Magnitude <= radius then
                table.insert(targets, targetPlayer.Character)
            end
        end
    end

    -- Training dummies share the same server-side radius hit detection.
    local overlap = OverlapParams.new()
    overlap.FilterType = Enum.RaycastFilterType.Exclude
    overlap.FilterDescendantsInstances = { attacker.Character }
    local seenDummies = {}
    for _, part in ipairs(workspace:GetPartBoundsInRadius(center, radius, overlap)) do
        local model = part:FindFirstAncestorOfClass("Model")
        if model and model:GetAttribute("TrainingDummy") and not seenDummies[model]
        and validTarget(attacker, model) then
            seenDummies[model] = true
            table.insert(targets, model)
        end
    end
    return targets
end

-- Rejects movement destinations outside playable arena floors.

local function validArenaPosition(character, position, extraIgnore)
    if typeof(position) ~= "Vector3" then
        return false
    end
    local inCityBounds = position.X >= -130 and position.X <= 950
    and position.Z >= -500 and position.Z <= 500
    if not inCityBounds or position.Y < -2 or position.Y > 110 then
        return false
    end
    local arena = workspace:FindFirstChild("EclipseArena")
    if not arena then
        return false
    end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = extraIgnore and { character, extraIgnore } or { character }
    local floorHit = workspace:Raycast(position + Vector3.new(0, 8, 0), Vector3.new(0, -22, 0), params)
    return floorHit ~= nil and floorHit.Instance:IsDescendantOf(arena)
    and position.Y >= floorHit.Position.Y + 1.5 and position.Y <= floorHit.Position.Y + 9
end

-- Awards one KO and a capped coin reward from server-owned data.

local function awardKO(attacker, defeatedCharacter, remote)
    if defeatedCharacter:GetAttribute("KOCounted") then
        return
    end
    defeatedCharacter:SetAttribute("KOCounted", true)
    if not attacker:GetAttribute("DataReady") then
        return
    end
    local data = DataService.Get(attacker)
    if not data then
        return
    end
    data.KOs += 1
    Cosmetics.AwardKO(attacker, remote)
    local reward = math.floor(25 * GamepassService.CoinMultiplier(attacker))
    data.Coins = math.min(Config.MaxCoins, data.Coins + reward)
    local missionReward, missionProgress = Progression.RecordKO(attacker)
    task.spawn(Progression.UpdateGlobalKOs, attacker, data.KOs)
    if missionReward and missionReward > 0 then
        remote:FireClient(attacker, "Message", "Missão concluída! +" .. missionReward .. " moedas.")
    else
        remote:FireClient(attacker, "MissionProgress", missionProgress, Config.MissionKOGoal)
    end
    Combat.AddAwakening(attacker, 15)
    attacker:SetAttribute("RoundKOs", (attacker:GetAttribute("RoundKOs") or 0) + 1)
    local state = stateFor(attacker)
    state.killstreak += 1
    attacker:SetAttribute("Killstreak", state.killstreak)
    attacker:SetAttribute("LastCombatAt", os.clock())
    if state.killstreak == 3 or state.killstreak == 5 or state.killstreak % 10 == 0 then
        remote:FireAllClients("Killstreak", attacker.DisplayName, state.killstreak, attacker.UserId)
    end
    local stats = attacker:FindFirstChild("leaderstats")
    if stats then
        local kos = stats:FindFirstChild("KOs")
        local coins = stats:FindFirstChild("Coins")
        if kos then
            kos.Value = data.KOs
        end
        if coins then
            coins.Value = data.Coins
        end
    end
end

-- Stops blocking and optionally applies the server-side break cooldown.

local function stopBlock(player, character, state, broken)
    state.block = false
    state.blockToken += 1
    if broken then
        state.blockBrokenUntil = os.clock() + Config.BlockBreakCooldown
    end
    if character and character.Parent then
        character:SetAttribute("Blocking", false)
        if broken then
            character:SetAttribute("BlockBroken", true)
        end
    end
    if broken then
        task.delay(Config.BlockBreakCooldown, function()
            if character and character.Parent then
                character:SetAttribute("BlockBroken", false)
            end
        end)
    end
    state.blockRegenToken += 1
    local regenToken=state.blockRegenToken
    task.spawn(function()
        while states[player]==state and not state.block and state.blockRegenToken==regenToken
        and state.blockStamina<100 do
            task.wait(.1)
            state.blockStamina=math.min(100,state.blockStamina+2.2)
            if character and character.Parent then character:SetAttribute("BlockStamina",state.blockStamina) end
        end
    end)
end

-- Applies validated damage, block/parry rules, and one-time KO credit.

-- Server-side hit validation, damage, and combat feedback.

local function damage(attacker, targetModel, amount, knockback, ragdollDuration, remote)
    local humanoid, targetRoot, targetPlayer = validTarget(attacker, targetModel)
    if not humanoid then
        return false
    end
    local attackerRoot = attacker.Character and attacker.Character:FindFirstChild("HumanoidRootPart")
    if not attackerRoot then
        return false
    end
    local delta = targetRoot.Position - attackerRoot.Position
    local direction = delta.Magnitude > 0 and delta.Unit or attackerRoot.CFrame.LookVector
    local targetState = targetPlayer and stateFor(targetPlayer)
    if targetState and targetState.evasiveUntil and targetState.evasiveUntil>os.clock() then
        burst(remote,targetRoot.Position,Color3.fromRGB(135,225,255),4)
        return false
    end
    local finalDamage = amount
    if targetState and targetState.barrierUntil > os.clock() then
        finalDamage *= 0.35
    end
    if targetState and targetState.block and targetRoot.CFrame.LookVector:Dot(-direction) > 0.1 then
        if os.clock() - targetState.blockAt <= Config.ParryWindow then
            local attackerState = stateFor(attacker)
            attackerState.stunnedUntil = os.clock() + 0.75
            finalDamage = 0
            burst(remote, targetRoot.Position, Color3.fromRGB(255, 245, 150), 8)
            remote:FireClient(targetPlayer, "Parry")
            remote:FireClient(attacker, "Parried")
        else
            finalDamage *= Config.BlockDamageMultiplier
        end
    end
    local attackerState = stateFor(attacker)
    for _, zone in ipairs(activeRuleZones) do
        if zone.owner ~= attacker and zone.expires > os.clock() and attackerRoot
        and (attackerRoot.Position - zone.center).Magnitude <= zone.radius
        and os.clock() - attackerState.rulePenaltyAt >= 1 then
            attackerState.rulePenaltyAt = os.clock()
            local attackerHumanoid = attacker.Character and attacker.Character:FindFirstChildOfClass("Humanoid")
            if attackerHumanoid then
                attackerHumanoid:TakeDamage(math.max(2, attackerHumanoid.MaxHealth * 0.045))
            end
            remote:FireClient(attacker, "Message", "Regra violada: a zona cobra seu preço!")
            break
        end
    end
    if attackerState.weakTargetId ~= nil and attackerState.weakTargetId == (targetPlayer and targetPlayer.UserId or
        targetModel:GetAttribute("CombatTargetId"))
    and attackerState.weakUntil > os.clock() then
        finalDamage *= 1.55
        if targetState then
            targetState.block = false
        end
        targetModel:SetAttribute("BlockBroken", true)
        attackerState.weakTargetId = nil
        attackerState.weakUntil = 0
        burst(remote,targetRoot.Position,Color3.fromRGB(255,150,105),10)
    end
    if os.clock() < attackerState.awakeningUntil then
        local kit = Config.Characters[attacker:GetAttribute("SelectedCharacter") or "Kaito"]
        finalDamage *= kit.Awakening.DamageMultiplier
    end
    if finalDamage > 0 then
        local previousHealth = humanoid.Health
        humanoid:TakeDamage(finalDamage)
        if humanoid.Health < previousHealth then
            if finalDamage >= 10 then
                ArenaBuilder.DamageAt(targetRoot.Position, finalDamage)
            end
            local hitKit=Config.Characters[attacker:GetAttribute("SelectedCharacter") or "Kaito"] or Config.Characters.Kaito
            remote:FireAllClients("HitConfirmed", targetRoot.Position, math.floor(finalDamage),
            targetPlayer and targetPlayer.UserId or 0, attacker.UserId, hitKit.Accent)
            local awakeningGain = math.max(1, math.floor(finalDamage * 0.65))
            awakeningGain = math.floor(awakeningGain * GamepassService.AwakeningMultiplier(attacker))
            Combat.AddAwakening(attacker, awakeningGain)
            local now = os.clock()
            attackerState.lastCombatAt = now
            attacker:SetAttribute("LastCombatAt", now)
            if targetPlayer then
                targetPlayer:SetAttribute("LastCombatAt", now)
            end
            attackerState.evasion = math.min(Config.EvasionMax, attackerState.evasion + Config.EvasionRegenPerHit)
            attackerState.lastEvasionAt = now
            if targetState then
                targetState.lastCombatAt = now
                targetState.lastEvasionAt = now
            end
        end
        if humanoid.Health <= 0 and not targetModel:GetAttribute("TrainingDummy") then
            awardKO(attacker, targetModel, remote)
        end
    end
    if knockback and knockback > 0 and finalDamage > 0 then
        targetRoot.AssemblyLinearVelocity = direction * knockback * 1.15 + Vector3.new(0, knockback * 0.26, 0)
    end
    if ragdollDuration and finalDamage > 0 then
        Ragdoll.Apply(targetModel, math.min(1.8, ragdollDuration + (finalDamage >= 18 and 0.15 or 0.05)))
    end
    burst(remote, targetRoot.Position, Color3.fromRGB(115, 195, 255), 3.2)
    return true
end

-- Returns every participant to the exact saved city pivot, including early owner exits.

local function finishDomainSession(session,remote)
    if not session or session.finished then
        return
    end
    session.finished=true
    for participant,record in pairs(session.participants) do
        if participant.Parent and participant.Character==record.character and record.character.Parent then
            local humanoid=record.character:FindFirstChildOfClass("Humanoid")
            local root=record.character:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health>0 then
                record.character:PivotTo(record.returnPivot+Vector3.new(0,4,0))
                if root then
                    root.AssemblyLinearVelocity=Vector3.zero
                    root.AssemblyAngularVelocity=Vector3.zero
                end
            end
        end
    end
    if session.model and session.model.Parent then
        session.model:Destroy()
    end
    if activeDomainSession==session then
        activeDomainSession=nil
    end
    remote:FireAllClients("DomainEnd")
end

-- Enforces the RemoteEvent request rate on the server.

local function rateAllowed(player)
    local state = stateFor(player)
    local now = os.clock()
    if now - state.rateAt > Config.RemoteWindow then
        state.rateAt = now
        state.rateCount = 0
    end
    state.rateCount += 1
    return state.rateCount <= Config.RemoteRate * Config.RemoteWindow
end

-- Handles combat intents; all hit and cooldown decisions remain server-side.

function Combat.Handle(player, action, payload, remote)
    if typeof(action) ~= "string" or typeof(payload) ~= "table" or not rateAllowed(player) then
        return
    end
    local character, root, humanoid = parts(player)
    if not character then
        return
    end
    local state = stateFor(player)
    local now = os.clock()
    local evasionElapsed = math.max(0, now - state.lastEvasionAt)
    state.evasion = math.min(Config.EvasionMax, state.evasion + evasionElapsed * Config.EvasionRegenPerSecond)
    state.lastEvasionAt = now
    if now < state.stunnedUntil then
        return
    end
    local characterId = player:GetAttribute("SelectedCharacter") or "Kaito"
    local kit = Config.Characters[characterId] or Config.Characters.Kaito
    if action == "Block" then
        local wantsBlock = payload.enabled == true
        if not wantsBlock then
            stopBlock(player, character, state, false)
            return
        end
        if state.block or now < state.blockBrokenUntil or state.blockStamina<18 then
            return
        end
        state.blockRegenToken += 1
        state.block = true
        state.blockAt = now
        state.blockStartedAt = now
        state.blockToken += 1
        local blockToken = state.blockToken
        character:SetAttribute("Blocking", true)
        character:SetAttribute("BlockBroken", false)
        character:SetAttribute("BlockStamina",state.blockStamina)
        task.spawn(function()
            while states[player]==state and state.block and state.blockToken==blockToken do
                task.wait(.1)
                state.blockStamina=math.max(0,state.blockStamina-3.5)
                character:SetAttribute("BlockStamina",state.blockStamina)
                if state.blockStamina<=0 then
                    stopBlock(player,character,state,true)
                    break
                end
            end
        end)
        task.delay(Config.BlockMaxDuration, function()
            if states[player] == state and state.block and state.blockToken == blockToken then
                stopBlock(player, character, state, true)
            end
        end)
        return
    end
    if action == "M1" then
        if now - state.lastM1 < Config.M1Cooldown or state.block then
            return
        end
        state.lastM1 = now
        if now - state.comboAt > Config.ComboReset then
            state.combo = 0
        end
        state.combo = state.combo % 4 + 1
        state.comboAt = now
        local hits = 0
        local humanoidState = humanoid:GetState()
        local verticalSpeed = root.AssemblyLinearVelocity.Y
        local finisher = state.combo == 4
        local finisherType = "Knockback"
        if finisher and (humanoidState == Enum.HumanoidStateType.Freefall or verticalSpeed < -5) then
            finisherType = "Downslam"
        elseif finisher and (humanoidState == Enum.HumanoidStateType.Jumping or verticalSpeed > 5) then
            finisherType = "Uppercut"
        end
        local attackFrame = root.CFrame * CFrame.new(0, finisherType == "Downslam" and -1.5 or 0, -4.7)
        for _, target in ipairs(targetsInBox(player, attackFrame, Vector3.new(8, 7, 11))) do
            local m1Damage = kit.M1Damage + (finisher and 5 or 0)
            if characterId == "Kenta" and math.random() < 0.2 then
                m1Damage *= 1.65
                burst(remote, root.Position, Color3.fromRGB(255, 211, 72), 8)
                remote:FireClient(player, "Message", "CRÍTICO DOURADO!")
            end
            local hit = damage(player,target,m1Damage,finisher and 62 or 16,finisher and 0.85 or nil,remote)
            if hit then
                hits += 1
                local targetRoot = target:FindFirstChild("HumanoidRootPart")
                if finisher and targetRoot then
                    if finisherType == "Uppercut" then
                        targetRoot.AssemblyLinearVelocity = root.CFrame.LookVector * 16 + Vector3.new(0, 72, 0)
                    elseif finisherType == "Downslam" then
                        targetRoot.AssemblyLinearVelocity = Vector3.new(0, -85, 0)
                    else
                        targetRoot.AssemblyLinearVelocity = root.CFrame.LookVector * 70 + Vector3.new(0, 18, 0)
                    end
                end
            end
        end
        if finisher then
            ArenaBuilder.DamageAt(root.Position + root.CFrame.LookVector * 5, 22)
            remote:FireAllClients("Finisher", player.DisplayName, finisherType, root.Position, kit.Accent)
        end
        remote:FireClient(player, "Combo", state.combo)
        remote:FireAllClients("M1Swing", player.UserId, state.combo, finisherType, kit.Accent)
        if hits > 0 then
            effect(remote, "Hitstop", root.Position, kit.Accent, 1, 0.08)
        end
    elseif action == "Dash" then
        if state.block then
            return
        end
        if now - state.dashAt < Config.DashCooldown then
            return
        end

        -- A dash can cancel ragdoll, but consumes a server-owned evasion reserve.
        if humanoid.PlatformStand or character:GetAttribute("Ragdolled") then
            if state.evasion < Config.EvasionCancelCost then
                remote:FireClient(player, "Message", "Evasão insuficiente para cancelar o ragdoll.")
                return
            end
            state.evasion -= Config.EvasionCancelCost
            Ragdoll.Cancel(character)
        end
        local moveDirection = humanoid.MoveDirection
        local direction = moveDirection.Magnitude > 0.1 and moveDirection.Unit or root.CFrame.LookVector
        direction = Vector3.new(direction.X, 0, direction.Z)
        if direction.Magnitude < 0.1 then
            direction = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
        end
        direction = direction.Unit
        local facingDot = direction:Dot(root.CFrame.LookVector)
        local isForwardDash = facingDot > 0.55
        local dashSpeed = isForwardDash and 82 or 68
        local destination = root.Position + direction * (isForwardDash and 14 or 11)
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Exclude
        rayParams.FilterDescendantsInstances = { character }
        local obstruction = workspace:Raycast(root.Position + Vector3.new(0, 1.5, 0), destination - root.Position, rayParams)
        if obstruction or not validArenaPosition(character, destination) then
            remote:FireClient(player, "Message", "Dash bloqueado: obstáculo ou limite da arena.")
            return
        end
        state.dashAt = now
        state.evasiveUntil = now + 0.22
        root.AssemblyLinearVelocity = Vector3.new(direction.X * dashSpeed,
        math.max(root.AssemblyLinearVelocity.Y, isForwardDash and 8 or 2), direction.Z * dashSpeed)
        if isForwardDash and now - (state.frontDashAt or 0) >= Config.FrontDashCooldown then
            state.frontDashAt = now
            local frame = root.CFrame * CFrame.new(0, 0, -5)
            for _, target in ipairs(targetsInBox(player, frame, Vector3.new(7, 6, 10))) do
                damage(player, target, Config.FrontDashDamage, 48, 0.55, remote)
            end
        end
        burst(remote, root.Position, kit.Accent, 5)
        remote:FireClient(player, "DashCooldown", Config.DashCooldown)
        remote:FireClient(player, "Evasion", state.evasion, Config.EvasionMax)
    elseif action == "Skill" then
        local slot = tonumber(payload.slot)
        if not slot or slot % 1 ~= 0 or slot < 1 or slot > 4 or state.block then
            return
        end
        local skill = kit.Skills[slot]
        if now - (state.cooldowns[slot] or 0) < skill.Cooldown then
            return
        end
        state.cooldowns[slot] = now
        remote:FireClient(player, "SkillCooldown", slot, skill.Cooldown)
        local awakened = now < state.awakeningUntil
        local powerMultiplier = awakened and 1.65 or 1
        local skillDamage = skill.Damage * powerMultiplier
        local skillColor = skill.Color or kit.Accent
        if skill.Shape == "Heal" then
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + skill.Heal * powerMultiplier)
            burst(remote, root.Position, kit.Accent, 10)
        elseif skill.Shape == "Projectile" then
            local origin = root.Position + root.CFrame.LookVector * 4
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances = { character }
            local hit = workspace:Raycast(origin, root.CFrame.LookVector * skill.Range, rayParams)
            local point = hit and hit.Position or origin + root.CFrame.LookVector * skill.Range
            effect(remote, "Beam", origin, kit.Accent, (point - origin).Magnitude, 0.22)
            burst(remote, point, kit.Accent, 8)
            for _, target in ipairs(targetsInRadius(player, point, 8)) do
                damage(player, target, skillDamage, skill.Knockback * powerMultiplier, awakened and 1.1 or 0.7, remote)
            end
        elseif skill.Shape == "Box" then
            local frame = root.CFrame * CFrame.new(0, 0, -skill.Range / 2)
            effect(remote, "Slash", frame.Position, kit.Accent, skill.Range, 0.25)
            for _, target in ipairs(targetsInBox(player, frame, skill.Size)) do
                damage(player, target, skillDamage, skill.Knockback * powerMultiplier, awakened and 1.1 or 0.8, remote)
            end
        elseif skill.Shape == "TeleportStrike" then
            local nearestTarget
            local nearestDistance = skill.Range
            for _, target in ipairs(targetsInRadius(player, root.Position, skill.Range)) do
                local targetRoot = target:FindFirstChild("HumanoidRootPart")
                local offset = targetRoot and targetRoot.Position - root.Position
                local distance = offset and offset.Magnitude or math.huge
                if targetRoot and distance < nearestDistance and distance > 2
                and root.CFrame.LookVector:Dot(offset.Unit) > 0.2 then
                    nearestTarget = target
                    nearestDistance = distance
                end
            end
            if nearestTarget then
                local targetRoot = nearestTarget:FindFirstChild("HumanoidRootPart")
                local destination = targetRoot.Position - targetRoot.CFrame.LookVector * 3
                local rayParams = RaycastParams.new()
                rayParams.FilterType = Enum.RaycastFilterType.Exclude
                rayParams.FilterDescendantsInstances = { character, nearestTarget }
                local obstruction = workspace:Raycast(root.Position + Vector3.new(0, 1.5, 0), destination - root.Position, rayParams)
                if not obstruction and validArenaPosition(character, destination, nearestTarget) then
                    character:SetAttribute("ServerTeleportAt", os.clock())
                    root.CFrame = CFrame.lookAt(destination, targetRoot.Position)
                    effect(remote, "Burst", root.Position, kit.Accent, 7, 0.2)
                    effect(remote, "Burst", targetRoot.Position, kit.Accent, 9, 0.25)
                    damage(player, nearestTarget, skillDamage, skill.Knockback * powerMultiplier, 0.85, remote)
                else
                    burst(remote, root.Position, kit.Accent, 4)
                    remote:FireClient(player, "Message", "Passo das Sombras bloqueado.")
                end
            else
                burst(remote, root.Position, kit.Accent, 4)
            end
        elseif skill.Shape == "Radius" then
            effect(remote, "Wave", root.Position, skillColor, skill.Radius * (awakened and 2.8 or 2), .35)
            for _, target in ipairs(targetsInRadius(player, root.Position, skill.Radius)) do
                damage(player,target,skillDamage,skill.Knockback*powerMultiplier,awakened and 1.1 or .8,remote)
            end
        elseif skill.Shape == "Pull" or skill.Shape == "Repel" then
            for _,target in ipairs(targetsInRadius(player,root.Position,skill.Radius)) do
                local tr=target:FindFirstChild("HumanoidRootPart")
                if tr then
                    local offset=root.Position-tr.Position
                    local direction=offset.Magnitude>.1 and offset.Unit or root.CFrame.LookVector
                    if skill.Shape=="Repel" then
                        direction=-direction
                    end
                    tr.AssemblyLinearVelocity=direction*skill.Knockback+Vector3.new(0,skill.Shape=="Pull" and 12 or 20,0)
                end
                damage(player,target,skillDamage,0,.65,remote)
            end
            effect(remote,skill.Shape=="Pull" and "Wave" or "Burst",root.Position,skillColor,skill.Radius*2,.4)
        elseif skill.Shape == "VoiceCommand" then
            if now - state.voiceAt < 3.5 then
                humanoid:TakeDamage(math.max(2, humanoid.MaxHealth * .025))
                remote:FireClient(player,"Message","Sua garganta está sobrecarregada!")
            end
            state.voiceAt = now
            for _,target in ipairs(targetsInRadius(player,root.Position,skill.Radius)) do
                if skill.Command=="Freeze" then
                    local targetPlayer=Players:GetPlayerFromCharacter(target)
                    if targetPlayer then
                        stateFor(targetPlayer).stunnedUntil=math.max(stateFor(targetPlayer).stunnedUntil,now+1.15)
                    end
                end
                damage(player,target,skillDamage,skill.Knockback,.4,remote)
                local tr=target:FindFirstChild("HumanoidRootPart")
                if tr and skill.Command=="Push" then
                    tr.AssemblyLinearVelocity=root.CFrame.LookVector*skill.Knockback+Vector3.new(0,18,0)
                end
            end
            effect(remote,"Wave",root.Position,skillColor,skill.Radius*2,.45)
        elseif skill.Shape == "WeaponStyle" then
            state.yunaWeapon = (state.yunaWeapon or 0) + 1
            local style=skill.Weapon
            if style=="Arsenal" then
                style=({"Lança","Katana","Bastão"})[(state.yunaWeapon-1)%3+1]
            end
            local range=style=="Lança" and 18 or style=="Katana" and 12 or 15
            local size=style=="Lança" and Vector3.new(6,7,range) or style=="Katana" and Vector3.new(9,7,range) or Vector3.new(12,6,range)
            local frame=root.CFrame*CFrame.new(0,0,-range/2)
            local oldWeapon=character:FindFirstChild("YunaWeaponVisual")
            if oldWeapon then
                oldWeapon:Destroy()
            end
            local weapon=Instance.new("Folder")
            weapon.Name="YunaWeaponVisual"
            weapon.Parent=character
            local blade=Instance.new("Part")
            blade.Name=style
            blade.Anchored=false
            blade.CanCollide=false
            blade.CanTouch=false
            blade.Massless=true
            blade.Material=Enum.Material.Neon
            blade.Color=skillColor
            blade.Size=style=="Lança" and Vector3.new(.18,.18,5.8) or style=="Katana" and Vector3.new(.16,3.8,.2) or Vector3.new(.22,4.4,.22)
            local hand=character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm") or root
            blade.CFrame=hand.CFrame*CFrame.new(0,-.8,-1.5)*(style=="Lança" and CFrame.Angles(math.rad(90),0,0) or CFrame.new())
            blade.Parent=weapon
            local weld=Instance.new("WeldConstraint")
            weld.Part0=hand
            weld.Part1=blade
            weld.Parent=blade
            game:GetService("Debris"):AddItem(weapon,2.5)
            effect(remote,"Slash",frame.Position,skillColor,range,.28)
            remote:FireClient(player,"Message","Arma equipada: "..style.." • sequência "..tostring(state.yunaWeapon))
            for _,target in ipairs(targetsInBox(player,frame,size)) do
                damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.7,remote)
            end
        elseif skill.Shape == "Gamble" then
            local critical=math.random() < (skill.CriticalChance or .25)
            local final=skillDamage*(critical and 1.8 or 1)
            if critical then
                burst(remote,root.Position,Color3.fromRGB(255,211,72),11)
                remote:FireClient(player,"Message","Aposta premiada: crítico dourado!")
            end
            local frame=root.CFrame*CFrame.new(0,0,-skill.Range/2)
            for _,target in ipairs(targetsInBox(player,frame,Vector3.new(12,8,skill.Range))) do
                damage(player,target,final,skill.Knockback*powerMultiplier,.8,remote)
            end
            effect(remote,"Burst",root.Position,critical and Color3.fromRGB(255,211,72) or skillColor,critical and 13 or 7,.35)
        elseif skill.Shape == "Chaos" then
            local mode=skill.Mode=="Random" and math.random(1,3) or skill.Mode
            if mode==1 or mode=="Teleport" then
                local destination=root.Position+root.CFrame.RightVector*math.random(-9,9)+root.CFrame.LookVector*math.random(-7,7)
                if validArenaPosition(character,destination) then
                    character:SetAttribute("ServerTeleportAt",os.clock())
                    root.CFrame=CFrame.new(destination, destination+root.CFrame.LookVector)
                end
                burst(remote,root.Position,skillColor,8)
            elseif mode==2 or mode=="Burst" then
                local center=root.Position+root.CFrame.LookVector*7
                burst(remote,center,skillColor,13)
                for _,target in ipairs(targetsInRadius(player,center,11)) do
                    damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.6,remote)
                end
            else
                local nearest,nearestDistance
                for _,target in ipairs(targetsInRadius(player,root.Position,skill.Range)) do
                    local tr=target:FindFirstChild("HumanoidRootPart")
                    local d=tr and (tr.Position-root.Position).Magnitude or math.huge
                    if d<(nearestDistance or math.huge) then
                        nearest,nearestDistance=target,d
                    end
                end
                if nearest then
                    local tr=nearest:FindFirstChild("HumanoidRootPart")
                    local destination=root.CFrame
                    if tr and validArenaPosition(character,tr.Position,nearest) and validArenaPosition(nearest,root.Position,character) then
                        local old=root.CFrame
                        character:SetAttribute("ServerTeleportAt",os.clock())
                        nearest:SetAttribute("ServerTeleportAt",os.clock())
                        root.CFrame=CFrame.new(tr.Position+Vector3.new(0,0,3),tr.Position)
                        tr.CFrame=old
                    end
                    damage(player,nearest,skillDamage,skill.Knockback,.6,remote)
                end
            end
        elseif skill.Shape == "RuleZone" then
            state.ruleZoneUntil=now+(skill.Duration or 7)
            state.ruleZoneCenter=root.Position
            state.ruleZoneRadius=skill.Radius
            local ruleEntry={center=root.Position,radius=skill.Radius,expires=now+(skill.Duration or 7),owner=player}
            table.insert(activeRuleZones,ruleEntry)
            task.delay(skill.Duration or 7,function() for i,zone in ipairs(activeRuleZones) do
                    if zone==ruleEntry then
                        table.remove(activeRuleZones,i)
                        break
                    end
                end
            end)
            local zone=Instance.new("Part")
            zone.Name="HinaRuleCircle"
            zone.Shape=Enum.PartType.Cylinder
            zone.Size=Vector3.new(.25,skill.Radius*2,skill.Radius*2)
            zone.CFrame=CFrame.new(root.Position+Vector3.new(0,.2,0))*CFrame.Angles(0,0,math.rad(90))
            zone.Anchored=true
            zone.CanCollide=false
            zone.CanTouch=false
            zone.Material=Enum.Material.Neon
            zone.Color=skillColor
            zone.Transparency=.68
            zone.Parent=workspace
            game:GetService("Debris"):AddItem(zone,skill.Duration or 7)
            remote:FireAllClients("Special",player.DisplayName,"Círculo de Conduta",root.Position,skillColor)
        elseif skill.Shape == "LavaPool" then
            local center=root.Position+root.CFrame.LookVector*7
            local pool=Instance.new("Part")
            pool.Name="EclipseLavaPool"
            pool.Shape=Enum.PartType.Cylinder
            pool.Size=Vector3.new(.6,skill.Radius*2,skill.Radius*2)
            pool.CFrame=CFrame.new(center+Vector3.new(0,-2.2,0))*CFrame.Angles(0,0,math.rad(90))
            pool.Anchored=true
            pool.CanCollide=false
            pool.Material=Enum.Material.Neon
            pool.Color=skillColor
            pool.Transparency=.25
            pool.Parent=workspace
            game:GetService("Debris"):AddItem(pool,skill.Duration or 3)
            task.spawn(function() local finish=os.clock()+(skill.Duration or 3)
                while pool.Parent and os.clock()<finish do
                    for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                        damage(player,target,skill.TickDamage or 4,0,.1,remote)
                    end
                    task.wait(1)
                end
            end)
            burst(remote,center,skillColor,skill.Radius)
        elseif skill.Shape == "IceWall" then
            local center=root.Position+root.CFrame.LookVector*(skill.Radius*.55)
            local wall=Instance.new("Part")
            wall.Name="YukiIceWall"
            wall.Size=Vector3.new(skill.Radius*1.7,10,1.4)
            wall.CFrame=CFrame.lookAt(center+Vector3.new(0,4,0),center+root.CFrame.LookVector)
            wall.Anchored=true
            wall.CanCollide=true
            wall.Material=Enum.Material.Ice
            wall.Color=skillColor
            wall.Transparency=.22
            wall.Parent=workspace
            game:GetService("Debris"):AddItem(wall,skill.Duration or 4)
            burst(remote,center,skillColor,10)
            for _,target in ipairs(targetsInRadius(player,center,5)) do
                damage(player,target,skillDamage,skill.Knockback,.3,remote)
            end
        elseif skill.Shape == "FreezeField" or skill.Shape == "RootSnare" then
            local center=root.Position+root.CFrame.LookVector*5
            effect(remote,"Wave",center,skillColor,skill.Radius*2,.35)
            for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                damage(player,target,skillDamage,skill.Knockback,.3,remote)
                local tp=Players:GetPlayerFromCharacter(target)
                if tp then
                    local ts=stateFor(tp)
                    ts.stunnedUntil=math.max(ts.stunnedUntil,now+(skill.Duration or 1))
                end
            end
        elseif skill.Shape == "DrainBloom" then
            local center=root.Position+root.CFrame.LookVector*5
            local flower=Instance.new("Part")
            flower.Name="FloraDrainBloom"
            flower.Shape=Enum.PartType.Ball
            flower.Size=Vector3.new(3,3,3)
            flower.CFrame=CFrame.new(center)
            flower.Anchored=true
            flower.CanCollide=false
            flower.Material=Enum.Material.Neon
            flower.Color=skillColor
            flower.Parent=workspace
            game:GetService("Debris"):AddItem(flower,skill.Duration or 3)
            task.spawn(function() local finish=os.clock()+(skill.Duration or 3)
                while flower.Parent and os.clock()<finish do
                    local drained=0
                    for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                        if damage(player,target,skillDamage/3,0,.1,remote) then
                            drained+=1
                        end
                    end
                    humanoid.Health=math.min(humanoid.MaxHealth,humanoid.Health+(skill.Heal or 5)*math.min(drained,2))
                    task.wait(1)
                end
            end)
        elseif skill.Shape == "ElectricDash" then
            local start=root.Position
            local right=root.CFrame.RightVector
            for step=1,3 do
                local side=(step%2==0 and -1 or 1)*5
                local destination=root.Position+root.CFrame.LookVector*(skill.Range/3)+right*side
                if validArenaPosition(character,destination) then
                    root.CFrame=CFrame.lookAt(destination,destination+root.CFrame.LookVector)
                end
                for _,target in ipairs(targetsInRadius(player,root.Position,5)) do
                    damage(player,target,skillDamage/3,skill.Knockback*powerMultiplier/2,.25,remote)
                end
            end
            effect(remote,"Beam",start,skillColor,(root.Position-start).Magnitude,.25)
            burst(remote,root.Position,skillColor,8)
        elseif skill.Shape == "LightningStrike" then
            local center=root.Position+root.CFrame.LookVector*7
            effect(remote,"Beam",center+Vector3.new(0,28,0),skillColor,28,skill.Delay or .6)
            task.delay(skill.Delay or .6,function() if character.Parent then
                    burst(remote,center,skillColor,skill.Radius)
                    for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                        damage(player,target,skillDamage,skill.Knockback*powerMultiplier,1,remote)
                    end
                end
            end)
        elseif skill.Shape == "FrameStrike" then
            state.frameCount=(state.frameCount or 0)+1
            local frame=root.CFrame*CFrame.new(0,0,-skill.Range/2)
            local targets=targetsInBox(player,frame,Vector3.new(11,8,skill.Range))
            for _,target in ipairs(targets) do
                damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.35,remote)
                local tp=Players:GetPlayerFromCharacter(target)
                if tp and (state.frameCount%2==0) then
                    local ts=stateFor(tp)
                    ts.stunnedUntil=math.max(ts.stunnedUntil,now+.22)
                end
            end
            effect(remote,"Slash",frame.Position,skillColor,skill.Range,.18)
        elseif skill.Shape == "WeakPointMark" then
            local nearest,nearestDistance
            for _,target in ipairs(targetsInRadius(player,root.Position,skill.Range)) do
                local tr=target:FindFirstChild("HumanoidRootPart")
                local d=tr and (tr.Position-root.Position).Magnitude or math.huge
                if d<(nearestDistance or math.huge) then
                    nearest,nearestDistance=target,d
                end
            end
            if nearest then
                local tp=Players:GetPlayerFromCharacter(nearest)
                state.weakTargetId=tp and tp.UserId or nearest:GetAttribute("CombatTargetId")
                state.weakUntil=now+(skill.Duration or 5)
                local tr=nearest:FindFirstChild("HumanoidRootPart")
                if tr then
                    local mark=Instance.new("Part")
                    mark.Name="EclipseWeakPoint"
                    mark.Shape=Enum.PartType.Ball
                    mark.Size=Vector3.new(1.1,1.1,1.1)
                    mark.CFrame=tr.CFrame*CFrame.new(0,1.5,0)
                    mark.Anchored=true
                    mark.CanCollide=false
                    mark.Material=Enum.Material.Neon
                    mark.Color=skillColor
                    mark.Parent=workspace
                    game:GetService("Debris"):AddItem(mark,skill.Duration or 5)
                end
            end
            remote:FireClient(player,"Message",nearest and "Ponto fraco marcado!" or "Nenhum alvo no alcance.")
        elseif skill.Shape == "WeakPointStrike" or skill.Shape == "GuardBreak" then
            local frame=root.CFrame*CFrame.new(0,0,-skill.Range/2)
            for _,target in ipairs(targetsInBox(player,frame,Vector3.new(11,8,skill.Range))) do
                local tp=Players:GetPlayerFromCharacter(target)
                if skill.Shape=="GuardBreak" then
                    local ts=tp and stateFor(tp)
                    if ts then
                        ts.block=false
                    end
                    target:SetAttribute("BlockBroken",true)
                end
                damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.75,remote)
            end
        elseif skill.Shape == "Puppet" or skill.Shape == "PuppetShot" then
            if skill.Shape=="Puppet" then
                if state.puppetModel and state.puppetModel.Parent then
                    state.puppetModel:Destroy()
                end
                local model=Instance.new("Model")
                model.Name="MomoCombatPuppet"
                model.Parent=workspace
                local rootPart=Instance.new("Part")
                rootPart.Name="HumanoidRootPart"
                rootPart.Size=Vector3.new(2,2,2)
                rootPart.CFrame=root.CFrame*CFrame.new(3,0,-3)
                rootPart.CanCollide=false
                rootPart.Parent=model
                local shell=Instance.new("Part")
                shell.Name="PuppetShell"
                shell.Size=Vector3.new(3.2,3.5,2)
                shell.CFrame=rootPart.CFrame
                shell.Material=Enum.Material.Metal
                shell.Color=skillColor
                shell.CanCollide=false
                shell.Parent=model
                local weld=Instance.new("WeldConstraint")
                weld.Part0=rootPart
                weld.Part1=shell
                weld.Parent=rootPart
                local eye=Instance.new("Part")
                eye.Name="PuppetEye"
                eye.Size=Vector3.new(1.2,.3,.2)
                eye.CFrame=rootPart.CFrame*CFrame.new(0,.55,-1.05)
                eye.Material=Enum.Material.Neon
                eye.Color=Color3.new(1,1,1)
                eye.CanCollide=false
                eye.Parent=model
                local ew=Instance.new("WeldConstraint")
                ew.Part0=rootPart
                ew.Part1=eye
                ew.Parent=rootPart
                local ph=Instance.new("Humanoid")
                ph.MaxHealth=100
                ph.Health=100
                ph.WalkSpeed=20
                ph.Parent=model
                model.PrimaryPart=rootPart
                state.puppetModel=model
                state.puppetUntil=now+(skill.Duration or 8)
                game:GetService("Debris"):AddItem(model,skill.Duration or 8)
                task.spawn(function() while model.Parent and os.clock()<state.puppetUntil do
                        local nearest,dist
                        for _,candidate in ipairs(Players:GetPlayers()) do
                            if candidate~=player and candidate.Character then
                                local tr=candidate.Character:FindFirstChild("HumanoidRootPart")
                                local th=candidate.Character:FindFirstChildOfClass("Humanoid")
                                local d=tr and (tr.Position-rootPart.Position).Magnitude or math.huge
                                if th and th.Health>0 and d<42 and d<(dist or math.huge) then
                                    nearest,dist=candidate,d
                                end
                            end
                        end
                        if nearest and nearest.Character then
                            local tr=nearest.Character:FindFirstChild("HumanoidRootPart")
                            if tr then
                                ph:MoveTo(tr.Position)
                                local v=tr.Position-rootPart.Position
                                if v.Magnitude>1 then
                                    rootPart.AssemblyLinearVelocity=Vector3.new(v.Unit.X*18,rootPart.AssemblyLinearVelocity.Y,v.Unit.Z*18)
                                end
                                if dist and dist<5 and os.clock()-state.puppetLastStrike>2.2 then
                                    state.puppetLastStrike=os.clock()
                                    damage(player,nearest.Character,6,20,.2,remote)
                                end
                            end
                        end
                        task.wait(.2)
                    end
                end)
            else
                local center=root.Position+root.CFrame.LookVector*skill.Range
                effect(remote,"Beam",root.Position,skillColor,skill.Range,.3)
                for _,target in ipairs(targetsInRadius(player,center,7)) do
                    damage(player,target,skillDamage,skill.Knockback,.5,remote)
                end
            end
        elseif skill.Shape == "PiercingShot" then
            local origin=root.Position+root.CFrame.LookVector*3
            local direction=root.CFrame.LookVector*skill.Range
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={character}
            local ray=workspace:Raycast(origin,direction,params)
            local endPoint=ray and ray.Position or origin+direction
            effect(remote,"Beam",origin,skillColor,skill.Range,.3)
            local frame=CFrame.lookAt(origin+direction/2,endPoint)
            local size=Vector3.new(skill.Charged and 5 or 3,skill.Charged and 5 or 3,skill.Range)
            for _,target in ipairs(targetsInBox(player,frame,size)) do
                damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.7,remote)
            end
            burst(remote,endPoint,skillColor,skill.Charged and 12 or 6)
        elseif skill.Shape == "WaterWave" then
            local center=root.Position+root.CFrame.LookVector*6
            effect(remote,"Wave",center,skillColor,skill.Radius*2,.35)
            for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                local tr=target:FindFirstChild("HumanoidRootPart")
                if tr then
                    tr.AssemblyLinearVelocity=root.CFrame.LookVector*skill.Knockback+Vector3.new(0,12,0)
                end
                damage(player,target,skillDamage,0,.4,remote)
            end
        elseif skill.Shape == "Whirlpool" then
            local center=root.Position+root.CFrame.LookVector*7
            local pool=Instance.new("Part")
            pool.Name="KaitoTideWhirlpool"
            pool.Shape=Enum.PartType.Cylinder
            pool.Size=Vector3.new(.35,skill.Radius*2,skill.Radius*2)
            pool.CFrame=CFrame.new(center+Vector3.new(0,-2,0))*CFrame.Angles(0,0,math.rad(90))
            pool.Anchored=true
            pool.CanCollide=false
            pool.Material=Enum.Material.Neon
            pool.Color=skillColor
            pool.Transparency=.35
            pool.Parent=workspace
            game:GetService("Debris"):AddItem(pool,skill.Duration or 2.5)
            task.spawn(function() local finish=os.clock()+(skill.Duration or 2.5)
                while pool.Parent and os.clock()<finish do
                    for _,target in ipairs(targetsInRadius(player,center,skill.Radius)) do
                        local tr=target:FindFirstChild("HumanoidRootPart")
                        if tr then
                            local pull=center-tr.Position
                            if pull.Magnitude>1 then
                                tr.AssemblyLinearVelocity=pull.Unit*25+Vector3.new(0,5,0)
                            end
                        end
                        damage(player,target,skillDamage/3,0,.1,remote)
                    end
                    task.wait(.7)
                end
            end)
        elseif skill.Shape == "Barrier" then
            state.barrierUntil=now+(skill.Duration or 2.5)
            local shield=Instance.new("Part")
            shield.Name="RenjiroShortBarrier"
            shield.Shape=Enum.PartType.Ball
            shield.Size=Vector3.new(15,15,15)
            shield.CFrame=root.CFrame
            shield.Anchored=true
            shield.CanCollide=false
            shield.Material=Enum.Material.ForceField
            shield.Color=skillColor
            shield.Transparency=.72
            shield.Parent=workspace
            game:GetService("Debris"):AddItem(shield,skill.Duration or 2.5)
            burst(remote,root.Position,skillColor,12)
        elseif skill.Shape == "DelayedRadius" then
            local center,radius=root.Position,skill.Radius
            effect(remote,"Wave",center,skillColor,radius*2,skill.Delay or .7)
            task.delay(skill.Delay or .7,function()
                if not character.Parent then
                    return
                end
                burst(remote,center,skillColor,radius)
                for _,target in ipairs(targetsInRadius(player,center,radius)) do
                    damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.9,remote)
                end
            end)
        elseif skill.Shape == "DelayedProjectile" then
            local origin=root.Position+root.CFrame.LookVector*4
            local params=RaycastParams.new()
            params.FilterType=Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances={character}
            local hit=workspace:Raycast(origin,root.CFrame.LookVector*skill.Range,params)
            local point=hit and hit.Position or origin+root.CFrame.LookVector*skill.Range
            effect(remote,"Beam",origin,skillColor,(point-origin).Magnitude,skill.Delay or .9)
            task.delay(skill.Delay or .9,function()
                if not character.Parent then
                    return
                end
                burst(remote,point,skillColor,12)
                for _,target in ipairs(targetsInRadius(player,point,8)) do
                    damage(player,target,skillDamage,skill.Knockback*powerMultiplier,.8,remote)
                end
            end)
        elseif skill.Shape == "Summon" then
            local creature=Instance.new("Model")
            creature.Name=skill.Creature=="Crow" and "EclipseShadowCrow" or "EclipseShadowWolf"
            creature.Parent=workspace
            local sr=Instance.new("Part")
            sr.Name="HumanoidRootPart"
            sr.Size=Vector3.new(1.6,1.6,2)
            sr.Transparency=1
            sr.CanCollide=true
            sr.CFrame=root.CFrame*CFrame.new(2,1,-4)
            sr.Parent=creature
            local body=Instance.new("Part")
            body.Name="Torso"
            body.Size=skill.Creature=="Crow" and Vector3.new(2.2,1.1,2.2) or Vector3.new(2.6,1.5,3.4)
            body.Color=skillColor:Lerp(Color3.new(0,0,0),.45)
            body.Material=Enum.Material.Neon
            body.CanCollide=false
            body.CFrame=sr.CFrame
            body.Parent=creature
            local w=Instance.new("WeldConstraint")
            w.Part0=sr
            w.Part1=body
            w.Parent=sr
            local head=Instance.new("Part")
            head.Name="Head"
            head.Shape=Enum.PartType.Ball
            head.Size=Vector3.new(1.2,1.2,1.2)
            head.Color=skillColor
            head.Material=Enum.Material.Neon
            head.CanCollide=false
            head.CFrame=sr.CFrame*CFrame.new(0,.2,-1.35)
            head.Parent=creature
            local hw=Instance.new("WeldConstraint")
            hw.Part0=sr
            hw.Part1=head
            hw.Parent=sr
            if skill.Creature=="Crow" then
                for side=-1,1,2 do
                    local wing=Instance.new("Part")
                    wing.Name="ShadowWing"
                    wing.Size=Vector3.new(1.5,.18,1)
                    wing.Color=skillColor
                    wing.Material=Enum.Material.Neon
                    wing.CanCollide=false
                    wing.CFrame=sr.CFrame*CFrame.new(side*1.2,0,0)
                    wing.Parent=creature
                    local ww=Instance.new("WeldConstraint")
                    ww.Part0=sr
                    ww.Part1=wing
                    ww.Parent=sr
                end
            end
            local ch=Instance.new("Humanoid")
            ch.MaxHealth=1
            ch.Health=1
            ch.WalkSpeed=skill.Creature=="Crow" and 25 or 19
            ch.Parent=creature
            creature.PrimaryPart=sr
            game:GetService("Debris"):AddItem(creature,7)
            task.spawn(function()
                local expires,lastStrike=os.clock()+6,0
                while creature.Parent and ch.Health>0 and os.clock()<expires do
                    local nearest,nearestDistance
                    for _,candidate in ipairs(Players:GetPlayers()) do
                        if candidate~=player and candidate.Character then
                            local cr=candidate.Character:FindFirstChild("HumanoidRootPart")
                            local hum=candidate.Character:FindFirstChildOfClass("Humanoid")
                            if cr and hum and hum.Health>0 then
                                local d=(cr.Position-sr.Position).Magnitude
                                if d<42 and (not nearestDistance or d<nearestDistance) then
                                    nearest,nearestDistance=candidate,d
                                end
                            end
                        end
                    end
                    if nearest and nearest.Character then
                        local tr=nearest.Character:FindFirstChild("HumanoidRootPart")
                        if tr then
                            ch:MoveTo(tr.Position)
                            local travel = tr.Position - sr.Position
                            if travel.Magnitude > 1 then
                                local flat = Vector3.new(travel.X, 0, travel.Z).Unit
                                sr.AssemblyLinearVelocity = Vector3.new(flat.X * ch.WalkSpeed, sr.AssemblyLinearVelocity.Y, flat.Z * ch.WalkSpeed)
                            end
                            if nearestDistance<=5 and os.clock()-lastStrike>=1.15 then
                                lastStrike=os.clock()
                                damage(player,nearest.Character,skillDamage*.45,skill.Knockback,.35,remote)
                            end
                        end
                    end
                    task.wait(.25)
                end
                if creature.Parent then
                    creature:Destroy()
                end
            end)
            burst(remote,sr.Position,skillColor,6)
        end
    elseif action == "Awaken" then
        if state.block or now < state.awakeningUntil
        or (character:GetAttribute("Awakening") or 0) < Config.AwakeningThreshold then
            return
        end
        character:SetAttribute("Awakening", 0)
        state.awakeningUntil = now + kit.Awakening.Duration
        character:SetAttribute("Awakened", true)
        burst(remote, root.Position, kit.Accent, 20)
        remote:FireAllClients("AwakeningAura", player.UserId, kit.Accent, kit.Awakening.Duration)
        remote:FireClient(player, "Awakened", kit.Awakening.Name)
        if kit.Awakening.HealPerSecond then
            task.spawn(function()
                local finish=state.awakeningUntil
                while character.Parent and os.clock()<finish and state.awakeningUntil==finish do
                    local liveHumanoid=character:FindFirstChildOfClass("Humanoid")
                    if liveHumanoid and liveHumanoid.Health>0 then
                        liveHumanoid.Health=math.min(liveHumanoid.MaxHealth,liveHumanoid.Health+kit.Awakening.HealPerSecond)
                    end
                    task.wait(1)
                end
            end)
        end
        task.delay(kit.Awakening.Duration, function()
            if character.Parent and state.awakeningUntil <= os.clock() then
                character:SetAttribute("Awakened", false)
            end
        end)
    elseif action == "Special" then
        if state.block or now - (state.specialAt or 0) < Config.SpecialCooldown then
            return
        end
        state.specialAt = now
        local special = kit.Special
        if special.CriticalChance and math.random() < special.CriticalChance then
            special = table.clone(special)
            special.Damage *= 1.8
            burst(remote,root.Position,Color3.fromRGB(255,211,72),12)
        end
        if special.Heal then
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + special.Heal)
        end
        effect(remote, "Wave", root.Position, kit.Accent, special.Radius * 2.5, 0.55)
        remote:FireAllClients("Special", player.DisplayName, special.Name, root.Position, kit.Accent)
        for _, target in ipairs(targetsInRadius(player, root.Position, special.Radius)) do
            damage(player, target, special.Damage * (now < state.awakeningUntil and 1.5 or 1),
            58, 0.9, remote)
        end
        remote:FireClient(player, "SpecialCooldown", Config.SpecialCooldown)
    elseif action == "Ultimate" then
        if state.block or activeDomainSession ~= nil
        or now - (state.ultimateAt or 0) < Config.UltimateCooldown
        or (character:GetAttribute("Awakening") or 0) < Config.AwakeningThreshold then
            return
        end
        state.ultimateAt = now
        character:SetAttribute("Awakening", 0)
        local ultimate = kit.Ultimate
        local color = ultimate.Color or kit.Accent
        domainSequence += 1
        local domainModel,domainCenter = ArenaBuilder.CreateDomain(ultimate.Name,color,domainSequence)
        local session={owner=player,model=domainModel,center=domainCenter,participants={},expires=now+Config.UltimateDuration,finished=false,
            remote=remote}
        activeDomainSession=session
        local nearby={}
        for _,candidate in ipairs(Players:GetPlayers()) do
            local candidateCharacter,candidateRoot,candidateHumanoid=parts(candidate)
            if candidateCharacter and candidateRoot and candidateHumanoid and
                (candidateRoot.Position-root.Position).Magnitude<=math.max(58,ultimate.Radius*2) then
                table.insert(nearby,candidate)
            end
        end
        if not table.find(nearby,player) then
            table.insert(nearby,player)
        end
        for index,participant in ipairs(nearby) do
            local participantCharacter,participantRoot=parts(participant)
            if participantCharacter and participantRoot then
                local angle=(index-1)*math.pi*2/math.max(1,#nearby)
                local offset=Vector3.new(math.cos(angle)*9,0,math.sin(angle)*9)
                session.participants[participant]={character=participantCharacter,returnPivot=participantCharacter:GetPivot()}
                participantCharacter:PivotTo(CFrame.lookAt(domainCenter+offset,domainCenter))
                participantRoot.AssemblyLinearVelocity=Vector3.zero
                participantRoot.AssemblyAngularVelocity=Vector3.zero
            end
        end
        local ruleEntry
        if ultimate.RuleDomain then
            ruleEntry={center=domainCenter,radius=68,expires=session.expires,owner=player}
            table.insert(activeRuleZones,ruleEntry)
            remote:FireAllClients("Special",player.DisplayName,"TRIBUNAL DA ÚLTIMA REGRA",domainCenter,color)
        end
        if ultimate.Jackpot then
            effect(remote,"Burst",domainCenter,Color3.fromRGB(255,211,72),ultimate.Radius*2,.9)
            remote:FireAllClients("Special",player.DisplayName,"JACKPOT DO ECLIPSE!",domainCenter,Color3.fromRGB(255,211,72))
        end
        effect(remote,"Wave",domainCenter,color,70,1)
        remote:FireAllClients("Ultimate",player.DisplayName,ultimate.Name,domainCenter,color)
        remote:FireAllClients("DomainStart",player.DisplayName,ultimate.Name,color,Config.UltimateDuration)
        for _,target in ipairs(targetsInRadius(player,domainCenter,74)) do
            damage(player,target,ultimate.Damage*(ultimate.Jackpot and 1.2 or 1),82,1.4,remote)
        end
        remote:FireClient(player,"UltimateCooldown",Config.UltimateCooldown)
        task.spawn(function()
            while activeDomainSession==session and not session.finished and os.clock()<session.expires do
                task.wait(2)
                if activeDomainSession~=session or session.finished then
                    break
                end
                local ownerCharacter=player.Character
                local ownerHumanoid=ownerCharacter and ownerCharacter:FindFirstChildOfClass("Humanoid")
                if not ownerHumanoid or ownerHumanoid.Health<=0 then
                    break
                end
                effect(remote,"Wave",domainCenter,color,64,.55)
                for participant,record in pairs(session.participants) do
                    if participant~=player and participant.Parent and participant.Character==record.character then
                        local targetRoot=record.character:FindFirstChild("HumanoidRootPart")
                        local targetHumanoid=record.character:FindFirstChildOfClass("Humanoid")
                        if targetRoot and targetHumanoid and targetHumanoid.Health>0 and (targetRoot.Position-domainCenter).Magnitude<=72 then
                            damage(player,record.character,math.max(1,targetHumanoid.MaxHealth*.018),10,.12,remote)
                        end
                    end
                end
            end
        end)
        task.delay(Config.UltimateDuration,function()
            if ruleEntry then
                for i,zone in ipairs(activeRuleZones) do
                    if zone==ruleEntry then
                        table.remove(activeRuleZones,i)
                        break
                    end
                end
            end
            finishDomainSession(session,remote)
        end)
    elseif action == "Sprint" then
        local wantsSprint = payload.enabled == true
        humanoid.WalkSpeed = wantsSprint and Config.SprintSpeed or Config.WalkSpeed
        player:SetAttribute("SprintEnabled", wantsSprint)
    end
end

-- Adds awakening charge using server-calculated values only.

function Combat.AddAwakening(player, amount)
    local character = player.Character
    if character then
        character:SetAttribute(
        "Awakening",
        math.min(Config.AwakeningThreshold, (character:GetAttribute("Awakening") or 0) + amount)
        )
    end
end

-- Allows character changes only after death, at a spawn, or after combat lockout.

function Combat.CanSwitchCharacter(player)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid or humanoid.Health <= 0 then
        return true
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        for _, spawnLocation in ipairs(workspace:GetDescendants()) do
            if spawnLocation:IsA("SpawnLocation")
            and (spawnLocation.Position - root.Position).Magnitude <= Config.SpawnSafeRadius then
                return true
            end
        end
    end
    local state = stateFor(player)
    return os.clock() - state.lastCombatAt >= Config.CharacterCombatLockout
end

-- Resets character-scoped block state when a new life begins.

function Combat.ResetCharacterState(player)
    local state = stateFor(player)
    state.block = false
    state.blockAt = 0
    state.blockStamina = 100
    state.blockRegenToken += 1
    state.evasiveUntil = 0
    state.evasion = Config.EvasionMax
    state.killstreak = 0
    state.blockStartedAt = 0
    state.blockToken += 1
    local character = player.Character
    if character then
        character:SetAttribute("Blocking", false)
        character:SetAttribute("Ragdolled", false)
        character:SetAttribute("BlockBroken", false)
        character:SetAttribute("BlockStamina", 100)
    end
end

-- Clears player state when they leave the server.

-- Tear down an active domain immediately if its owner leaves.

-- Remove departing participants so the session does not retain Player references.
Players.PlayerRemoving:Connect(function(player)
    local session = activeDomainSession
    if session then
        if session.owner == player then
            finishDomainSession(session, session.remote)
        else
            session.participants[player] = nil
        end
    end
    states[player] = nil
end)
return Combat
