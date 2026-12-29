-- Server bootstrap and authoritative routing for Eclipse Arena.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
-- Disable Roblox's automatic spawn until the complete city collision map exists.
Players.CharacterAutoLoads = false
local emergencyFloor = workspace:FindFirstChild("EclipseEmergencyBaseplate")
if not emergencyFloor then
    emergencyFloor = Instance.new("Part")
    emergencyFloor.Name = "EclipseEmergencyBaseplate"
    emergencyFloor.Anchored = true
    emergencyFloor.Size = Vector3.new(1500, 4, 1300)
    emergencyFloor.Position = Vector3.new(420, -6, 0)
    emergencyFloor.Material = Enum.Material.Concrete
    emergencyFloor.Color = Color3.fromRGB(104, 111, 119)
    emergencyFloor.Parent = workspace
end
-- Publish remotes and a safe spawn before loading project modules.
local remotes = ReplicatedStorage:FindFirstChild("EclipseRemotes")
if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "EclipseRemotes"
    remotes.Parent = ReplicatedStorage
end

local function ensureRemote(name)
    local remote = remotes:FindFirstChild(name)
    if not remote then
        remote = Instance.new("RemoteEvent")
        remote.Name = name
        remote.Parent = remotes
    end
    return remote
end

local actionRemote = ensureRemote("Action")
local notifyRemote = ensureRemote("Notify")

local emergencySpawn = workspace:FindFirstChild("EclipseEmergencySpawn")
if not emergencySpawn then
    emergencySpawn = Instance.new("SpawnLocation")
    emergencySpawn.Name = "EclipseEmergencySpawn"
    emergencySpawn.Size = Vector3.new(8, 1, 8)
    emergencySpawn.Position = Vector3.new(420, -3.5, 34)
    emergencySpawn.Anchored = true
    emergencySpawn.Neutral = true
    emergencySpawn.Enabled = true
    emergencySpawn.Parent = workspace
end

-- Report each failed dependency and restore automatic spawning on fatal bootstrap failure.
local function loadModule(label, moduleScript)
    local ok, result = pcall(require, moduleScript)
    if not ok then
        warn("[EclipseBootstrap] Falha ao carregar " .. label .. ": " .. tostring(result))
        return nil
    end
    if result == nil then
        warn("[EclipseBootstrap] " .. label .. " retornou nil.")
        return nil
    end
    return result
end

local Config = loadModule("GameConfig", ReplicatedStorage.Shared.GameConfig)
local DataService = loadModule("DataService", script.Parent.DataService)
local ArenaBuilder = loadModule("ArenaBuilder", script.Parent.ArenaBuilder)
local Combat = loadModule("CombatService", script.Parent.CombatService)
local GamepassService = loadModule("GamepassService", script.Parent.GamepassService)
local Progression = loadModule("ProgressionService", script.Parent.ProgressionService)
local Cosmetics = loadModule("CosmeticService", script.Parent.CosmeticService)

if not (Config and DataService and ArenaBuilder and Combat and GamepassService and Progression and Cosmetics) then
    warn("[EclipseBootstrap] Inicialização interrompida com segurança; spawn de emergência permanece ativo.")
    Players.CharacterAutoLoads = true
    return
end

-- Per-player cooldowns, connections, and request throttling.
local switchCooldowns = {}
local playerConnections = {}
local characterConnections = {}
local actionRate = {}
local ACTION_RATE_LIMIT = 32
local ACTION_RATE_WINDOW = 2
local movementGuard = {}
local groundMissingSince = {}
local respawnPending = {}
local worldBuildOk, worldBuildError = pcall(ArenaBuilder.Build)
if not worldBuildOk then
    warn("[EclipseWorld] ArenaBuilder.Build falhou; mantendo piso e spawn de emergência: " .. tostring(worldBuildError))
    local fallbackSpawn = workspace:FindFirstChild("EclipseEmergencySpawn")
    if not fallbackSpawn then
        fallbackSpawn = Instance.new("SpawnLocation")
        fallbackSpawn.Name = "EclipseEmergencySpawn"
        fallbackSpawn.Size = Vector3.new(8, 1, 8)
        fallbackSpawn.Position = Vector3.new(420, -3.5, 34)
        fallbackSpawn.Anchored = true
        fallbackSpawn.Neutral = true
        fallbackSpawn.Parent = workspace
    end
