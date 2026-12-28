-- Client-only character selection panel; server validates every requested ID.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseSelect"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(290, 320)
panel.Position = UDim2.new(0, 14, 0, 112)
panel.BackgroundColor3 = Color3.fromRGB(14, 18, 34)
panel.BackgroundTransparency = 0.08
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 16)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(95, 130, 195)
stroke.Transparency = 0.25
stroke.Parent = panel

local heading = Instance.new("TextLabel")
heading.Size = UDim2.new(1, -20, 0, 38)
heading.Position = UDim2.fromOffset(10, 7)
heading.BackgroundTransparency = 1
heading.Text = "ESCOLHA SEU LUTADOR"
heading.TextColor3 = Color3.fromRGB(220, 235, 255)
heading.Font = Enum.Font.GothamBlack
heading.TextSize = 16
heading.Parent = panel

-- Creates one character choice button using shared display-only metadata.
local function createCharacterButton(characterId, index)
    local info = Config.Characters[characterId]
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -22, 0, 52)
    button.Position = UDim2.fromOffset(11, 52 + (index - 1) * 58)
    button.BackgroundColor3 = Color3.fromRGB(35, 43, 68)
    button.Text = info.DisplayName .. "\n" .. info.Role
    button.TextColor3 = info.Accent
    button.TextSize = 14
    button.Font = Enum.Font.GothamBold
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 10)

    button.Activated:Connect(function()
        actionRemote:FireServer("SelectCharacter", { id = characterId })
    end)
end

for index, characterId in ipairs({ "Kael", "Mira", "Rook", "Sable" }) do
    createCharacterButton(characterId, index)
end

-- Collapses the selection panel after the server confirms a valid choice.
local selectedConnection = notifyRemote.OnClientEvent:Connect(function(kind)
    if kind == "Selected" then
        panel.Visible = false
    end
end)

script.Destroying:Connect(function()
    selectedConnection:Disconnect()
end)

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 24)
hint.Position = UDim2.fromOffset(10, 290)
hint.BackgroundTransparency = 1
hint.Text = "Mouse M1 • Q Dash • F Block • 1–4 Skills • G Despertar"
hint.TextColor3 = Color3.fromRGB(160, 175, 205)
hint.TextSize = 10
hint.Font = Enum.Font.Gotham
hint.Parent = panel
