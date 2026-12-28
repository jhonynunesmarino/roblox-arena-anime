-- Responsive Eclipse Arena HUD. The client only displays state and sends action intent.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage.Shared.GameConfig)
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
gui.Parent = player:WaitForChild("PlayerGui")

local scale = Instance.new("UIScale")
scale.Parent = gui

-- Keeps the interface readable without expanding beyond small phone screens.
local function updateScale()
    local camera = workspace.CurrentCamera
    if not camera then
        return
    end
    local viewport = camera.ViewportSize
    scale.Scale = math.clamp(math.min(viewport.X / 760, viewport.Y / 560), 0.72, 1)
end

updateScale()
local cameraConnection
if workspace.CurrentCamera then
    cameraConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- Creates a styled text label with bounded scaling.
local function makeLabel(parent, text, size, position, color, textSize)
    local label = Instance.new("TextLabel")
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Color3.new(1, 1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.TextWrapped = true
    label.Parent = parent

    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MinTextSize = 9
    constraint.MaxTextSize = textSize or 18
    constraint.Parent = label
    return label
end

-- Creates a rounded panel used for compact HUD sections.
local function makePanel(name, size, position, parent)
    local panel = Instance.new("Frame")
    panel.Name = name
    panel.Size = size
    panel.Position = position
    panel.BackgroundColor3 = Color3.fromRGB(13, 20, 37)
    panel.BackgroundTransparency = 0.12
    panel.Parent = parent or gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 145, 175)
    stroke.Transparency = 0.45
    stroke.Parent = panel
    return panel
end

local title = makeLabel(gui, "ECLIPSE ARENA", UDim2.fromOffset(180, 30),
    UDim2.new(0.5, -90, 0, 138), Color3.fromRGB(165, 235, 245), 22)
title.Visible = false

local statusPanel = makePanel("PlayerStatus", UDim2.fromOffset(220, 84), UDim2.fromOffset(10, 8))
makeLabel(statusPanel, "LUTADOR", UDim2.new(1, -12, 0, 18),
    UDim2.fromOffset(6, 3), Color3.fromRGB(160, 215, 235), 12)
local healthBack = Instance.new("Frame")
healthBack.Size = UDim2.new(1, -20, 0, 12)
healthBack.Position = UDim2.fromOffset(10, 26)
healthBack.BackgroundColor3 = Color3.fromRGB(75, 35, 52)
healthBack.Parent = statusPanel
Instance.new("UICorner", healthBack).CornerRadius = UDim.new(1, 0)
local healthFill = Instance.new("Frame")
healthFill.Size = UDim2.fromScale(1, 1)
healthFill.BackgroundColor3 = Color3.fromRGB(245, 80, 105)
healthFill.Parent = healthBack
Instance.new("UICorner", healthFill).CornerRadius = UDim.new(1, 0)

local awakeningBack = Instance.new("Frame")
awakeningBack.Size = UDim2.new(1, -20, 0, 10)
awakeningBack.Position = UDim2.fromOffset(10, 45)
awakeningBack.BackgroundColor3 = Color3.fromRGB(35, 55, 75)
awakeningBack.Parent = statusPanel
Instance.new("UICorner", awakeningBack).CornerRadius = UDim.new(1, 0)
local awakeningFill = Instance.new("Frame")
awakeningFill.Size = UDim2.fromScale(0, 1)
awakeningFill.BackgroundColor3 = Color3.fromRGB(80, 220, 220)
awakeningFill.Parent = awakeningBack
Instance.new("UICorner", awakeningFill).CornerRadius = UDim.new(1, 0)
local healthInfo = makeLabel(statusPanel, "HP 100%  •  ECLIPSE 0%",
    UDim2.new(1, -12, 0, 18), UDim2.fromOffset(6, 61), Color3.fromRGB(220, 230, 245), 12)

local scorePanel = makePanel("ScorePanel", UDim2.fromOffset(178, 164),
    UDim2.new(1, -188, 0, 8))
makeLabel(scorePanel, "PLACAR", UDim2.new(1, -12, 0, 20),
    UDim2.fromOffset(6, 3), Color3.fromRGB(255, 210, 125), 13)