end
workspace:SetAttribute("EclipseWorldReady", true)
local boardOk, boardError = pcall(Progression.StartWorldBoard)
if not boardOk then warn("[EclipseWorld] Ranking visual indisponível: " .. tostring(boardError)) end
-- The city vending prompt only routes to server-owned balance, health and cooldown checks.
local city=workspace:FindFirstChild("EclipseArena")
if city then
    for _,object in ipairs(city:GetDescendants()) do
        if object:IsA("ProximityPrompt") and object.Name=="EclipseVendingPrompt" then
            object.Triggered:Connect(function(player)
                local character=player.Character
                local root=character and character:FindFirstChild("HumanoidRootPart")
                local machine=object.Parent
                if root and machine and machine:IsA("BasePart") and (root.Position-machine.Position).Magnitude<=12 then
                    Cosmetics.Handle(player,"BuySoda",{},notifyRemote)
                end
            end)
        end
    end
end

-- Disconnects every live connection in a tracked connection list.

local function disconnectAll(connections)
    if not connections then
        return
    end
    for _, connection in ipairs(connections) do
        if connection.Connected then
            connection:Disconnect()
        end
    end
end

-- Updates the replicated Coins value from the sanitized profile.

local function syncCoins(player, data)
    local stats = player:FindFirstChild("leaderstats")
    local coins = stats and stats:FindFirstChild("Coins")
    if coins then
        coins.Value = data.Coins
    end
end

-- Creates the replicated leaderboard values from the loaded profile.

local function createLeaderstats(player, data)
    local folder = Instance.new("Folder")
    folder.Name = "leaderstats"
    folder.Parent = player
    for _, statName in ipairs({ "KOs", "Deaths", "Coins" }) do
        local value = Instance.new("IntValue")
        value.Name = statName
        value.Value = data[statName]
        value.Parent = folder
    end
end

-- Picks a real collision surface from the city spawn network, preferring empty streets.
local function findStreetSpawn(player)
    local arena = workspace:FindFirstChild("EclipseArena")
    local folder = arena and arena:FindFirstChild("CitySpawnPoints")
    local candidates = folder and folder:GetChildren() or {}
    for index = #candidates, 2, -1 do
        local swap = math.random(1, index)
        candidates[index], candidates[swap] = candidates[swap], candidates[index]
    end
    local character = player and player.Character
    for _, marker in ipairs(candidates) do
        if marker:IsA("BasePart") then
            local rayParams = RaycastParams.new()
            rayParams.FilterType = Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances = { marker, character }
            local origin = marker.Position + Vector3.new(0, 32, 0)
            local hit = workspace:Raycast(origin, Vector3.new(0, -60, 0), rayParams)
            if hit and hit.Instance and hit.Instance:IsA("BasePart") and hit.Instance.CanCollide
                and (not arena or hit.Instance:IsDescendantOf(arena)) then
                local overlap = OverlapParams.new()
                overlap.FilterType = Enum.RaycastFilterType.Exclude
                overlap.FilterDescendantsInstances = { marker, hit.Instance, character }
                local standingFrame = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0))
                local obstructions = workspace:GetPartBoundsInBox(standingFrame, Vector3.new(5, 6, 5), overlap)
                local blocked = false
                for _, obstacle in ipairs(obstructions) do
                    if obstacle.CanCollide then
                        blocked = true
                        break
                    end
                end
                if not blocked then
                    local spawnPosition = hit.Position + Vector3.new(0, 3.2, 0)
                    return CFrame.lookAt(spawnPosition, spawnPosition + Vector3.new(0, 0, -1))
                end
            end
        end
    end
    -- Safe fallback stays on the permanent city baseplate, above its top face.
    local fallback = Vector3.new(420, -0.5, 0)
    return CFrame.lookAt(fallback, fallback + Vector3.new(0, 0, -1))
end

-- Adds the server-verified VIP visual and equipped title to the character.

