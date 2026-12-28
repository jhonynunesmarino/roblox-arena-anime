-- Responsive HUD, touch controls, tutorial, and server-fed score displays.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Parent = gui

-- Scales the interface for narrow phones and larger desktop viewports.
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 900, viewport.Y / 650), 0.68, 1)
end

updateScale()
local cameraConnection
if workspace.CurrentCamera then
    cameraConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Creates a reusable text label with consistent HUD typography.
local function createLabel(parent, text, size, position, color)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Color3.new(1, 1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = parent
    return label
end

local topPanel = Instance.new("Frame")
topPanel.Size = UDim2.fromOffset(300, 92)
topPanel.Position = UDim2.fromOffset(14, 14)
topPanel.BackgroundColor3 = Color3.fromRGB(15, 18, 32)
topPanel.BackgroundTransparency = 0.12
topPanel.Parent = gui
Instance.new("UICorner", topPanel).CornerRadius = UDim.new(0, 12)

createLabel(topPanel, "ECLIPSE ARENA", UDim2.new(1, -16, 0, 25),
    UDim2.fromOffset(8, 4), Color3.fromRGB(145, 205, 255))

local healthBack = Instance.new("Frame")
healthBack.Size = UDim2.new(1, -24, 0, 13)
healthBack.Position = UDim2.fromOffset(12, 35)
healthBack.BackgroundColor3 = Color3.fromRGB(55, 35, 48)
healthBack.Parent = topPanel
Instance.new("UICorner", healthBack).CornerRadius = UDim.new(1, 0)

local healthFill = Instance.new("Frame")
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = Color3.fromRGB(245, 80, 105)
healthFill.Parent = healthBack
Instance.new("UICorner", healthFill).CornerRadius = UDim.new(1, 0)

local awakeningBack = Instance.new("Frame")
awakeningBack.Size = UDim2.new(1, -24, 0, 10)
awakeningBack.Position = UDim2.fromOffset(12, 55)
awakeningBack.BackgroundColor3 = Color3.fromRGB(35, 45, 70)
awakeningBack.Parent = topPanel
Instance.new("UICorner", awakeningBack).CornerRadius = UDim.new(1, 0)

local awakeningFill = Instance.new("Frame")
awakeningFill.Size = UDim2.fromScale(0, 1)
awakeningFill.BackgroundColor3 = Color3.fromRGB(90, 190, 255)
awakeningFill.Parent = awakeningBack
Instance.new("UICorner", awakeningFill).CornerRadius = UDim.new(1, 0)

local healthInfo = createLabel(topPanel, "HP 100% • DESPERTAR 0%",
    UDim2.new(1, -16, 0, 18), UDim2.fromOffset(8, 70), Color3.fromRGB(220, 225, 245))

local roundLabel = createLabel(gui, "FFA • aguardando", UDim2.fromOffset(230, 32),
    UDim2.new(0.5, -115, 0, 12), Color3.fromRGB(255, 225, 150))
roundLabel.BackgroundTransparency = 0.25
roundLabel.BackgroundColor3 = Color3.fromRGB(20, 22, 38)

local board = Instance.new("Frame")
board.Size = UDim2.fromOffset(190, 230)
board.Position = UDim2.new(1, -204, 0, 14)
board.BackgroundColor3 = Color3.fromRGB(15, 18, 32)
board.BackgroundTransparency = 0.18
board.Parent = gui
Instance.new("UICorner", board).CornerRadius = UDim.new(0, 10)

createLabel(board, "PLACAR DA RODADA", UDim2.new(1, 0, 0, 22),
    UDim2.fromOffset(0, 2), Color3.fromRGB(160, 205, 255))
local koLabel = createLabel(board, "KOs 0", UDim2.new(1, -12, 0, 22),
    UDim2.fromOffset(6, 27))
local roundRank = createLabel(board, "Aguardando jogadores", UDim2.new(1, -12, 0, 55),
    UDim2.fromOffset(6, 52), Color3.fromRGB(255, 220, 135))
roundRank.TextYAlignment = Enum.TextYAlignment.Top

local globalRank = createLabel(board, "TOP GLOBAL\nCarregando...", UDim2.new(1, -12, 0, 65),
    UDim2.fromOffset(6, 110), Color3.fromRGB(150, 220, 255))
globalRank.TextYAlignment = Enum.TextYAlignment.Top
globalRank.TextSize = 11

local missionLabel = createLabel(gui, "MISSÃO: 0/10 KOs", UDim2.fromOffset(190, 24),
    UDim2.fromOffset(14, 112), Color3.fromRGB(255, 220, 135))

local cooldowns = {}
local touchSkillButtons = {}
local dashReadyAt = 0
local dashLabel = createLabel(gui, "Q DASH • pronto", UDim2.fromOffset(160, 26),
    UDim2.new(0, 14, 1, -42), Color3.fromRGB(155, 220, 255))
dashLabel.BackgroundTransparency = 0.2
dashLabel.BackgroundColor3 = Color3.fromRGB(18, 22, 38)

local skillLabels = {}
for slot = 1, 4 do
    local label = createLabel(gui, tostring(slot) .. " • Skill", UDim2.fromOffset(82, 36),
        UDim2.new(1, -98, 1, -(48 + (4 - slot) * 43)), Color3.fromRGB(245, 245, 255))
    label.BackgroundTransparency = 0.15
    label.BackgroundColor3 = Color3.fromRGB(32, 40, 65)
    skillLabels[slot] = label
end

-- Creates a touch button whose callback sends only a combat intent.
local function createTouchButton(text, position, size, callback)
    local button = Instance.new("TextButton")
    button.Size = size
    button.Position = position
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.BackgroundColor3 = Color3.fromRGB(38, 48, 78)
    button.BackgroundTransparency = 0.08
    button.Parent = gui
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)
    button.Activated:Connect(callback)
    return button