local scoreText = makeLabel(scorePanel, "KOs 0  •  Streak 0",
    UDim2.new(1, -12, 0, 20), UDim2.fromOffset(6, 25), nil, 12)
local roundText = makeLabel(scorePanel, "Aguardando rodada",
    UDim2.new(1, -12, 0, 28), UDim2.fromOffset(6, 47), Color3.fromRGB(255, 225, 165), 12)
local modeText = makeLabel(scorePanel, "LÍDER: —",
    UDim2.new(1, -12, 0, 18), UDim2.fromOffset(6, 75), Color3.fromRGB(150, 230, 220), 11)
local modeScoreText = makeLabel(scorePanel, "SEUS PONTOS: 0",
    UDim2.new(1, -12, 0, 18), UDim2.fromOffset(6, 94), Color3.fromRGB(205, 185, 255), 11)
local globalText = makeLabel(scorePanel, "TOP GLOBAL\nCarregando...",
    UDim2.new(1, -12, 0, 39), UDim2.fromOffset(6, 115), Color3.fromRGB(145, 220, 235), 10)
globalText.TextYAlignment = Enum.TextYAlignment.Top

local missionText = makeLabel(gui, "MISSÃO 0/10 KOs",
    UDim2.fromOffset(170, 24), UDim2.new(0.5, -85, 0, 171),
    Color3.fromRGB(255, 220, 145), 13)

local cooldowns = {}
local skillButtons = {}
local skillFills = {}
local skillEnds = {}
local actionButtonByName = {}
local actionButtonDefaults = {}
local actionCooldownEnds = {}
local actionButtons = {}
local characterId = player:GetAttribute("SelectedCharacter") or "Kael"
local hasSelectedFighter = false

-- Builds a large touch action button that sends only a server intent.
local function makeActionButton(name, text, position, color, callback, width, height)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.fromOffset(width or 62, height or 48)
    button.Position = position
    button.BackgroundColor3 = color
    button.BackgroundTransparency = 0.08
    button.Text = text
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextScaled = true
    button.TextWrapped = true
    button.Font = Enum.Font.GothamBold
    button.Parent = gui
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 12)
    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MinTextSize = 9
    constraint.MaxTextSize = 14
    constraint.Parent = button
    button.Activated:Connect(callback)
    return button
end

-- Builds the four character-specific skill buttons and their cooldown bars.
local function buildSkillButtons()
    for _, button in ipairs(skillButtons) do
        button:Destroy()
    end
    table.clear(skillButtons)
    table.clear(skillFills)
    local kit = Config.Characters[characterId] or Config.Characters.Kael

    for slot, skill in ipairs(kit.Skills) do
        local button = makeActionButton("Skill" .. slot,
            string.format("%d  %s", slot, skill.Name),
            UDim2.new(0, 12, 0.40, (slot - 1) * 48),
            kit.Accent, function()
                actionRemote:FireServer("Skill", { slot = slot })
            end, 116, 44)
        button.TextStrokeTransparency = 0.65
        button.Visible = hasSelectedFighter

        local bar = Instance.new("Frame")
        bar.Name = "CooldownBar"
        bar.Size = UDim2.new(0, 0, 0, 4)
        bar.Position = UDim2.new(0, 0, 1, -4)
        bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        bar.BorderSizePixel = 0
        bar.Parent = button
        table.insert(skillButtons, button)
        skillFills[slot] = bar
    end
end