local function applyTitle(player, character, data)
    local head = character:FindFirstChild("Head")
    local root = character:FindFirstChild("HumanoidRootPart")
    if not head then
        return
    end
    local previous = head:FindFirstChild("EclipseTitle")
    if previous then
        previous:Destroy()
    end
    local titleName = data.EquippedTitle
    player:SetAttribute("EquippedTitle", data.EquippedTitle)
    local titleColor = Color3.fromRGB(210, 210, 210)
    for _, item in ipairs(Config.Cosmetics.Titles) do
        if item.Id == titleName then
            titleName = item.Name
            titleColor = item.Color
            break
        end
    end
    local isVip = GamepassService.HasPass(player, "VIP")
    if isVip then
        titleName = "VIP • " .. titleName
        titleColor = Color3.fromRGB(255, 215, 95)
    end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EclipseTitle"
    billboard.Size = UDim2.fromOffset(118, 18)
    billboard.StudsOffset = Vector3.new(0, 3.35, 0)
    billboard.AlwaysOnTop = false
    billboard.MaxDistance = 65
    billboard.Parent = head
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = titleName
    label.TextColor3 = titleColor
    label.TextStrokeTransparency = 0.65
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 11
    label.TextScaled = false
    label.Parent = billboard
    if isVip and root and not root:FindFirstChild("EclipseVIPAura") then
        local aura = Instance.new("ParticleEmitter")
        aura.Name = "EclipseVIPAura"
        aura.Rate = 16
        aura.Lifetime = NumberRange.new(0.6, 1.1)
        aura.Speed = NumberRange.new(0.5, 2)
        aura.SpreadAngle = Vector2.new(180, 180)
        aura.Color = ColorSequence.new(Color3.fromRGB(255, 205, 80))
        aura.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.22),
        NumberSequenceKeypoint.new(1, 0),
        })
        aura.Parent = root
    end
end

-- Applies an original, server-replicated fighter silhouette and color aura.

local function applyFighterAppearance(player, character)
    local root = character:FindFirstChild("HumanoidRootPart")
    local head = character:FindFirstChild("Head")
    if not root or not head then
        return
    end
    local oldLook = character:FindFirstChild("EclipseFighterLook")
    if oldLook then oldLook:Destroy() end
    local characterId = player:GetAttribute("SelectedCharacter") or "Kaito"
    local kit = Config.Characters[characterId] or Config.Characters.Kaito
    local data = DataService.Get(player)
    local skinAccent = Cosmetics.GetSkinColor(data and data.EquippedSkin) or kit.Accent

    -- Preserve the player's Roblox avatar exactly: no BodyColors, costume parts,
    -- Highlight tint, body scaling, or clothing replacement. Only skill/aura FX tint.
    local look = Instance.new("Folder")
    look.Name = "EclipseFighterLook"
    look.Parent = character
    local previousAura = root:FindFirstChild("EclipseFighterAura")
    if previousAura then previousAura:Destroy() end
    local aura = Instance.new("ParticleEmitter")
    aura.Name = "EclipseFighterAura"
    aura.Rate = 5
    aura.Lifetime = NumberRange.new(0.45, 0.8)
    aura.Speed = NumberRange.new(0.25, 0.9)
    aura.SpreadAngle = Vector2.new(180, 180)
    aura.Color = ColorSequence.new(skinAccent)
    aura.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.18),
        NumberSequenceKeypoint.new(1, 0),
    })
    aura.LightEmission = 0.35
    aura.Parent = root
end

-- Resets character flags and connects death handling for the new life.

