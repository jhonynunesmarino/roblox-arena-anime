-- Services and original fighter roster data.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local configOk, Config = pcall(require, ReplicatedStorage.Shared.GameConfig)
if not configOk or typeof(Config) ~= "table" then
    warn("[EclipseCharacterSelect] GameConfig indisponível: " .. tostring(Config))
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
    warn("[EclipseCharacterSelect] Remote " .. name .. " indisponível após tentativas.")
end

local actionRemote = waitForRemote("Action")
local fallbackNotify = Instance.new("BindableEvent")
local notifyRemote = waitForRemote("Notify") or { OnClientEvent = fallbackNotify.Event }
actionRemote = actionRemote or {
    FireServer = function()
        warn("[EclipseCharacterSelect] Ação ignorada: canal do servidor indisponível.")
    end,
}
local player=Players.LocalPlayer

-- Build the responsive character-selection interface.
local gui=Instance.new("ScreenGui")
gui.Name="EclipseSelect"
gui.ResetOnSpawn=false
gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Name="RosterPanel"
panel.Size=UDim2.new(.56,0,.68,0)
panel.Position=UDim2.new(.22,0,.16,0)
panel.BackgroundColor3=Color3.fromRGB(10,16,29)
panel.BackgroundTransparency=.04
panel.BorderSizePixel=0
panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,18)
local stroke=Instance.new("UIStroke")
stroke.Color=Color3.fromRGB(80,115,165)
stroke.Transparency=.2
stroke.Thickness=1.5
stroke.Parent=panel
local heading=Instance.new("TextLabel")
heading.Size=UDim2.new(1,-24,0,34)
heading.Position=UDim2.fromOffset(12,8)
heading.BackgroundTransparency=1
heading.Text="ESCOLHA SEU LUTADOR"
heading.TextColor3=Color3.fromRGB(235,243,255)
heading.Font=Enum.Font.Fantasy
heading.TextSize=19
heading.Parent=panel
local subtitle=Instance.new("TextLabel")
subtitle.Size=UDim2.new(1,-24,0,24)
subtitle.Position=UDim2.fromOffset(12,42)
subtitle.BackgroundTransparency=1
subtitle.Text="24 PORTADORES DA ENERGIA ECLIPSE • UNIVERSO ORIGINAL"
subtitle.Visible=false
subtitle.TextColor3=Color3.fromRGB(145,170,205)
subtitle.Font=Enum.Font.GothamMedium
subtitle.TextSize=10
subtitle.Parent=panel
local search=Instance.new("TextBox")
search.Name="RosterSearch"
search.Size=UDim2.new(1,-24,0,28)
search.Position=UDim2.fromOffset(12,50)
search.BackgroundColor3=Color3.fromRGB(22,32,50)
search.TextColor3=Color3.fromRGB(235,243,255)
search.PlaceholderColor3=Color3.fromRGB(140,158,184)
search.PlaceholderText="Buscar lutador ou função..."
search.Text=""
search.ClearTextOnFocus=false
search.Font=Enum.Font.Gotham
search.TextSize=12
search.Parent=panel
Instance.new("UICorner",search).CornerRadius=UDim.new(0,8)
local list=Instance.new("ScrollingFrame")
list.Name="FighterGrid"
list.Size=UDim2.new(1,-20,1,-122)
list.Position=UDim2.fromOffset(10,82)
list.BackgroundTransparency=1
list.BorderSizePixel=0
list.ScrollBarThickness=5
list.AutomaticCanvasSize=Enum.AutomaticSize.Y
list.CanvasSize=UDim2.new()
list.Parent=panel
local grid=Instance.new("UIGridLayout")
grid.CellSize=UDim2.new(1,-12,0,38)
grid.CellPadding=UDim2.fromOffset(6,5)
grid.SortOrder=Enum.SortOrder.LayoutOrder
grid.Parent=list
local padding=Instance.new("UIPadding")
padding.PaddingTop=UDim.new(0,4)
padding.PaddingBottom=UDim.new(0,8)
padding.PaddingLeft=UDim.new(0,3)
padding.PaddingRight=UDim.new(0,3)
padding.Parent=list
local footer=Instance.new("TextLabel")
footer.Size=UDim2.new(1,-20,0,26)
footer.Position=UDim2.new(0,10,1,-31)
footer.BackgroundTransparency=1
footer.Text="Troca bloqueada durante combate • 5s fora de combate ou spawn seguro"
footer.TextColor3=Color3.fromRGB(165,180,205)
footer.Font=Enum.Font.Gotham
footer.TextSize=10
footer.TextWrapped=true
footer.Parent=panel