end

-- Builds large touch controls in a reserved lower-right cluster.
if UserInputService.TouchEnabled then
    createTouchButton("M1", UDim2.new(1, -190, 1, -150), UDim2.fromOffset(82, 72), function()
        actionRemote:FireServer("M1", {})
    end).BackgroundColor3 = Color3.fromRGB(70, 90, 145)

    createTouchButton("DASH", UDim2.new(1, -286, 1, -76), UDim2.fromOffset(82, 58), function()
        actionRemote:FireServer("Dash", {})
    end)

    createTouchButton("BLOCK", UDim2.new(1, -190, 1, -66), UDim2.fromOffset(82, 54), function()
        actionRemote:FireServer("Block", { enabled = true })
        task.delay(0.65, function()
            actionRemote:FireServer("Block", { enabled = false })
        end)
    end)

    for slot = 1, 4 do
        local selectedSlot = slot
        touchSkillButtons[selectedSlot] = createTouchButton(tostring(slot),
            UDim2.new(1, -96, 1, -(52 + (4 - slot) * 48)),
            UDim2.fromOffset(82, 42), function()
                actionRemote:FireServer("Skill", { slot = selectedSlot })
            end)
    end

    createTouchButton("AWAKEN", UDim2.new(1, -286, 1, -150), UDim2.fromOffset(82, 58), function()
        actionRemote:FireServer("Awaken", {})
    end)

    createTouchButton("LOJA", UDim2.new(0, 14, 1, -82), UDim2.fromOffset(76, 38), function()
        local shop = player.PlayerGui:FindFirstChild("EclipseShop")
        if shop then
            shop.Enabled = not shop.Enabled
        end
    end)
end

-- Updates local health and awakening bars for the current character.
local characterConnections = {}
local function bindCharacter(character)
    for _, connection in ipairs(characterConnections) do
        connection:Disconnect()
    end
    table.clear(characterConnections)

    local humanoid = character:WaitForChild("Humanoid", 10)
    if not humanoid then
        return
    end

    local function update()
        local healthPercent = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        local awakening = character:GetAttribute("Awakening") or 0
        healthFill.Size = UDim2.fromScale(healthPercent, 1)
        awakeningFill.Size = UDim2.fromScale(math.clamp(awakening / 100, 0, 1), 1)
        healthInfo.Text = string.format("HP %d%% • DESPERTAR %d%%",
            math.floor(healthPercent * 100), awakening)
    end

    table.insert(characterConnections, humanoid.HealthChanged:Connect(update))
    table.insert(characterConnections, character:GetAttributeChangedSignal("Awakening"):Connect(update))
    update()
end

if player.Character then
    task.spawn(bindCharacter, player.Character)
