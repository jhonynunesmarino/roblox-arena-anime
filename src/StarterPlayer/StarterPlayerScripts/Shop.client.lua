-- Client-only shop UI. Gamepass ownership and all purchases are confirmed by Roblox/server.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseShop"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(330, 470)
panel.Position = UDim2.new(0.5, -165, 0.5, -235)
panel.BackgroundColor3 = Color3.fromRGB(16, 20, 36)
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 42)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "LOJA E RECOMPENSAS"
title.TextColor3 = Color3.fromRGB(225, 235, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.Parent = panel

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -36, 0, 7)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.BackgroundColor3 = Color3.fromRGB(130, 55, 65)
closeButton.Parent = panel
closeButton.Activated:Connect(function()
    gui.Enabled = false
end)

-- Creates a consistently styled clickable shop row.
local function createShopButton(text, y, color, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 42)
    button.Position = UDim2.fromOffset(12, y)
    button.BackgroundColor3 = Color3.fromRGB(42, 49, 76)
    button.Text = text
    button.TextColor3 = color or Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.TextWrapped = true
    button.Parent = panel
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    button.Activated:Connect(callback)
    return button
end

for index, item in ipairs(Config.Cosmetics.Titles) do
    createShopButton(item.Name .. " • " .. item.Cost .. " Coins", 48 + (index - 1) * 46,
        item.Color, function()
            actionRemote:FireServer("BuyCosmetic", { id = item.Id })
        end)
end

local passRows = {
    { Key = "DoubleCoins" },
    { Key = "VIP" },
    { Key = "FastAwakening" },
}

-- Prompts a Roblox gamepass purchase only when an ID is configured.
local function promptGamepass(passKey)
    local pass = Config.Gamepasses[passKey]
    if not pass or tonumber(pass.Id) == nil or pass.Id <= 0 then
        title.Text = "Passe em breve"
        task.delay(2, function()
            if title.Parent then
                title.Text = "LOJA E RECOMPENSAS"
            end
        end)
        return
    end

    MarketplaceService:PromptGamePassPurchase(player, pass.Id)
end

for index, pass in ipairs(passRows) do
    local details = Config.Gamepasses[pass.Key]
    local priceLabel = details.Price and (tostring(details.Price) .. " ROBUX") or "VER PREÇO"
    local stateLabel = details.Id > 0 and priceLabel or "EM BREVE"
    createShopButton(details.DisplayName .. " • " .. stateLabel,
        244 + (index - 1) * 46, Color3.fromRGB(255, 215, 115), function()
            promptGamepass(pass.Key)
        end)
end

createShopButton("RESGATAR RECOMPENSA DIÁRIA", 386, Color3.fromRGB(145, 225, 170), function()
    actionRemote:FireServer("ClaimDaily", {})
end)

local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(1, -112, 0, 34)
codeBox.Position = UDim2.fromOffset(12, 432)
codeBox.PlaceholderText = "Código promocional"
codeBox.Text = ""
codeBox.ClearTextOnFocus = false
codeBox.Font = Enum.Font.Gotham
codeBox.TextSize = 13
codeBox.Parent = panel

local redeemButton = Instance.new("TextButton")
redeemButton.Size = UDim2.fromOffset(88, 34)
redeemButton.Position = UDim2.new(1, -100, 0, 432)
redeemButton.Text = "RESGATAR"
redeemButton.Font = Enum.Font.GothamBold
redeemButton.TextSize = 11
redeemButton.TextColor3 = Color3.new(1, 1, 1)
redeemButton.BackgroundColor3 = Color3.fromRGB(55, 105, 135)
redeemButton.Parent = panel
redeemButton.Activated:Connect(function()
    actionRemote:FireServer("RedeemCode", { code = codeBox.Text })
end)

-- Displays server responses without changing authoritative shop state.
local notifyConnection = notifyRemote.OnClientEvent:Connect(function(kind, message)
    if kind == "Message" then
        title.Text = tostring(message)
        task.delay(2.5, function()
            if title.Parent then
                title.Text = "LOJA E RECOMPENSAS"
            end
        end)
    end
end)

script.Destroying:Connect(function()
    if notifyConnection.Connected then notifyConnection:Disconnect() end
end)