local function onCharacterAdded(player, character, data)
    respawnPending[player] = nil
    disconnectAll(characterConnections[player])
    characterConnections[player] = {}
    Combat.ResetCharacterState(player)
    local root = character:WaitForChild("HumanoidRootPart", 10)
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if root and humanoid then
        -- Hold the new character still while the server places it on the plaza safety floor.
        root.Anchored = true
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        character:PivotTo(findStreetSpawn(player))
        humanoid.AutoRotate = true
        humanoid.Health = humanoid.MaxHealth
        character:SetAttribute("ServerTeleportAt", os.clock())
        task.delay(1.25, function()
            if character.Parent and root.Parent then
                root.Anchored = false
                humanoid.Health = math.max(1, humanoid.Health)
            end
        end)
    end
    movementGuard[player] = root and {
    position = root.Position, cframe = root.CFrame, checkedAt = os.clock(),
    teleportAt = character:GetAttribute("ServerTeleportAt") or 0,
    } or nil
    character:SetAttribute("Awakening", 0)
    character:SetAttribute("Blocking", false)
    character:SetAttribute("BlockBroken", false)
    character:SetAttribute("KOCounted", false)
    character:SetAttribute("Ragdolled", false)
    task.delay(0.35, function()
        if character.Parent then
            applyTitle(player, character, data)
            applyFighterAppearance(player, character)
        end
    end)
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        table.insert(characterConnections[player], humanoid.Died:Connect(function()
            data.Deaths += 1
            local combatState = player:GetAttribute("Killstreak") or 0
            player:SetAttribute("Killstreak", 0)
            notifyRemote:FireAllClients("StreakEnded", player.DisplayName, combatState)
            local stats = player:FindFirstChild("leaderstats")
            local deaths = stats and stats:FindFirstChild("Deaths")
            if deaths then
                deaths.Value = data.Deaths
            end
            disconnectAll(characterConnections[player])
            characterConnections[player] = {}
            -- CharacterAutoLoads is disabled; explicitly respawn into another random street point.
            if not respawnPending[player] then
                respawnPending[player]=true
                task.delay(3, function()
                    if player.Parent then
                        local ok,err=pcall(function() player:LoadCharacterAsync() end)
                        if not ok then
                            respawnPending[player]=nil
                            warn("[EclipseSpawn] Respawn failed for "..player.Name..": "..tostring(err))
                        end
                    else
                        respawnPending[player]=nil
                    end
                end)
            end
        end))
    end
end

-- Loads the profile and initializes replicated player state.

local function onPlayerAdded(player)
    local data = DataService.Load(player)
    Cosmetics.SyncAchievements(player, notifyRemote)
    player:SetAttribute("SelectedCharacter", data.Character)
    player:SetAttribute("EquippedTitle", data.EquippedTitle)
    player:SetAttribute("IsVIP", GamepassService.HasPass(player, "VIP"))
    player:SetAttribute("EquippedSkin", data.EquippedSkin or "")
    player:SetAttribute("DataReady", true)
    createLeaderstats(player, data)
    local firstJoin = not data.TutorialSeen
    if firstJoin then
        data.TutorialSeen = true
        task.delay(2, function()
            if player.Parent then
                notifyRemote:FireClient(player, "Tutorial")
            end
        end)
    end
    task.spawn(function()
        Progression.UpdateGlobalKOs(player, data.KOs)
    end)
    playerConnections[player] = {
    player.CharacterAdded:Connect(function(character)
        onCharacterAdded(player, character, data)
    end),
    player:GetAttributeChangedSignal("EclipseRefreshAppearance"):Connect(function()
        if player.Character then
            applyFighterAppearance(player, player.Character)
        end
    end),
    }
    if player.Character then
        onCharacterAdded(player, player.Character, data)
    else
        -- Explicit load occurs only after ArenaBuilder.Build() and profile setup completed.
        task.spawn(function()
            if not player.Parent then return end
            local ok, err = pcall(function()
                player:LoadCharacterAsync()
            end)
            if not ok then
                warn("[EclipseSpawn] LoadCharacterAsync failed for " .. player.Name .. ": " .. tostring(err))
                task.delay(2, function()
                    if player.Parent and not player.Character then
                        pcall(function() player:LoadCharacterAsync() end)
                    end
                end)
            end
        end)
    end
    player:SetAttribute("Killstreak", 0)
    local topRows = Progression.GetGlobalTop()
    notifyRemote:FireClient(player, "GlobalTop", topRows)
    task.delay(1.5, function()
        if player.Parent then
            notifyRemote:FireClient(player, "ClientSettings", data.Settings)
            notifyRemote:FireClient(player, "CollectionData",
                {titles=data.OwnedTitles,emotes=data.OwnedEmotes,skins=data.OwnedSkins,flashes=data.OwnedFlashes,equippedTitle=data.EquippedTitle,
                equippedEmote=data.EquippedEmote,equippedSkin=data.EquippedSkin,equippedFlash=data.EquippedFlash})
        end
    end)
