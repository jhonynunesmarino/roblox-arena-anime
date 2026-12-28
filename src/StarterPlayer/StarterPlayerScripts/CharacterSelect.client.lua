-- Character roster selection UI.

-- The client displays fighter information and sends selection intent only.

-- The server validates ownership, combat lockout, and the selected character.

local Players = game:GetService("Players")

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)

local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")

local actionRemote = remotes:WaitForChild("Action")

local notifyRemote = remotes:WaitForChild("Notify")

local player = Players.LocalPlayer

-- Screen and main roster panel.

local gui = Instance.new("ScreenGui")

gui.Name = "EclipseSelect"

gui.ResetOnSpawn = false

gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")

panel.Name = "RosterPanel"

    panel.Size = UDim2.new(0.92,
    0,
    0.82,
    0)

    panel.Position = UDim2.new(0.04,
    0,
    0.09,
    0)

    panel.BackgroundColor3 = Color3.fromRGB(10,
    16,
    29)

panel.BackgroundTransparency = 0.04

panel.BorderSizePixel = 0

panel.Parent = gui

local panelCorner = Instance.new("UICorner")

    panelCorner.CornerRadius = UDim.new(0,
    18)

panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")

    panelStroke.Color = Color3.fromRGB(80,
    115,
    165)

panelStroke.Transparency = 0.2

panelStroke.Thickness = 1.5

panelStroke.Parent = panel

-- Heading, roster count, and name/function search.

local heading = Instance.new("TextLabel")

    heading.Size = UDim2.new(1,
    -24,
    0,
    34)

    heading.Position = UDim2.fromOffset(12,
    8)

heading.BackgroundTransparency = 1

heading.Text = "ESCOLHA SEU LUTADOR"

    heading.TextColor3 = Color3.fromRGB(235,
    243,
    255)

heading.Font = Enum.Font.GothamBlack

heading.TextSize = 19

heading.Parent = panel

local subtitle = Instance.new("TextLabel")

    subtitle.Size = UDim2.new(1,
    -24,
    0,
    24)

    subtitle.Position = UDim2.fromOffset(12,
    42)

subtitle.BackgroundTransparency = 1

subtitle.Text = "24 PORTADORES DA ENERGIA ECLIPSE • UNIVERSO ORIGINAL"

    subtitle.TextColor3 = Color3.fromRGB(145,
    170,
    205)

subtitle.Font = Enum.Font.GothamMedium

subtitle.TextSize = 10

subtitle.Parent = panel

local search = Instance.new("TextBox")

search.Name = "RosterSearch"

    search.Size = UDim2.new(1,
    -24,
    0,
    28)

    search.Position = UDim2.fromOffset(12,
    69)

    search.BackgroundColor3 = Color3.fromRGB(22,
    32,
    50)

    search.TextColor3 = Color3.fromRGB(235,
    243,
    255)

    search.PlaceholderColor3 = Color3.fromRGB(140,
    158,
    184)

search.PlaceholderText = "Buscar lutador ou função..."

search.Text = ""

search.ClearTextOnFocus = false

search.Font = Enum.Font.Gotham

search.TextSize = 12

search.Parent = panel

local searchCorner = Instance.new("UICorner")

    searchCorner.CornerRadius = UDim.new(0,
    8)

searchCorner.Parent = search

-- Scrollable two-column fighter card grid.

local list = Instance.new("ScrollingFrame")

list.Name = "FighterGrid"

    list.Size = UDim2.new(1,
    -20,
    1,
    -145)

    list.Position = UDim2.fromOffset(10,
    103)

list.BackgroundTransparency = 1

list.BorderSizePixel = 0

list.ScrollBarThickness = 5

list.AutomaticCanvasSize = Enum.AutomaticSize.Y

list.CanvasSize = UDim2.new()

list.Parent = panel

local grid = Instance.new("UIGridLayout")

    grid.CellSize = UDim2.new(0.5,
    -8,
    0,
    132)

    grid.CellPadding = UDim2.fromOffset(10,
    10)

grid.SortOrder = Enum.SortOrder.LayoutOrder

grid.Parent = list

local padding = Instance.new("UIPadding")

    padding.PaddingTop = UDim.new(0,
    4)

    padding.PaddingBottom = UDim.new(0,
    8)

    padding.PaddingLeft = UDim.new(0,
    3)

    padding.PaddingRight = UDim.new(0,
    3)

padding.Parent = list

local footer = Instance.new("TextLabel")

    footer.Size = UDim2.new(1,
    -20,
    0,
    26)

    footer.Position = UDim2.new(0,
    10,
    1,
    -31)

footer.BackgroundTransparency = 1

footer.Text = "Troca bloqueada durante combate • 5s fora de combate ou spawn seguro"

    footer.TextColor3 = Color3.fromRGB(165,
    180,
    205)

footer.Font = Enum.Font.Gotham

footer.TextSize = 10

footer.TextWrapped = true

footer.Parent = panel

-- Stable order for all 24 original fighters.

local fighterOrder = {

    "Renjiro",

    "Kurogane",

    "Takeshi",

    "Shikuro",

    "Aiko",

    "Kaito",

    "Mira",

    "Rook",

    "Renzo",

    "Goro",

    "Yuna",

    "Daichi",

    "Sora",

    "Kenta",

    "Hina",

    "Ryuji",

    "Yuki",

    "Flora",

    "Raiden",

    "Kenji",

    "Nara",

    "Momo",

    "Saki",

    "KaitoMare",

}

