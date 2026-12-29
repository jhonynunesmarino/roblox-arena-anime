-- Client-only shop UI. Gamepass ownership and all purchases are confirmed by Roblox/server.
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local configOk, Config = pcall(require, ReplicatedStorage.Shared.GameConfig)
if not configOk or typeof(Config) ~= "table" then
    warn("[EclipseShop] GameConfig indisponível: " .. tostring(Config))
    return
end

local function waitForRemote(name)
    for attempt = 1, 3 do
        local folder = ReplicatedStorage:WaitForChild("EclipseRemotes", 5)
        local remote = folder and folder:WaitForChild(name, 5)
        if remote then
            return remote
        end
        task.wait(0.25)
    end
    warn("[EclipseShop] Remote " .. name .. " indisponível após tentativas.")
end

local actionRemote = waitForRemote("Action")
local fallbackNotify = Instance.new("BindableEvent")
local notifyRemote = waitForRemote("Notify") or { OnClientEvent = fallbackNotify.Event }
actionRemote = actionRemote or {
    FireServer = function()
        warn("[EclipseShop] Ação ignorada: canal do servidor indisponível.")
    end,
}
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "EclipseShop"
gui.ResetOnSpawn = false
gui.Enabled = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.new(0.62, 0, 0.62, 0)
panel.Position = UDim2.new(0.19, 0, 0.19, 0)
panel.ClipsDescendants = true
panel.BackgroundColor3 = Color3.fromRGB(235, 241, 249)
panel.BackgroundTransparency = 0.08
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -48, 0, 42)
title.Position = UDim2.fromOffset(12, 4)
title.BackgroundTransparency = 1
title.Text = "LOJA E RECOMPENSAS"
title.TextColor3 = Color3.fromRGB(35, 45, 60)
title.Font = Enum.Font.Fantasy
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

-- Store, pass and gifting tabs share a scrollable content region.
local tabBar=Instance.new("Frame")
tabBar.Size=UDim2.new(1,-20,0,34)
tabBar.Position=UDim2.fromOffset(10,44)
tabBar.BackgroundTransparency=1
tabBar.Parent=panel
local tabNames={"LOJA","PASSE DE JOGO","PRODUTOS","PRESENTEAR"}
local pages={}
local activeSection="LOJA"
for _,name in ipairs(tabNames) do
    local page=Instance.new("ScrollingFrame")
    page.Name=name.."Page"
    page.Size=UDim2.new(1,-16,1,-88)
    page.Position=UDim2.fromOffset(8,82)
    page.BackgroundTransparency=1
    page.BorderSizePixel=0
    page.ScrollBarThickness=4
    page.AutomaticCanvasSize=Enum.AutomaticSize.Y
    page.CanvasSize=UDim2.new(0,0,0,0)
    page.Visible=name=="LOJA"
    page.Parent=panel
    pages[name]=page
end
local tabButtons={}
for i,name in ipairs(tabNames) do
    local b=Instance.new("TextButton")
    b.Name=name.."Tab"
    b.Size=UDim2.new(1/4,-5,1,0)
    b.Position=UDim2.new((i-1)/4,0,0,0)
    b.BackgroundColor3=Color3.fromRGB(235,241,249)
    b.Text=name
    b.TextColor3=Color3.fromRGB(40,49,64)
    b.Font=Enum.Font.GothamBold
    b.TextSize=9
    b.Parent=tabBar
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,8)
    b.BackgroundTransparency=1
    local underline=Instance.new("Frame")
    underline.Name="ActiveUnderline"
    underline.Size=UDim2.new(1,-14,0,3)
    underline.Position=UDim2.new(0,7,1,-3)
    underline.BackgroundColor3=Color3.fromRGB(45,132,235)
    underline.BorderSizePixel=0
    underline.Visible=name=="LOJA"
    underline.Parent=b
    tabButtons[name]=b
    b.Activated:Connect(function()
        activeSection=name
        for pageName,page in pairs(pages) do
            page.Visible=pageName==name
            tabButtons[pageName]:FindFirstChild("ActiveUnderline").Visible=pageName==name
        end
    end)
