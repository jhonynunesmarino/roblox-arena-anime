local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local DataService = require(script.Parent.DataService)
local ArenaBuilder = require(script.Parent.ArenaBuilder)
local Combat = require(script.Parent.CombatService)

local switchCooldowns = {}
local playerConnections = {}
local characterConnections = {}

ArenaBuilder.Build()

local remotes = Instance.new("Folder")
remotes.Name = "EclipseRemotes"
remotes.Parent = ReplicatedStorage

local actionRemote = Instance.new("RemoteEvent")
actionRemote.Name = "Action"
actionRemote.Parent = remotes

local notifyRemote = Instance.new("RemoteEvent")
notifyRemote.Name = "Notify"
notifyRemote.Parent = remotes

-- Disconnects all tracked events for a character or player.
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

-- Creates the persistent-stat display from sanitized server data.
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

-- Applies the player's equipped title above their character.
local function applyTitle(player, character, data)
    local head = character:FindFirstChild("Head")
    if not head then
        return
    end

    local previous = head:FindFirstChild("EclipseTitle")
    if previous then
        previous:Destroy()
    end

    local titleInfo
    for _, item in ipairs(Config.Cosmetics.Titles) do
        if item.Id == data.EquippedTitle then
            titleInfo = item
            break
        end
    end

    if not titleInfo then
        return
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "EclipseTitle"
    billboard.Size = UDim2.fromOffset(180, 30)
    billboard.StudsOffset = Vector3.new(0, 2.8, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = titleInfo.Name
    label.TextColor3 = titleInfo.Color
    label.TextStrokeTransparency = 0.3
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = billboard
end

-- Tracks character lifecycle and disconnects old Humanoid events on respawn.
local function onCharacterAdded(player, character, data)
    disconnectAll(characterConnections[player])
    characterConnections[player] = {}

    Combat.ResetCharacterState(player)
    character:SetAttribute("Awakening", 0)
    character:SetAttribute("Blocking", false)
    character:SetAttribute("BlockBroken", false)
    character:SetAttribute("KOCounted", false)

    task.delay(0.35, function()
        if character.Parent then
            applyTitle(player, character, data)
        end
    end)

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        table.insert(characterConnections[player], humanoid.Died:Connect(function()
            data.Deaths += 1
            local stats = player:FindFirstChild("leaderstats")
            local deaths = stats and stats:FindFirstChild("Deaths")
            if deaths then
                deaths.Value = data.Deaths
            end

            disconnectAll(characterConnections[player])
            characterConnections[player] = {}
        end))
    end
end

-- Loads player data and installs the server-owned character handlers.
local function onPlayerAdded(player)
    local data = DataService.Load(player)
    player:SetAttribute("SelectedCharacter", data.Character)
    player:SetAttribute("DataReady", true)
    createLeaderstats(player, data)

    playerConnections[player] = {
        player.CharacterAdded:Connect(function(character)
            onCharacterAdded(player, character, data)
        end),
    }

    if player.Character then
        onCharacterAdded(player, player.Character, data)
    end
end

Players.PlayerAdded:Connect(onPlayerAdded)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerAdded, player)
end

-- Validates all character selection rules using server state only.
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
    notifyRemote:FireClient(player, "Selected", payload.id)
end

-- Handles validated cosmetic purchases and title equipment.
local function handleCosmetic(player, kind, payload)
    local data = DataService.Get(player)
    if not data or typeof(payload.id) ~= "string" then
        return
    end

    for _, item in ipairs(Config.Cosmetics.Titles) do
        if item.Id == payload.id then
            if kind == "BuyCosmetic" then
                if not table.find(data.OwnedTitles, item.Id) and data.Coins >= item.Cost then
                    data.Coins = math.min(Config.MaxCoins, data.Coins - item.Cost)
                    table.insert(data.OwnedTitles, item.Id)
                    data.EquippedTitle = item.Id

                    if player.Character then
                        applyTitle(player, player.Character, data)
                    end

                    local stats = player:FindFirstChild("leaderstats")
                    local coins = stats and stats:FindFirstChild("Coins")
                    if coins then
                        coins.Value = data.Coins
                    end
                    notifyRemote:FireClient(player, "Message", "Comprado e equipado: " .. item.Name)
                end
            elseif table.find(data.OwnedTitles, item.Id) then
                data.EquippedTitle = item.Id
                if player.Character then
                    applyTitle(player, player.Character, data)
                end
            end
            break
        end
    end
end

-- Routes client intents; the client never supplies combat outcomes or rewards.
actionRemote.OnServerEvent:Connect(function(player, kind, payload)
    if typeof(kind) ~= "string" or typeof(payload) ~= "table" then
        return
    end

    if kind == "SelectCharacter" then
        selectCharacter(player, payload)
    elseif kind == "BuyCosmetic" or kind == "EquipTitle" then
        handleCosmetic(player, kind, payload)
    else
        Combat.Handle(player, kind, payload, notifyRemote)
    end
end)

-- Runs free-for-all rounds and announces the round leader.
task.spawn(function()
    while true do
        for seconds = Config.IntermissionDuration, 1, -1 do
            notifyRemote:FireAllClients("Round", "Próxima rodada em " .. seconds)
            task.wait(1)
        end

        for _, player in ipairs(Players:GetPlayers()) do
            player:SetAttribute("RoundKOs", 0)
        end
        notifyRemote:FireAllClients("Round", "RODADA INICIADA • FFA")

        for seconds = Config.RoundDuration, 1, -1 do
            notifyRemote:FireAllClients("Timer", seconds)
            task.wait(1)
        end

        local winner
        local bestKOs = -1
        for _, player in ipairs(Players:GetPlayers()) do
            local roundKOs = player:GetAttribute("RoundKOs") or 0
            if roundKOs > bestKOs then
                winner = player
                bestKOs = roundKOs
            end
        end

        notifyRemote:FireAllClients("Winner", winner and winner.Name or "Sem vencedor", math.max(bestKOs, 0))
        task.wait(7)
    end
end)

-- Releases player-scoped event connections and transient server state.
Players.PlayerRemoving:Connect(function(player)
    disconnectAll(characterConnections[player])
    disconnectAll(playerConnections[player])
    characterConnections[player] = nil
    playerConnections[player] = nil
    switchCooldowns[player] = nil
end)

-- Saves loaded player data during server shutdown.
game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        DataService.Save(player)
    end
end)