-- Places combat actions along the middle-right, above the default jump control.
local function buildActionButtons()
    for _, button in ipairs(actionButtons) do
        button:Destroy()
    end
    table.clear(actionButtons)

    local right = {
        { "M1", "M1", 1, 1, Color3.fromRGB(55, 105, 160), function() actionRemote:FireServer("M1", {}) end },
        { "Dash", "DASH", 1, 2, Color3.fromRGB(45, 125, 130), function() actionRemote:FireServer("Dash", {}) end },
        { "Block", "BLOCK", 1, 3, Color3.fromRGB(100, 85, 135), function() actionRemote:FireServer("Block", { enabled = true }); task.delay(0.7, function() actionRemote:FireServer("Block", { enabled = false }) end) end },
        { "Special", "R ESPECIAL", 2, 1, Color3.fromRGB(145, 95, 65), function() actionRemote:FireServer("Special", {}) end },
        { "Awaken", "G ECLIPSE", 2, 2, Color3.fromRGB(135, 105, 45), function() actionRemote:FireServer("Awaken", {}) end },
        { "Ultimate", "ULTIMATE", 2, 3, Color3.fromRGB(125, 65, 145), function() actionRemote:FireServer("Ultimate", {}) end },
    }

    for _, item in ipairs(right) do
        local xOffset = item[3] == 1 and -156 or -82
        local yOffset = 0.40 + (item[4] - 1) * 0.085
        local button = makeActionButton(item[1], item[2],
            UDim2.new(1, xOffset, yOffset, 0),
            item[5], item[6], 68, 42)
        button.Visible = hasSelectedFighter
        table.insert(actionButtons, button)
        actionButtonByName[item[1]] = button
        actionButtonDefaults[item[1]] = item[2]
    end

    local shopButton = makeActionButton("OpenShop", "LOJA",
        UDim2.new(0.5, -38, 1, -82), Color3.fromRGB(45, 95, 115), function()
            local shop = player.PlayerGui:FindFirstChild("EclipseShop")
            if shop then
                shop.Enabled = not shop.Enabled
            end
        end, 76, 38)
    shopButton.Position = UDim2.new(0.5, -38, 1, -82)
    table.insert(actionButtons, shopButton)
    shopButton.Visible = true
end

buildSkillButtons()
if UserInputService.TouchEnabled then
    buildActionButtons()
end

local evasionText = makeLabel(gui, "EVASÃO 100%",
    UDim2.fromOffset(150, 22), UDim2.new(0.5, -75, 1, -34),
    Color3.fromRGB(130, 225, 215), 12)

-- Updates the local health and awakening displays for the current character.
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
        local hp = math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1)
        local awakening = character:GetAttribute("Awakening") or 0
        healthFill.Size = UDim2.fromScale(hp, 1)
        awakeningFill.Size = UDim2.fromScale(math.clamp(awakening / 100, 0, 1), 1)
        healthInfo.Text = string.format("HP %d%%  •  ECLIPSE %d%%",
            math.floor(hp * 100), math.floor(awakening))
    end

    table.insert(characterConnections, humanoid.HealthChanged:Connect(update))
    table.insert(characterConnections, character:GetAttributeChangedSignal("Awakening"):Connect(update))
    update()
end

if player.Character then
    task.spawn(bindCharacter, player.Character)
end
local characterAddedConnection = player.CharacterAdded:Connect(bindCharacter)

-- Refreshes score, skill labels, and cooldown progress without trusting client values.
task.spawn(function()
    while gui.Parent do
        local stats = player:FindFirstChild("leaderstats")
        local kos = stats and stats:FindFirstChild("KOs")
        scoreText.Text = string.format("KOs %d  •  Streak %d",
            kos and kos.Value or 0, player:GetAttribute("Killstreak") or 0)

        for slot, button in ipairs(skillButtons) do
            local endAt = skillEnds[slot] or 0
            local remaining = math.max(0, endAt - os.clock())
            local skill = (Config.Characters[characterId] or Config.Characters.Kael).Skills[slot]
            local awakened = player.Character and player.Character:GetAttribute("Awakened")
            local skillName = awakened and ("✦ " .. skill.Name) or skill.Name
            button.Text = remaining > 0
                and string.format("%d  %s\\n%.1fs", slot, skillName, remaining)
                or string.format("%d  %s", slot, skillName)
            skillFills[slot].Size = UDim2.new(
                remaining > 0 and math.clamp(remaining / skill.Cooldown, 0, 1) or 0,
                0, 0, 4
            )
        end
        for actionName, button in pairs(actionButtonByName) do
            local remaining = math.max(0, (actionCooldownEnds[actionName] or 0) - os.clock())
            if remaining > 0 then
                button.Text = string.format("%s\\n%.1fs", actionName:upper(), remaining)
            else
                button.Text = actionButtonDefaults[actionName]
            end
        end
        task.wait(0.12)
    end
end)