end
Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end

-- Applies validated character choices only outside active combat.

local function selectCharacter(player, payload)
    local data = DataService.Get(player)
    if not data or typeof(payload.id) ~= "string" or not Config.Characters[payload.id] then
        return
    end
    local now = os.clock()
    if now < (switchCooldowns[player] or 0) then
        notifyRemote:FireClient(player, "Message", "Aguarde para trocar de personagem.")
        return
    end
    if not Combat.CanSwitchCharacter(player) then
        notifyRemote:FireClient(player, "Message", "Troca bloqueada: aguarde 5s sem combate ou volte ao spawn.")
        return
    end
    switchCooldowns[player] = now + Config.CharacterSwitchCooldown
    data.Character = payload.id
    player:SetAttribute("SelectedCharacter", payload.id)
    if player.Character then
        applyFighterAppearance(player, player.Character)
    end
    notifyRemote:FireClient(player, "Selected", payload.id)
end

-- Processes title purchases using only server-owned prices and balances.

local function handleCosmetic(player, kind, payload)
    local data = DataService.Get(player)
    if not data or typeof(payload.id) ~= "string" then
        return
    end
    for _, item in ipairs(Config.Cosmetics.Titles) do
        if item.Id == payload.id then
            if item.RequiredKOs and data.KOs < item.RequiredKOs then
                notifyRemote:FireClient(player, "Message", "Desbloqueie com " .. item.RequiredKOs .. " KOs.")
                return
            end
            if kind == "BuyCosmetic" then
                if not table.find(data.OwnedTitles, item.Id) and data.Coins >= item.Cost then
                    data.Coins = math.max(0, data.Coins - item.Cost)
                    table.insert(data.OwnedTitles, item.Id)
                    data.EquippedTitle = item.Id
                    if player.Character then
                        applyTitle(player, player.Character, data)
                    end
                    syncCoins(player, data)
                    notifyRemote:FireClient(player, "CollectionData",
                        {titles=data.OwnedTitles,emotes=data.OwnedEmotes,skins=data.OwnedSkins,flashes=data.OwnedFlashes,equippedTitle=data.EquippedTitle,
                        equippedEmote=data.EquippedEmote,equippedSkin=data.EquippedSkin,equippedFlash=data.EquippedFlash})
                    notifyRemote:FireClient(player, "Message", "Comprado e equipado: " .. item.Name)
                end
            elseif table.find(data.OwnedTitles, item.Id) then
                data.EquippedTitle = item.Id
                if player.Character then
                    applyTitle(player, player.Character, data)
                end
                notifyRemote:FireClient(player, "CollectionData",
                    {titles=data.OwnedTitles,emotes=data.OwnedEmotes,skins=data.OwnedSkins,flashes=data.OwnedFlashes,equippedTitle=data.EquippedTitle,
                    equippedEmote=data.EquippedEmote,equippedSkin=data.EquippedSkin,equippedFlash=data.EquippedFlash})
            end
            break
        end
    end
end

-- Handles server-validated daily claims and one-time redeem codes.

local function handleProgression(player, kind, payload)
    if kind == "ClaimDaily" then
        local success, message = Progression.ClaimDaily(player)
        notifyRemote:FireClient(player, "Message", message)
    elseif kind == "RedeemCode" then
        local success, message = Progression.RedeemCode(player, payload.code)
        notifyRemote:FireClient(player, "Message", message)
    end
end