local cards = {}

-- Build a card using only replicated character display data.

    local function createFighterCard(index,
    fighterId)

local info = Config.Characters[fighterId]

    if not info then

    warn("Missing character configuration:",
    fighterId)

return

    end

local card = Instance.new("TextButton")

card.Name = "Card_" .. fighterId

card.LayoutOrder = index

    card.BackgroundColor3 = Color3.fromRGB(24,
    34,
    53)

card.Text = ""

card.Parent = list

local cardCorner = Instance.new("UICorner")

    cardCorner.CornerRadius = UDim.new(0,
    12)

cardCorner.Parent = card

local outline = Instance.new("UIStroke")

outline.Color = info.Accent

outline.Transparency = 0.35

outline.Parent = card

local stripe = Instance.new("Frame")

    stripe.Size = UDim2.new(0,
    5,
    1,
    -14)

    stripe.Position = UDim2.fromOffset(6,
    7)

stripe.BackgroundColor3 = info.Accent

stripe.BorderSizePixel = 0

stripe.Parent = card

local stripeCorner = Instance.new("UICorner")

    stripeCorner.CornerRadius = UDim.new(1,
    0)

stripeCorner.Parent = stripe

local nameLabel = Instance.new("TextLabel")

    nameLabel.Size = UDim2.new(1,
    -24,
    0,
    28)

    nameLabel.Position = UDim2.fromOffset(17,
    7)

nameLabel.BackgroundTransparency = 1

nameLabel.Text = info.DisplayName

nameLabel.TextColor3 = info.Accent

nameLabel.Font = Enum.Font.GothamBlack

nameLabel.TextSize = 13

nameLabel.TextXAlignment = Enum.TextXAlignment.Left

nameLabel.TextTruncate = Enum.TextTruncate.AtEnd

nameLabel.Parent = card

local roleLabel = Instance.new("TextLabel")

    roleLabel.Size = UDim2.new(1,
    -24,
    0,
    17)

    roleLabel.Position = UDim2.fromOffset(17,
    34)

roleLabel.BackgroundTransparency = 1

roleLabel.Text = info.Role .. " • " .. info.Title

    roleLabel.TextColor3 = Color3.fromRGB(205,
    216,
    235)

roleLabel.Font = Enum.Font.GothamBold

roleLabel.TextSize = 9

roleLabel.TextXAlignment = Enum.TextXAlignment.Left

roleLabel.TextTruncate = Enum.TextTruncate.AtEnd

roleLabel.Parent = card

local description = Instance.new("TextLabel")

    description.Size = UDim2.new(1,
    -24,
    0,
    43)

    description.Position = UDim2.fromOffset(17,
    54)

description.BackgroundTransparency = 1

description.Text = info.Description

    description.TextColor3 = Color3.fromRGB(165,
    181,
    205)

description.Font = Enum.Font.Gotham

description.TextSize = 10

description.TextWrapped = true

description.TextXAlignment = Enum.TextXAlignment.Left

description.TextYAlignment = Enum.TextYAlignment.Top

description.Parent = card

local ultimateLabel = Instance.new("TextLabel")

    ultimateLabel.Size = UDim2.new(1,
    -24,
    0,
    22)

    ultimateLabel.Position = UDim2.fromOffset(17,
    101)

ultimateLabel.BackgroundTransparency = 1

ultimateLabel.Text = "ECLIPSE TOTAL: " .. info.Ultimate.Name

ultimateLabel.TextColor3 = info.Accent

ultimateLabel.Font = Enum.Font.GothamBold

ultimateLabel.TextSize = 9

ultimateLabel.TextXAlignment = Enum.TextXAlignment.Left

ultimateLabel.TextTruncate = Enum.TextTruncate.AtEnd

ultimateLabel.Parent = card

card.Activated:Connect(function()

footer.Text = "Solicitando troca para " .. info.DisplayName .. "..."

    actionRemote:FireServer("SelectCharacter",
    {

    id = fighterId,

})

    end
    )

cards[#cards + 1] = {

    button = card,

    info = info,

    id = fighterId,

}

    end

    for index,
    fighterId in ipairs(fighterOrder) do

    createFighterCard(index,
    fighterId)

    end

-- Filter cards locally; this never changes server-owned character state.

local function updateSearch()

local query = string.lower(search.Text)

    for _,
    entry in ipairs(cards) do

local info = entry.info

local searchableText = table.concat({

    info.DisplayName,

    info.Title,

    info.Role,

    info.Description,

    },
    " ")

local matches = query == ""

    or
    string.find(string.lower(searchableText),
    query,
    1,
    true) ~= nil

    entry.button.Parent = matches and
    list or
    nil

    end

    end

-- Filter locally; the server validates each selection request.

search:GetPropertyChangedSignal("Text"):Connect(updateSearch)

-- Server notifications close the selector only after a confirmed selection.

    local selectedConnection = notifyRemote.OnClientEvent:Connect(function(kind,
    value)

    if kind == "Selected" then

gui.Enabled = false

local selectedInfo = Config.Characters[value]

footer.Text = "Lutador equipado: "

    .. (selectedInfo and
    selectedInfo.DisplayName or
    tostring(value))

    elseif
    kind == "Message" and
    typeof(value) == "string" then

footer.Text = value

    end

    end
    )

script.Destroying:Connect(function()

    if selectedConnection.Connected then

selectedConnection:Disconnect()

    end

    end
    )