-- Build the searchable roster grid.
local cards={}
local order={"Renjiro","Kurogane","Takeshi","Shikuro","Aiko","Kaito","Mira","Rook","Renzo","Goro","Yuna","Daichi","Sora","Kenta","Hina","Ryuji",
    "Yuki","Flora","Raiden","Kenji","Nara","Momo","Saki","KaitoMare"}
for index,id in ipairs(order) do
    local info=Config.Characters[id]
    local card=Instance.new("TextButton")
    card.Name="Card_"..id
    card.LayoutOrder=index
    cards[#cards+1]={button=card,info=info,id=id}
    card.BackgroundColor3=Color3.fromRGB(10,13,19)
    card.Text=""
    card.Parent=list
    Instance.new("UICorner",card).CornerRadius=UDim.new(0,12)
    local outline=Instance.new("UIStroke")
    outline.Color=info.Accent
    outline.Transparency=.35
    outline.Parent=card
    local stripe=Instance.new("Frame")
    stripe.Size=UDim2.new(0,3,1,-8)
    stripe.Position=UDim2.fromOffset(3,4)
    stripe.BackgroundColor3=info.Accent
    stripe.BorderSizePixel=0
    stripe.Parent=card
    Instance.new("UICorner",stripe).CornerRadius=UDim.new(1,0)
    local name=Instance.new("TextLabel")
    name.Size=UDim2.new(1,-24,0,30)
    name.Position=UDim2.fromOffset(12,4)
    name.BackgroundTransparency=1
    name.Text=info.DisplayName
    name.TextColor3=Color3.fromRGB(245,248,252)
    name.Font=Enum.Font.GothamMedium
    name.TextSize=12
    name.TextXAlignment=Enum.TextXAlignment.Left
    name.TextTruncate=Enum.TextTruncate.AtEnd
    name.Parent=card
    local role=Instance.new("TextLabel")
    role.Size=UDim2.new(1,-24,0,17)
    role.Position=UDim2.fromOffset(17,34)
    role.BackgroundTransparency=1
    role.Text=info.Role.." • "..info.Title
    role.TextColor3=Color3.fromRGB(205,216,235)
    role.Font=Enum.Font.GothamBold
    role.TextSize=9
    role.TextXAlignment=Enum.TextXAlignment.Left
    role.TextTruncate=Enum.TextTruncate.AtEnd
    role.Visible=false
    role.Parent=card
    local desc=Instance.new("TextLabel")
    desc.Size=UDim2.new(1,-24,0,43)
    desc.Position=UDim2.fromOffset(17,54)
    desc.BackgroundTransparency=1
    desc.Text=info.Description
    desc.TextColor3=Color3.fromRGB(165,181,205)
    desc.Font=Enum.Font.Gotham
    desc.TextSize=10
    desc.TextWrapped=true
    desc.TextXAlignment=Enum.TextXAlignment.Left
    desc.TextYAlignment=Enum.TextYAlignment.Top
    desc.Visible=false
    desc.Parent=card
    local domain=Instance.new("TextLabel")
    domain.Size=UDim2.new(1,-24,0,22)
    domain.Position=UDim2.fromOffset(17,101)
    domain.BackgroundTransparency=1
    domain.Text="ECLIPSE TOTAL: "..info.Ultimate.Name
    domain.TextColor3=info.Accent
    domain.Font=Enum.Font.GothamBold
    domain.TextSize=9
    domain.TextXAlignment=Enum.TextXAlignment.Left
    domain.TextTruncate=Enum.TextTruncate.AtEnd
    domain.Visible=false
    domain.Parent=card
    card.Activated:Connect(function() footer.Text="Solicitando troca para "..info.DisplayName.."..."
        actionRemote:FireServer("SelectCharacter",{id=id})
    end)
end

-- Filter locally; the server validates every selection request.
search:GetPropertyChangedSignal("Text"):Connect(function()
    local query=string.lower(search.Text)
    for _,entry in ipairs(cards) do
        local haystack=string.lower(entry.info.DisplayName.." "..entry.info.Title.." "..entry.info.Role.." "..entry.info.Description)
        local matches=(query=="" or string.find(haystack,query,1,true)~=nil)
        entry.button.Parent=matches and list or nil
    end
end)

-- Listen for server confirmation and release the connection on teardown.
local selectedConnection=notifyRemote.OnClientEvent:Connect(function(kind,value)
    if kind=="Selected" then
        gui.Enabled=false
        footer.Text="Lutador equipado: "..(Config.Characters[value] and Config.Characters[value].DisplayName or value)
    elseif kind=="Message" and typeof(value)=="string" then
        footer.Text=value
    end
end)
script.Destroying:Connect(function() if selectedConnection.Connected then
        selectedConnection:Disconnect()
    end
end)