-- Routes client intent; all rewards and ownership decisions remain server-side.
actionRemote.OnServerEvent:Connect(function(player, kind, payload)
    if typeof(kind) ~= "string" or #kind > 32 or typeof(payload) ~= "table" then
        return
    end
    if not player:GetAttribute("DataReady") then
        return
    end

    -- A global server-side rate window covers every client action.
    local now = os.clock()
    local rate = actionRate[player]
    if not rate or now - rate.startedAt >= ACTION_RATE_WINDOW then
        rate = { startedAt = now, count = 0 }
        actionRate[player] = rate
    end
    rate.count += 1
    if rate.count > ACTION_RATE_LIMIT then
        return
    end

    -- Validate scalar payloads before feature-specific routing.
    if kind == "SelectCharacter" or kind == "BuyCosmetic" or kind == "EquipTitle" then
        if typeof(payload.id) ~= "string" or #payload.id > 32 then
            return
        end
    elseif kind == "RedeemCode" then
        if typeof(payload.code) ~= "string" or #payload.code > 32 then
            return
        end
    elseif kind == "CollectionBuy" or kind == "CollectionEquip" then
        if typeof(payload.category) ~= "string" or #payload.category > 12 or typeof(payload.id) ~= "string" or #payload.id > 24 then
            return
        end
    elseif kind == "PlayEmote" then
        if typeof(payload.id) ~= "string" or #payload.id > 24 then
            return
        end
    elseif kind == "GiftOffer" then
        if typeof(payload.target) ~= "number" or payload.target ~= payload.target or math.abs(payload.target) == math.huge or typeof(payload.amount) ~=
            "number" or payload.amount ~= payload.amount or math.abs(payload.amount) == math.huge then
            return
        end
    elseif kind == "VoiceLine" then
        if typeof(payload.index) ~= "number" or payload.index ~= payload.index or math.abs(payload.index) == math.huge then
            return
        end
    elseif kind == "SaveSettings" then
        if typeof(payload.settings) ~= "table" then
            return
        end
    elseif kind == "Block" or kind == "Sprint" then
        if typeof(payload.enabled) ~= "boolean" then
            return
        end
    elseif kind == "Skill" then
        if typeof(payload.slot) ~= "number" or payload.slot % 1 ~= 0 or payload.slot < 1 or payload.slot > 4 then
            return
        end
    elseif kind ~= "M1" and kind ~= "Dash" and kind ~= "Awaken" and kind ~= "Special"
    and kind ~= "Ultimate" and kind ~= "RequestRespawn" and kind ~= "ClaimDaily" and kind ~= "CollectionBuy" and kind ~= "CollectionEquip"
    and kind ~= "PlayEmote" and kind ~= "UseSoda" and kind ~= "RandomDrop" and kind ~= "GiftOffer"
    and kind ~= "GiftAccept" and kind ~= "GiftDecline" and kind ~= "VoiceLine" and kind ~= "SaveSettings" and kind ~= "RequestMenuData" then
        return
    end
    if kind == "SelectCharacter" then
        selectCharacter(player, payload)
    elseif kind == "BuyCosmetic" or kind == "EquipTitle" then
        handleCosmetic(player, kind, payload)
    elseif kind == "ClaimDaily" or kind == "RedeemCode" then
        handleProgression(player, kind, payload)
    elseif kind == "RequestRespawn" then
        local character = player.Character
        local humanoid = character and character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            task.spawn(function()
                local ok, err = pcall(function() player:LoadCharacter() end)
                if not ok then warn("[EclipseArena] Respawn failed: " .. tostring(err)) end
            end)
        end
    elseif kind == "CollectionBuy" or kind == "CollectionEquip" or kind == "PlayEmote" or kind == "UseSoda" or kind == "RandomDrop" or kind ==
        "GiftOffer" or kind == "GiftAccept" or kind == "GiftDecline" or kind == "VoiceLine" or kind == "SaveSettings" or kind == "RequestMenuData" then
        Cosmetics.Handle(player, kind, payload, notifyRemote)
        if kind == "RequestMenuData" then
            notifyRemote:FireClient(player, "GlobalTop", Progression.GetGlobalTop())
        end
    else
        Combat.Handle(player, kind, payload, notifyRemote)
    end
end)

-- Refreshes server-side gamepass cache after a successful Roblox purchase.
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, wasPurchased)
    if wasPurchased then
        GamepassService.Refresh(player, passId)
        local data = DataService.Get(player)
        if data and player.Character then
            applyTitle(player, player.Character, data)
        end
        notifyRemote:FireClient(player, "Message", "Passe ativado!")
    end
end)

-- Publishes the global top ten to connected clients at a controlled interval.
task.spawn(function()
    while true do
        task.wait(Config.GlobalRankingRefresh)
        local rows = Progression.GetGlobalTop()
        notifyRemote:FireAllClients("GlobalTop", rows)
    end
end)