end
local characterAddedConnection = player.CharacterAdded:Connect(bindCharacter)

-- Refreshes the session scoreboard and local cooldown labels.
task.spawn(function()
    while gui.Parent do
        local stats = player:FindFirstChild("leaderstats")
        local kos = stats and stats:FindFirstChild("KOs")
        if kos then
            koLabel.Text = "KOs " .. kos.Value
        end

        local players = Players:GetPlayers()
        table.sort(players, function(left, right)
            return (left:GetAttribute("RoundKOs") or 0) > (right:GetAttribute("RoundKOs") or 0)
        end)

        local lines = {}
        for index = 1, math.min(3, #players) do
            table.insert(lines, string.format("%d. %s (%d)", index,
                players[index].DisplayName, players[index]:GetAttribute("RoundKOs") or 0))
        end
        roundRank.Text = table.concat(lines, "\n")

        local dashRemaining = dashReadyAt - os.clock()
        dashLabel.Text = dashRemaining > 0
            and string.format("Q DASH • %.1fs", dashRemaining)
            or "Q DASH • pronto"

        for slot = 1, 4 do
            local remaining = (cooldowns[slot] or 0) - os.clock()
            local skillText = remaining > 0
                and string.format("%d • %.1fs", slot, remaining)
                or (slot .. " • pronta")
            skillLabels[slot].Text = skillText
            if touchSkillButtons[slot] then
                touchSkillButtons[slot].Text = skillText
            end
        end

        task.wait(0.15)
    end
end)

-- Displays round, cooldown, global ranking, and tutorial messages from the server.
local notifyConnection = notifyRemote.OnClientEvent:Connect(function(kind, a, b)
    if kind == "Timer" then
        roundLabel.Text = "FFA • " .. tostring(a) .. "s"
    elseif kind == "Round" then
        roundLabel.Text = tostring(a)
    elseif kind == "Winner" then
        roundLabel.Text = "VENCEDOR: " .. tostring(a) .. " (" .. tostring(b) .. " KOs)"
    elseif kind == "DashCooldown" then
        dashReadyAt = os.clock() + a
    elseif kind == "SkillCooldown" then
        cooldowns[a] = os.clock() + b
    elseif kind == "MissionProgress" then
        missionLabel.Text = string.format("MISSÃO: %d/%d KOs", a or 0, b or 10)
    elseif kind == "GlobalTop" then
        local lines = { "TOP GLOBAL" }
        for index, row in ipairs(a or {}) do
            table.insert(lines, string.format("%d. %s %d", index, row.Name, row.KOs))
        end
        globalRank.Text = table.concat(lines, "\n")
    elseif kind == "Tutorial" then
        local overlay = Instance.new("Frame")
        overlay.Name = "FirstJoinTutorial"
        overlay.Size = UDim2.fromOffset(340, 190)
        overlay.Position = UDim2.new(0.5, -170, 0.5, -95)
        overlay.BackgroundColor3 = Color3.fromRGB(15, 20, 38)
        overlay.Parent = gui
        Instance.new("UICorner", overlay).CornerRadius = UDim.new(0, 14)

        local message = createLabel(overlay,
            "BEM-VINDO À ECLIPSE ARENA\n\nM1 ataca • Q esquiva • F defende\n1–4 usam skills • G ativa o despertar\nGanhe KOs, complete missões e resgate recompensas.",
            UDim2.new(1, -24, 1, -58), UDim2.fromOffset(12, 8), Color3.fromRGB(225, 235, 255))
        message.TextWrapped = true

        local close = createTouchButton("ENTENDI", UDim2.new(0.5, -65, 1, -44),
            UDim2.fromOffset(130, 34), function()
                overlay:Destroy()
            end)
        close.Parent = overlay
        close.Position = UDim2.new(0.5, -65, 1, -44)
    end
end)

-- Disconnects character and server-message listeners when the HUD is removed.
script.Destroying:Connect(function()
    if characterAddedConnection.Connected then
        characterAddedConnection:Disconnect()
    end
    if notifyConnection.Connected then
        notifyConnection:Disconnect()
    end
    if cameraConnection and cameraConnection.Connected then
        cameraConnection:Disconnect()
    end
    for _, connection in ipairs(characterConnections) do
        connection:Disconnect()
    end
end)