-- Displays authoritative server messages, timers, streaks, and global ranking.
local notifyConnection = notifyRemote.OnClientEvent:Connect(function(kind, a, b, c, d)
    if kind == "Timer" then
        roundText.Text = (b == "KING" and "REI DO ECLIPSE" or "FFA") .. "  •  " .. tostring(a) .. "s"
    elseif kind == "ModeScore" then
        modeScoreText.Text = "SEUS PONTOS: " .. tostring(a)
    elseif kind == "ModeLeader" then
        modeText.Text = string.format("LÍDER: %s • %d", tostring(a), tonumber(b) or 0)
    elseif kind == "ModeWinner" then
        roundText.Text = string.format("%s: %s • %s", a == "KING" and "REI DO ECLIPSE" or "VENCEDOR FFA", tostring(b), tostring(c))
    elseif kind == "Round" or kind == "Winner" then
        roundText.Text = kind == "Winner"
            and string.format("VENCEDOR: %s (%s)", tostring(a), tostring(b))
            or tostring(a)
    elseif kind == "SkillCooldown" then
        skillEnds[a] = os.clock() + b
    elseif kind == "DashCooldown" then
        actionCooldownEnds.Dash = os.clock() + a
    elseif kind == "SpecialCooldown" then
        actionCooldownEnds.Special = os.clock() + a
    elseif kind == "UltimateCooldown" then
        actionCooldownEnds.Ultimate = os.clock() + a
    elseif kind == "MissionProgress" then
        missionText.Text = string.format("MISSÃO %d/%d KOs", a or 0, b or 10)
    elseif kind == "GlobalTop" then
        local lines = { "TOP GLOBAL" }
        for index, row in ipairs(a or {}) do
            table.insert(lines, string.format("%d. %s  %d", index, row.Name, row.KOs))
        end
        globalText.Text = table.concat(lines, "\n")
    elseif kind == "Evasion" then
        evasionText.Text = string.format("EVASÃO %d%%", math.floor((a or 0) / math.max(b or 100, 1) * 100))
    elseif kind == "Selected" then
        characterId = a
        hasSelectedFighter = true
        title.Visible = true
        buildSkillButtons()
        for _, button in ipairs(actionButtons) do
            if button.Name ~= "OpenShop" then
                button.Visible = true
            end
        end
    elseif kind == "Killstreak" then
        title.Text = string.format("%s  •  %d KOs EM SEQUÊNCIA!", tostring(a), tonumber(b) or 0)
    elseif kind == "StreakEnded" then
        title.Text = string.format("SEQUÊNCIA DE %s ENCERRADA (%s)", tostring(a), tostring(b))
    elseif kind == "Finisher" or kind == "Special" or kind == "Ultimate" then
        title.Text = kind == "Finisher"
            and string.format("%s: %s!", tostring(a), tostring(b))
            or string.format("%s — %s", tostring(a), tostring(b))
    elseif kind == "Message" then
        roundText.Text = tostring(a)
    elseif kind == "Tutorial" then
        local overlay = makePanel("FirstJoinTutorial", UDim2.fromOffset(330, 190),
            UDim2.new(0.5, -165, 0.5, -95))
        local body = makeLabel(overlay,
            "BEM-VINDO À ECLIPSE ARENA\n\nM1 ataca • Q esquiva • F defende\n1–4 skills • R especial • G despertar\nUltimate quando a barra despertar estiver cheia.",
            UDim2.new(1, -20, 1, -55), UDim2.fromOffset(10, 8),
            Color3.fromRGB(225, 235, 255), 16)
        body.TextWrapped = true
        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(120, 32)
        close.Position = UDim2.new(0.5, -60, 1, -40)
        close.Text = "ENTENDI"
        close.TextColor3 = Color3.new(1, 1, 1)
        close.BackgroundColor3 = Color3.fromRGB(45, 125, 130)
        close.Parent = overlay
        close.Activated:Connect(function()
            overlay:Destroy()
        end)
    end
end)

-- Disconnects all per-character and viewport listeners when this HUD is removed.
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