-- Alternates FFA and King of the Hill. Scores and rewards are server-owned.
local nextMode = "FFA"
task.spawn(function()
    while true do
        for seconds = Config.IntermissionDuration, 1, -1 do
            notifyRemote:FireAllClients("Round", "Próxima rodada em " .. seconds .. " • " .. nextMode)
            task.wait(1)
        end
        local mode = nextMode
        nextMode = mode == "FFA" and "KING" or "FFA"
        local roundScores = {}
        for _, player in ipairs(Players:GetPlayers()) do
            player:SetAttribute("RoundKOs", 0)
            player:SetAttribute("HillPoints", 0)
            roundScores[player] = 0
        end
        local modeName = mode == "KING" and "REI DO ECLIPSE" or "FREE FOR ALL"
        notifyRemote:FireAllClients("Round", "RODADA INICIADA • " .. modeName)
        for seconds = Config.RoundDuration, 1, -1 do
            notifyRemote:FireAllClients("Timer", seconds, mode)
            if mode == "KING" then
                for _, player in ipairs(Players:GetPlayers()) do
                    local character = player.Character
                    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
                    local root = character and character:FindFirstChild("HumanoidRootPart")
                    if humanoid and humanoid.Health > 0 and root
                    and math.abs(root.Position.Y - 3) <= 18
                    and (Vector3.new(root.Position.X - 420, 0, root.Position.Z)).Magnitude <= Config.KingZoneRadius then
                        roundScores[player] = (roundScores[player] or 0) + 1
                        player:SetAttribute("HillPoints", roundScores[player])
                        notifyRemote:FireClient(player, "ModeScore", roundScores[player])
                    end
                end
                local leader
                local leaderPoints = 0
                local leaderTied = false
                for player, points in pairs(roundScores) do
                    if player.Parent == Players and points > leaderPoints then
                        leader = player
                        leaderPoints = points
                        leaderTied = false
                    elseif player.Parent == Players and points > 0 and points == leaderPoints then
                        leaderTied = true
                    end
                end
                notifyRemote:FireAllClients("ModeLeader",
                leaderTied and "Empate" or (leader and leader.DisplayName or "Ninguém"), leaderPoints)
            end
            task.wait(1)
        end
        local winner
        local bestScore = -1
        local tiedWinner = false
        for _, player in ipairs(Players:GetPlayers()) do
            local score = mode == "KING"
            and (player:GetAttribute("HillPoints") or 0)
            or (player:GetAttribute("RoundKOs") or 0)
            if score > bestScore then
                winner = player
                bestScore = score
                tiedWinner = false
            elseif score > 0 and score == bestScore then
                tiedWinner = true
            end
        end
        if winner and bestScore > 0 and not tiedWinner then
            if mode == "KING" then
                local data = DataService.Get(winner)
                if data then
                    data.Coins = math.min(Config.MaxCoins, data.Coins + Config.KingPointReward)
                    syncCoins(winner, data)
                    task.spawn(DataService.Save, winner)
                    notifyRemote:FireClient(winner, "Message",
                    "Rei do Eclipse! +" .. Config.KingPointReward .. " moedas.")
                end
            end
            notifyRemote:FireAllClients("ModeWinner", mode, winner.DisplayName, bestScore)
            notifyRemote:FireAllClients("VictoryFX", winner.UserId)
        else
            notifyRemote:FireAllClients("ModeWinner", mode, tiedWinner and "Empate" or "Sem vencedor", bestScore > 0 and bestScore or 0)
        end
        task.wait(7)
    end
end)

-- Releases transient state and ownership cache when the player leaves.
Players.PlayerRemoving:Connect(function(player)
    disconnectAll(characterConnections[player])
    disconnectAll(playerConnections[player])
    characterConnections[player] = nil
    playerConnections[player] = nil
    switchCooldowns[player] = nil
    actionRate[player] = nil
    movementGuard[player] = nil
    groundMissingSince[player] = nil
    respawnPending[player] = nil
    GamepassService.Remove(player)
end)