end
local giftTarget=Instance.new("TextBox")
giftTarget.Name="GiftTargetUserId"
giftTarget.Size=UDim2.new(1,-24,0,38)
giftTarget.Position=UDim2.fromOffset(12,10)
giftTarget.PlaceholderText="ID numerico do jogador"
giftTarget.Text=""
giftTarget.ClearTextOnFocus=false
giftTarget.Font=Enum.Font.Gotham
giftTarget.TextSize=13
giftTarget.Parent=pages.PRESENTEAR
local giftAmount=Instance.new("TextBox")
giftAmount.Name="GiftAmount"
giftAmount.Size=UDim2.new(1,-24,0,38)
giftAmount.Position=UDim2.fromOffset(12,58)
giftAmount.PlaceholderText="Quantidade de moedas"
giftAmount.Text=""
giftAmount.ClearTextOnFocus=false
giftAmount.Font=Enum.Font.Gotham
giftAmount.TextSize=13
giftAmount.Parent=pages.PRESENTEAR
local giftSend=Instance.new("TextButton")
giftSend.Size=UDim2.new(1,-24,0,42)
giftSend.Position=UDim2.fromOffset(12,106)
giftSend.BackgroundColor3=Color3.fromRGB(70,125,95)
giftSend.Text="ENVIAR OFERTA DE PRESENTE"
giftSend.TextColor3=Color3.new(1,1,1)
giftSend.Font=Enum.Font.GothamBold
giftSend.TextSize=12
giftSend.Parent=pages.PRESENTEAR
giftSend.Activated:Connect(function()
    local target=tonumber(giftTarget.Text)
    local amount=tonumber(giftAmount.Text)
    if target and amount then
        actionRemote:FireServer("GiftOffer",{target=target,amount=amount})
    else
        title.Text="Informe ID e quantidade validos"
    end
end)
local function createShopButton(text, y, color, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -24, 0, 42)
    button.Position = UDim2.fromOffset(12, y)
    button.Parent = pages[activeSection]
    button.BackgroundColor3 = Color3.fromRGB(42, 49, 76)
    button.Text = text
    button.TextColor3 = color or Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.TextWrapped = true
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 9)
    button.Activated:Connect(callback)
    return button
end

activeSection="PRODUTOS"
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

activeSection="PASSE DE JOGO"
for index, pass in ipairs(passRows) do
    local details = Config.Gamepasses[pass.Key]
    local priceLabel = details.Price and (tostring(details.Price) .. " ROBUX") or "VER PREÇO"
    local stateLabel = details.Id > 0 and priceLabel or "EM BREVE"
    createShopButton(details.DisplayName .. " • " .. stateLabel,
        18 + (index - 1) * 50, Color3.fromRGB(255, 215, 115), function()
            promptGamepass(pass.Key)
        end)
end

activeSection="LOJA"
createShopButton("RESGATAR RECOMPENSA DIÁRIA", 386, Color3.fromRGB(145, 225, 170), function()
    actionRemote:FireServer("ClaimDaily", {})
end)

local codeBox = Instance.new("TextBox")
codeBox.Size = UDim2.new(1, -112, 0, 34)
codeBox.Position = UDim2.fromOffset(12, 432)
codeBox.Parent = pages.LOJA
codeBox.PlaceholderText = "Código promocional"
codeBox.Text = ""
codeBox.ClearTextOnFocus = false
codeBox.Font = Enum.Font.Gotham
codeBox.TextSize = 13
codeBox.Parent = pages.LOJA

local redeemButton = Instance.new("TextButton")
redeemButton.Size = UDim2.fromOffset(88, 34)
redeemButton.Position = UDim2.new(1, -100, 0, 432)
redeemButton.Parent = pages.LOJA
redeemButton.Text = "RESGATAR"
redeemButton.Font = Enum.Font.GothamBold
redeemButton.TextSize = 11
redeemButton.TextColor3 = Color3.new(1, 1, 1)
redeemButton.BackgroundColor3 = Color3.fromRGB(55, 105, 135)
redeemButton.Parent = pages.LOJA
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
