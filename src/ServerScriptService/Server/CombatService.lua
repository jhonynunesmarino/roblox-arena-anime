local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local DataService = require(script.Parent.DataService)
local Ragdoll = require(script.Parent.Ragdoll)
local GamepassService = require(script.Parent.GamepassService)
local Progression = require(script.Parent.ProgressionService)

local Combat = {}
local states = {}

-- Creates the authoritative combat state for a player.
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
            cooldowns = {},
            awakeningUntil = 0,
            rateAt = os.clock(),
            rateCount = 0,
            stunnedUntil = 0,
            lastCombatAt = -math.huge,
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

    return targets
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
    local reward = math.floor(25 * GamepassService.CoinMultiplier(attacker))
    data.Coins = math.min(Config.MaxCoins, data.Coins + reward)
    local missionReward, missionProgress = Progression.RecordKO(attacker)
    task.spawn(Progression.UpdateGlobalKOs, attacker, data.KOs)
    if missionReward and missionReward > 0 then
        remote:FireClient(attacker, "Message", "Missão concluída! +" .. missionReward .. " moedas.")
    else
        remote:FireClient(attacker, "MissionProgress", missionProgress, Config.MissionKOGoal)
    end
    attacker:SetAttribute("RoundKOs", (attacker:GetAttribute("RoundKOs") or 0) + 1)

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
end

-- Applies validated damage, block/parry rules, and one-time KO credit.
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
    local finalDamage = amount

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
    if os.clock() < attackerState.awakeningUntil then
        local kit = Config.Characters[attacker:GetAttribute("SelectedCharacter") or "Kael"]
        finalDamage *= kit.Awakening.DamageMultiplier
    end

    if finalDamage > 0 then
        local previousHealth = humanoid.Health
        humanoid:TakeDamage(finalDamage)
        if humanoid.Health < previousHealth then
            local awakeningGain = math.max(1, math.floor(finalDamage * 0.65))
            if GamepassService.HasPass(attacker, "FastAwakening") then
                awakeningGain = math.floor(awakeningGain * 1.5)
            end
            Combat.AddAwakening(attacker, awakeningGain)
            local now = os.clock()
            attackerState.lastCombatAt = now
            if targetState then
                targetState.lastCombatAt = now
            end
        end

        if humanoid.Health <= 0 then
            awardKO(attacker, targetModel, remote)
        end
    end

    if knockback and knockback > 0 and finalDamage > 0 then
        targetRoot.AssemblyLinearVelocity = direction * knockback + Vector3.new(0, knockback * 0.2, 0)
    end

    if ragdollDuration and finalDamage > 0 then
        Ragdoll.Apply(targetModel, ragdollDuration)
    end

    burst(remote, targetRoot.Position, Color3.fromRGB(115, 195, 255), 3.2)
    return true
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
    if now < state.stunnedUntil then
        return
    end

    local characterId = player:GetAttribute("SelectedCharacter") or "Kael"
    local kit = Config.Characters[characterId] or Config.Characters.Kael

    if action == "Block" then
        local wantsBlock = payload.enabled == true
        if not wantsBlock then
            stopBlock(player, character, state, false)
            return
        end

        if state.block or now < state.blockBrokenUntil then
            return
        end

        state.block = true
        state.blockAt = now
        state.blockStartedAt = now
        state.blockToken += 1
        local blockToken = state.blockToken
        character:SetAttribute("Blocking", true)
        character:SetAttribute("BlockBroken", false)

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
        for _, target in ipairs(targetsInBox(
            player,
            root.CFrame * CFrame.new(0, 0, -4.7),
            Vector3.new(8, 6, 10)
        )) do
            if damage(
                player,
                target,
                kit.M1Damage + (state.combo == 4 and 5 or 0),
                state.combo == 4 and 62 or 16,
                state.combo == 4 and 0.85 or nil,
                remote
            ) then
                hits += 1
            end
        end

        remote:FireClient(player, "Combo", state.combo)
        if hits > 0 then
            effect(remote, "Hitstop", root.Position, kit.Accent, 1, 0.08)
        end
    elseif action == "Dash" then
        if now - state.dashAt < Config.DashCooldown or state.block then
            return
        end

        state.dashAt = now
        local look = root.CFrame.LookVector
        root.AssemblyLinearVelocity = Vector3.new(
            look.X * 82,
            math.max(root.AssemblyLinearVelocity.Y, 9),
            look.Z * 82
        )
        burst(remote, root.Position, kit.Accent, 5)
        remote:FireClient(player, "DashCooldown", Config.DashCooldown)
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

        if skill.Shape == "Heal" then
            humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + skill.Heal)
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
                damage(player, target, skill.Damage, skill.Knockback, 0.7, remote)
            end
        elseif skill.Shape == "Box" then
            local frame = root.CFrame * CFrame.new(0, 0, -skill.Range / 2)
            effect(remote, "Slash", frame.Position, kit.Accent, skill.Range, 0.25)
            for _, target in ipairs(targetsInBox(player, frame, skill.Size)) do
                damage(player, target, skill.Damage, skill.Knockback, 0.8, remote)
            end
        elseif skill.Shape == "Radius" then
            effect(remote, "Wave", root.Position, kit.Accent, skill.Radius * 2, 0.35)
            for _, target in ipairs(targetsInRadius(player, root.Position, skill.Radius)) do
                damage(player, target, skill.Damage, skill.Knockback, 0.8, remote)
            end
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

        task.delay(kit.Awakening.Duration, function()
            if character.Parent then
                character:SetAttribute("Awakened", false)
            end
        end)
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
    state.blockStartedAt = 0
    state.blockToken += 1

    local character = player.Character
    if character then
        character:SetAttribute("Blocking", false)
        character:SetAttribute("BlockBroken", false)
    end
end

-- Clears player state when they leave the server.
Players.PlayerRemoving:Connect(function(player)
    states[player] = nil
end)

return Combat