-- Recovers characters that fall below the world or remain unsupported near street level.
task.spawn(function()
    local rayParams = RaycastParams.new()
    rayParams.FilterType = Enum.RaycastFilterType.Exclude
    while true do
        task.wait(0.5)
        for _, player in ipairs(Players:GetPlayers()) do
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                rayParams.FilterDescendantsInstances = {character}
                local ground = workspace:Raycast(root.Position, Vector3.new(0, -18, 0), rayParams)
                local now = os.clock()
                if root.Position.Y < -20 then
                    groundMissingSince[player] = now - 3
                elseif not ground and root.Position.Y < 15 then
                    groundMissingSince[player] = groundMissingSince[player] or now
                else
                    groundMissingSince[player] = nil
                end
                if groundMissingSince[player] and now - groundMissingSince[player] >= 2 then
                    root.Anchored = true
                    character:PivotTo(findStreetSpawn(player))
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    humanoid.Health = humanoid.MaxHealth
                    character:SetAttribute("ServerTeleportAt", now)
                    movementGuard[player] = nil
                    groundMissingSince[player] = nil
                    task.delay(0.5, function()
                        if character.Parent and root.Parent then
                            root.Anchored = false
                        end
                    end)
                    notifyRemote:FireClient(player, "Message", "Retorno de segurança: você voltou à praça central.")
                end
            else
                groundMissingSince[player] = nil
            end
        end
    end
end)

-- Rejects impossible client-owned position jumps while allowing server dash/knockback.
task.spawn(function()
    while true do
        task.wait(0.25)
        for _, player in ipairs(Players:GetPlayers()) do
            local character = player.Character
            local root = character and character:FindFirstChild("HumanoidRootPart")
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            if root and humanoid and humanoid.Health > 0 then
                local now = os.clock()
                local guard = movementGuard[player]
                local teleportAt = character:GetAttribute("ServerTeleportAt") or 0
                if not guard or teleportAt ~= guard.teleportAt then
                    movementGuard[player] = {
                    position = root.Position, cframe = root.CFrame,
                    checkedAt = now, teleportAt = teleportAt,
                    }
                else
                    local elapsed = math.max(0.1, now - guard.checkedAt)
                    local allowed = 12 + math.min(elapsed, 0.5) * 82
                    local inArena = root.Position.X >= -150 and root.Position.X <= 960
                    and root.Position.Z >= -560 and root.Position.Z <= 560
                    local distance = (root.Position - guard.position).Magnitude
                    if distance > allowed or not inArena or root.Position.Y < -8 or root.Position.Y > 110 then
                        root.CFrame = guard.cframe
                        root.AssemblyLinearVelocity = Vector3.zero
                    else
                        guard.position = root.Position
                        guard.cframe = root.CFrame
                        guard.checkedAt = now
                    end
                end
            end
        end
    end
end)

-- Regenerates health only after the player has stayed out of combat.
task.spawn(function()
    while true do
        task.wait(1)
        for _, player in ipairs(Players:GetPlayers()) do
            local character = player.Character
            local humanoid = character and character:FindFirstChildOfClass("Humanoid")
            local lastCombatAt = player:GetAttribute("LastCombatAt") or 0
            if humanoid and humanoid.Health > 0 and humanoid.Health < humanoid.MaxHealth
            and os.clock() - lastCombatAt >= Config.HealthRegenDelay then
                humanoid.Health = math.min(
                humanoid.MaxHealth,
                humanoid.Health + Config.HealthRegenPerSecond
                )
            end
        end
    end
end)

-- Periodically persists loaded profiles to reduce progress loss on server failure.
task.spawn(function()
    while true do
        task.wait(120)
        for _, player in ipairs(Players:GetPlayers()) do
            task.spawn(DataService.Save, player)
        end
    end
end)

-- Saves all loaded profiles during a controlled server shutdown.
game:BindToClose(function()
    local pending = 0
    for _, player in ipairs(Players:GetPlayers()) do
        pending += 1
        task.spawn(function()
            DataService.Save(player)
            pending -= 1
        end)
    end
    local deadline = os.clock() + 25
    while pending > 0 and os.clock() < deadline do
        task.wait(0.1)
    end
end)
