-- Eclipse Arena original menus: collection, shop, gifts, settings and voice.

local Players=game:GetService("Players")

local RS=game:GetService("ReplicatedStorage")

local Lighting=game:GetService("Lighting")

local Marketplace=game:GetService("MarketplaceService")

local SoundService=game:GetService("SoundService")

local RunService=game:GetService("RunService")

local UIS=game:GetService("UserInputService")

local TweenService=game:GetService("TweenService")

local p=Players.LocalPlayer

local cfg=require(RS.Shared.GameConfig)

local rem=RS:WaitForChild("EclipseRemotes")

local act=rem:WaitForChild("Action")

local notify=rem:WaitForChild("Notify")

local pg=p:WaitForChild("PlayerGui")

    local gui=Instance.new("ScreenGui");
    gui.Name="EclipseMenus";
    gui.ResetOnSpawn=false;
    gui.DisplayOrder=40;
    gui.Parent=pg

    local scale=Instance.new("UIScale");
    scale.Parent=gui

-- Reusable menu widgets.

    local function corner(o,
    r) local c=Instance.new("UICorner");
    c.CornerRadius=UDim.new(0,
    r or
    8);
    c.Parent=o
    end

    local function button(parent,
    txt,
    pos,
    size,
    fn)

    local b=Instance.new("TextButton");
    b.Text=txt;
    b.Position=pos;
    b.Size=size;
    b.BackgroundColor3=Color3.fromRGB(39,
    52,
    69);
    b.TextColor3=Color3.fromRGB(242,
    246,
    252);
    b.Font=Enum.Font.GothamBold;
    b.TextSize=11;
    b.TextWrapped=true;
    b.AutoButtonColor=true;
    b.Parent=parent;
    corner(b);
    b.Activated:Connect(fn);
    return b

    end

    local function text(parent,
    txt,
    pos,
    size)

    local t=Instance.new("TextLabel");
    t.Text=txt;
    t.Position=pos;
    t.Size=size;
    t.BackgroundTransparency=1;
    t.TextColor3=Color3.fromRGB(225,
    235,
    246);
    t.Font=Enum.Font.GothamMedium;
    t.TextSize=12;
    t.TextWrapped=true;
    t.TextXAlignment=Enum.TextXAlignment.Left;
    t.Parent=parent;
    return t

    end

    local function input(parent,
    placeholder,
    pos,
    size)

    local t=Instance.new("TextBox");
    t.PlaceholderText=placeholder;
    t.Text="";
    t.Position=pos;
    t.Size=size;
    t.BackgroundColor3=Color3.fromRGB(26,
    36,
    51);
    t.TextColor3=Color3.new(1,
    1,
    1);
    t.PlaceholderColor3=Color3.fromRGB(155,
    168,
    184);
    t.Font=Enum.Font.Gotham;
    t.TextSize=12;
    t.ClearTextOnFocus=false;
    t.Parent=parent;
    corner(t);
    return t

    end

    local top=Instance.new("Frame");
    top.Name="TopPill";
    top.Size=UDim2.new(.985,
    0,
    0,
    42);
    top.Position=UDim2.new(.0075,
    0,
    0,
    5);
    top.BackgroundColor3=Color3.fromRGB(7,
    10,
    16);
    top.Parent=gui;
    corner(top,
    22)

    local panel=Instance.new("Frame");
    panel.Size=UDim2.new(.88,
    0,
    .78,
    0);
    panel.Position=UDim2.new(.06,
    0,
    .13,
    0);
    panel.BackgroundColor3=Color3.fromRGB(12,
    19,
    30);
    panel.Visible=false;
    panel.Parent=gui;
    corner(panel,
    14)

    local title=text(panel,
    "ECLIPSE ARENA",
    UDim2.fromOffset(14,
    7),
    UDim2.new(1,
    -60,
    0,
    30));
    title.Font=Enum.Font.GothamBlack;
    title.TextSize=18

    button(panel,
    "×",
    UDim2.new(1,
    -42,
    0,
    6),
    UDim2.fromOffset(32,
    30),
    function() panel.Visible=false
    end
    )

    local tabs=Instance.new("Frame");
    tabs.Position=UDim2.fromOffset(10,
    42);
    tabs.Size=UDim2.new(1,
    -20,
    0,
    34);
    tabs.BackgroundTransparency=1;
    tabs.Parent=panel

    local body=Instance.new("ScrollingFrame");
    body.Position=UDim2.fromOffset(10,
    82);
    body.Size=UDim2.new(1,
    -20,
    1,
    -92);
    body.BackgroundTransparency=1;
    body.BorderSizePixel=0;
    body.ScrollBarThickness=5;
    body.AutomaticCanvasSize=Enum.AutomaticSize.Y;
    body.CanvasSize=UDim2.new();
    body.Parent=panel

    local inventory={titles={"Rookie"},
    emotes={},
    skins={},
    flashes={},
    equippedTitle="Rookie",
    equippedEmote="",
    equippedSkin="",
    equippedFlash=""}

-- Local presentation preferences; gameplay authority remains on the server.

    local settings={damage=true,
    shake=true,
    auto=false,
    scale=1,
    sfx=.7,
    music=.7,
    combat=.8,
    shadows=true,
    smoke=true,
    stats=false,
    invert=false,
    gravity=false,
    sunset=false,
    dark=false,
    rain=false}

    local activePage="";
    local activeCollectionTab="Emotes";
    local selectedGiftTarget=nil;
    local selectedGiftName="";
    local giftCategory="Coins";
    local sprint=false;
    local autoSprintActive=false

    local function clear() for _,
    v in ipairs(body:GetChildren()) do
    v:Destroy()
    end
    end

    local function row(y,
    caption,
    fn) return button(body,
    caption,
    UDim2.fromOffset(3,
    y),
    UDim2.new(1,
    -8,
    0,
    38),
    fn)
    end

    local function pageTabs(items,
    selected,
    fn)

    for _,
    v in ipairs(tabs:GetChildren()) do
    v:Destroy()
    end

local w=1/#items

    for i,
    name in ipairs(items) do
    local tabName=name;
    button(tabs,
    tabName,
    UDim2.new((i-1)*w,
    2,
    0,
    0),
    UDim2.new(w,
    -4,
    1,
    0),
    function() fn(tabName)
    end
    )
    end

    end

    local function show(name) activePage=name;
    panel.Visible=true;
    title.Text=name:upper();
    clear();
    for _,
    v in ipairs(tabs:GetChildren()) do
    v:Destroy()
    end
    end

-- Apply presentation settings without changing server-owned combat values.

local function syncSettings()

    for _,
    groupName in ipairs({"EclipseEffects",
    "EclipseMusic",
    "EclipseCombat"}) do
    local g=SoundService:FindFirstChild(groupName);
    if not g then
    g=Instance.new("SoundGroup");
    g.Name=groupName;
    g.Parent=SoundService
    end
    ;
    g.Volume=groupName=="EclipseEffects" and
    settings.sfx or
    groupName=="EclipseMusic" and
    settings.music or
    settings.combat
    end

    p:SetAttribute("EclipseSetting_damage",
    settings.damage);
    p:SetAttribute("EclipseSetting_shake",
    settings.shake)

scale.Scale=settings.scale

Lighting.GlobalShadows=settings.shadows

    local grade=Lighting:FindFirstChild("EclipseLocalGrade") or
    Instance.new("ColorCorrectionEffect");
    grade.Name="EclipseLocalGrade";
    grade.Parent=Lighting

    grade.Saturation=settings.invert and
    -0.9 or
    0;
    grade.Contrast=settings.invert and
    -.45 or
    settings.dark and
    .32 or
    0

    grade.TintColor=settings.invert and
    Color3.fromRGB(185,
    210,
    255) or
    settings.sunset and
    Color3.fromRGB(255,
    190,
    145) or
    Color3.new(1,
    1,
    1)

    Lighting.ClockTime=settings.dark and
    .35 or
    settings.sunset and
    17.5 or
    13.2;
    Lighting.Brightness=settings.dark and
    .65 or
    2

    local fov=workspace.CurrentCamera;
    if fov and
    not pg:FindFirstChild("EclipseDomainCinematic") then
    fov.FieldOfView=settings.gravity and
    73 or
    70
    end

    for _,
    obj in ipairs(game:GetDescendants()) do
    if obj:IsA("Sound") then
    local n=string.lower(obj.Name);
    local group=string.find(n,
    "music") and
    "EclipseMusic" or
    (string.find(n,
    "combat") or
    string.find(n,
    "hit") or
    string.find(n,
    "impact")) and
    "EclipseCombat" or
    "EclipseEffects";
    local g=SoundService:FindFirstChild(group);
    if g then
    obj.SoundGroup=g
    end
    end
    end

    for _,
    d in ipairs(workspace:GetDescendants()) do

    if d:IsA("ParticleEmitter") and
    (string.find(string.lower(d.Name),
    "smoke") or
    string.find(string.lower(d.Name),
    "debris")) then
    d.Enabled=settings.smoke
    end

    end

    for _,
    screen in ipairs(pg:GetChildren()) do
    if screen:IsA("ScreenGui") and
    screen~=gui then
    local u=screen:FindFirstChildOfClass("UIScale") or
    Instance.new("UIScale");
    u.Parent=screen;
    u.Scale=settings.scale
    end
    end

    end

local rainPart

local function updateRain()

    if settings.rain and
    not rainPart then

    rainPart=Instance.new("Part");
    rainPart.Name="EclipseLocalRain";
    rainPart.Anchored=true;
    rainPart.CanCollide=false;
    rainPart.CanTouch=false;
    rainPart.CanQuery=false;
    rainPart.Transparency=1;
    rainPart.Size=Vector3.new(1,
    1,
    1);
    rainPart.Parent=workspace

    local a=Instance.new("Attachment");
    a.Parent=rainPart

    local e=Instance.new("ParticleEmitter");
    e.Name="EclipseRain";
    e.Texture="rbxasset://textures/particles/sparkles_main.dds";
    e.Rate=150;
    e.Lifetime=NumberRange.new(.65,
    1.1);
    e.Speed=NumberRange.new(45,
    60);
    e.Acceleration=Vector3.new(0,
    -18,
    0);
    e.SpreadAngle=Vector2.new(8,
    8);
    e.EmissionDirection=Enum.NormalId.Bottom;
    e.Size=NumberSequence.new(.045);
    e.Transparency=NumberSequence.new(.25);
    e.Parent=a

    elseif
    not settings.rain and
    rainPart then
    rainPart:Destroy();
    rainPart=nil
    end

    end

local function saveSettings()

    syncSettings();
    updateRain();
    act:FireServer("SaveSettings",
    {settings=settings})

    end

    pg.ChildAdded:Connect(function(screen) if screen:IsA("ScreenGui") and
    screen~=gui then
    local u=screen:FindFirstChildOfClass("UIScale") or
    Instance.new("UIScale");
    u.Parent=screen;
    u.Scale=settings.scale
    end
    end
    )

local activeSettingsTab="Geral"

local renderSettings

    local function addToggle(rows,
    label,
    key)

    table.insert(rows,
    {label.." • "..(settings[key] and
    "LIGADO" or
    "DESLIGADO"),
    function() settings[key]=not settings[key];
    saveSettings();
    renderSettings(activeSettingsTab)
    end
    })

    end

renderSettings=function(tab)

    activeSettingsTab=tab;
    show("CONFIGURAÇÕES");
    pageTabs({"Geral",
    "Controles",
    "Áudio",
    "Desempenho",
    "Diversão"},
    tab,
    function(n) renderSettings(n)
    end
    )

local rows={}

    if tab=="Geral" then
    addToggle(rows,
    "Contador de dano",
    "damage");
    addToggle(rows,
    "Tremor de tela",
    "shake");
    addToggle(rows,
    "Correr automático",
    "auto")

    elseif
    tab=="Controles" then
    table.insert(rows,
    {"Correr automático • "..(settings.auto and
    "ON" or
    "OFF"),
    function() settings.auto=not settings.auto;
    saveSettings();
    renderSettings("Controles")
    end
    });
    table.insert(rows,
    {"Bloqueio de layout: use o botão superior para travar/destravar",
    function()
    end
    })

    elseif
    tab=="Áudio" then

    for _,
    v in ipairs({{"Efeitos",
    "sfx"},
    {"Música",
    "music"},
    {"Combate",
    "combat"}}) do
    local settingName,
    settingKey=v[1],
    v[2];
    table.insert(rows,
    {settingName.." • "..math.floor(settings[settingKey]*100).."%",
    function() settings[settingKey]=settings[settingKey]<=0 and
    1 or
    math.max(0,
    settings[settingKey]-.1);
    saveSettings();
    renderSettings("Áudio")
    end
    })
    end

    elseif
    tab=="Desempenho" then
    addToggle(rows,
    "Sombras",
    "shadows");
    addToggle(rows,
    "Fumaça de destruição",
    "smoke");
    addToggle(rows,
    "Contador FPS / ping",
    "stats")

    elseif
    tab=="Diversão" then
    addToggle(rows,
    "Inverter cores",
    "invert");
    addToggle(rows,
    "Gravidade visual (câmera)",
    "gravity");
    addToggle(rows,
    "Pôr do sol",
    "sunset");
    addToggle(rows,
    "Escuridão",
    "dark");
    addToggle(rows,
    "Chuva local",
    "rain")

    end

    table.insert(rows,
    {"Escala da interface • "..string.format("%.2f",
    settings.scale),
    function() settings.scale=settings.scale>=1.3 and
    .75 or
    math.min(1.35,
    settings.scale+.1);
    saveSettings();
    renderSettings(tab)
    end
    })

    for i,
    v in ipairs(rows) do
    row((i-1)*43,
    v[1],
    v[2])
    end

    end

local renderVoice

local function renderCollection(tab)

activeCollectionTab=tab

    show("COLEÇÃO");
    pageTabs({"Emotes",
    "Skins",
    "Títulos",
    "Vitórias"},
    tab,
    function(n) renderCollection(n)
    end
    )

local rows={}

    if tab=="Emotes" then

    for _,
    v in ipairs({{"Dança do Eclipse",
    "Dance",
    180},
    {"Provocação Lunar",
    "Taunt",
    220},
    {"Pose de Poder",
    "Power",
    260},
    {"Reverência",
    "Bow",
    120}}) do

    local id,
    name,
    price=v[2],
    v[1],
    v[3];
    local owned=table.find(inventory.emotes,
    id)~=nil

    table.insert(rows,
    {name.." • "..(owned and
    "Possuído" or
    price.." moedas"),
    function()

    if owned then
    act:FireServer("CollectionEquip",
    {category="Emote",
    id=id});
    act:FireServer("PlayEmote",
    {id=id})
    else
    act:FireServer("CollectionBuy",
    {category="Emote",
    id=id})
    end

    end
    })

    end

    elseif
    tab=="Skins" then

    for _,
    v in ipairs({{"Aurora Azul",
    "Azure",
    350},
    {"Rosa Crepuscular",
    "Rose",
    450},
    {"Menta Astral",
    "Mint",
    500},
    {"Ouro Solar",
    "Gold",
    800}}) do

    local id,
    name,
    price=v[2],
    v[1],
    v[3];
    local owned=table.find(inventory.skins,
    id)~=nil;
    local state=owned and
    (inventory.equippedSkin==id and
    "Equipado" or
    "Equipar") or
    price.." moedas";
    table.insert(rows,
    {name.." • "..state,
    function() act:FireServer(owned and
    "CollectionEquip" or
    "CollectionBuy",
    {category="Skin",
    id=id})
    end
    })

    end

    elseif
    tab=="Títulos" then

    for _,
    v in ipairs(cfg.Cosmetics.Titles) do

    local id,
    name,
    required,
    cost=v.Id,
    v.Name,
    v.RequiredKOs,
    v.Cost;
    local owned=table.find(inventory.titles,
    id)~=nil;
    local state=owned and
    (inventory.equippedTitle==id and
    "Equipado" or
    "Equipar") or
    (required and
    (required.." KOs") or
    (cost.." moedas"))

    table.insert(rows,
    {name.." • "..state,
    function() if owned then
    act:FireServer("CollectionEquip",
    {category="Title",
    id=id})
    elseif
    not required then
    act:FireServer("BuyCosmetic",
    {id=id})
    else
    title.Text="Requer "..required.." KOs"
    end
    end
    })

    end

    elseif
    tab=="Vitórias" then

    for _,
    v in ipairs({{"Nova de Vitória",
    "Nova",
    300},
    {"Chuva de Pétalas",
    "Petals",
    400},
    {"Cometa Final",
    "Comet",
    650}}) do

    local id,
    name,
    price=v[2],
    v[1],
    v[3];
    local owned=table.find(inventory.flashes,
    id)~=nil;
    local state=owned and
    (inventory.equippedFlash==id and
    "Equipado" or
    "Equipar") or
    price.." moedas";
    table.insert(rows,
    {name.." • "..state,
    function() act:FireServer(owned and
    "CollectionEquip" or
    "CollectionBuy",
    {category="Flash",
    id=id})
    end
    })

    end

    end

    if tab=="Emotes" then
    table.insert(rows,
    {"Frases dos lutadores • abrir",
    function() if renderVoice then
    renderVoice()
    end
    end
    })
    end

    for i,
    v in ipairs(rows) do
    row((i-1)*43,
    v[1],
    v[2])
    end

    end

local function renderShop(tab)

    show("LOJA");
    pageTabs({"Loja",
    "Passes",
    "Presentear"},
    tab,
    function(n) renderShop(n)
    end
    )

    if tab=="Loja" then

    local rows={{"Emote surpresa • 250 moedas",
    function() act:FireServer("RandomDrop",
    {category="Emote"})
    end
    },
    {"Skin surpresa • 250 moedas",
    function() act:FireServer("RandomDrop",
    {category="Skin"})
    end
    },
    {"Flash de vitória • 250 moedas",
    function() act:FireServer("RandomDrop",
    {category="Flash"})
    end
    },
    {"Entrega de Refrigerante • +18 HP / 45s",
    function() act:FireServer("UseSoda",
    {})
    end
    },
    {"Entrega de Itens • item aleatório",
    function() act:FireServer("RandomDrop",
    {})
    end
    },
    {"Recompensa diária",
    function() act:FireServer("ClaimDaily",
    {})
    end
    }}

    for i,
    v in ipairs(rows) do
    row((i-1)*43,
    v[1],
    v[2])
    end

    local code=input(body,
    "Código promocional",
    UDim2.fromOffset(4,
    #rows*43),
    UDim2.new(.65,
    0,
    0,
    34))

    button(body,
    "RESGATAR",
    UDim2.new(.68,
    0,
    #rows*43,
    0),
    UDim2.new(.3,
    -8,
    0,
    34),
    function() act:FireServer("RedeemCode",
    {code=code.Text})
    end
    )

    elseif
    tab=="Passes" then

    local rows={};
    for _,
    key in ipairs({"DoubleCoins",
    "VIP",
    "FastAwakening"}) do
    local pass=cfg.Gamepasses[key];
    local passId,
    displayName,
    price=pass.Id,
    pass.DisplayName,
    pass.Price;
    table.insert(rows,
    {displayName.." • "..price.." Robux",
    function() Marketplace:PromptGamePassPurchase(p,
    passId)
    end
    })
    end

    for i,
    v in ipairs(rows) do
    row((i-1)*43,
    v[1],
    v[2])
    end

    elseif
    tab=="Presentear" then

    text(body,
    "1. Escolha o destinatário abaixo. 2. Selecione moedas ou item. 3. Confirme o envio; o outro jogador precisará aceitar.",
    UDim2.fromOffset(4,
    0),
    UDim2.new(1,
    -8,
    0,
    48))

    local amountBox=input(body,
    "Quantidade de moedas (1 a 1000)",
    UDim2.fromOffset(4,
    52),
    UDim2.new(1,
    -8,
    0,
    34))

    local categoryBox=input(body,
    "Tipo: Coins / Emote / Skin / Title / Flash",
    UDim2.fromOffset(4,
    92),
    UDim2.new(1,
    -8,
    0,
    34));
    categoryBox.Text=giftCategory

    local idBox=input(body,
    "ID do item (se for presente de item)",
    UDim2.fromOffset(4,
    132),
    UDim2.new(1,
    -8,
    0,
    34))

    local selected=text(body,
    "Destinatário: "..(selectedGiftName~="" and
    selectedGiftName or
    "nenhum"),
    UDim2.fromOffset(4,
    172),
    UDim2.new(1,
    -8,
    0,
    28))

    local categories={"Coins",
    "Emote",
    "Skin",
    "Title",
    "Flash"}

    for i,
    cat in ipairs(categories) do
    local category=cat;
    button(body,
    category,
    UDim2.new((i-1)/5,
    2,
    0,
    205),
    UDim2.new(.2,
    -4,
    0,
    30),
    function() giftCategory=category;
    renderShop("Presentear")
    end
    )
    end

local y=242

    text(body,
    "Destinatário",
    UDim2.fromOffset(4,
    y),
    UDim2.new(1,
    -8,
    0,
    22));
    y+=24

    for _,
    target in ipairs(Players:GetPlayers()) do
    if target~=p then

    local targetId,
    targetDisplay,
    targetName=target.UserId,
    target.DisplayName,
    target.Name

    row(y,
    "Selecionar "..targetDisplay.."  (@"..targetName..")",
    function() selectedGiftTarget=targetId;
    selectedGiftName=targetDisplay;
    selected.Text="Destinatário: "..targetDisplay
    end
    );
    y+=42

    end
    end

    text(body,
    "Itens que você possui • toque para selecionar",
    UDim2.fromOffset(4,
    y),
    UDim2.new(1,
    -8,
    0,
    22));
    y+=24

local choices={}

    if categoryBox.Text=="Emote" then
    for _,
    id in ipairs(inventory.emotes) do
    table.insert(choices,
    id)
    end

    elseif
    categoryBox.Text=="Skin" then
    for _,
    id in ipairs(inventory.skins) do
    table.insert(choices,
    id)
    end

    elseif
    categoryBox.Text=="Title" then
    for _,
    id in ipairs(inventory.titles) do
    if id~="Rookie" then
    table.insert(choices,
    id)
    end
    end

    elseif
    categoryBox.Text=="Flash" then
    for _,
    id in ipairs(inventory.flashes) do
    table.insert(choices,
    id)
    end
    end

    for _,
    id in ipairs(choices) do
    local itemId=id;
    row(y,
    "Selecionar item • "..itemId,
    function() idBox.Text=itemId
    end
    );
    y+=40
    end

    row(y,
    "CONFIRMAR E ENVIAR PRESENTE",
    function()

    if not selectedGiftTarget then
    title.Text="Escolha um destinatário primeiro.";
    return
    end

    local cat=categoryBox.Text;
    local amount=tonumber(amountBox.Text) or
    0

    if cat~="Coins" and
    cat~="Emote" and
    cat~="Skin" and
    cat~="Title" and
    cat~="Flash" then
    title.Text="Tipo de presente inválido.";
    return
    end

    if cat~="Coins" and
    idBox.Text=="" then
    title.Text="Selecione um item da sua coleção.";
    return
    end

    act:FireServer("GiftOffer",
    {target=selectedGiftTarget,
    category=cat,
    amount=amount,
    id=idBox.Text})

    end
    )

    end

    end

local function renderCharacters(query)

    show("BUSCAR LUTADOR");
    local search=input(body,
    "Digite o nome do lutador",
    UDim2.fromOffset(4,
    0),
    UDim2.new(1,
    -8,
    0,
    36));
    search.Text=query or
    ""

local function fill()

    for _,
    v in ipairs(body:GetChildren()) do
    if v~=search then
    v:Destroy()
    end
    end

    local y=42;
    local q=string.lower(search.Text)

    for id,
    kit in pairs(cfg.Characters) do
    if string.find(string.lower(id.." "..kit.DisplayName),
    q,
    1,
    true) then

    local selectedId,
    displayName=id,
    kit.DisplayName

    row(y,
    displayName.." • selecionar",
    function() act:FireServer("SelectCharacter",
    {id=selectedId});
    panel.Visible=false
    end
    );
    y+=42

    end
    end

    end

    search:GetPropertyChangedSignal("Text"):Connect(fill);
    fill()

    end

local rankingRows={}

    local function renderRanking() show("RANKING GLOBAL");
    if #rankingRows==0 then
    text(body,
    "Carregando classificação global...",
    UDim2.fromOffset(4,
    0),
    UDim2.new(1,
    -8,
    0,
    34))
    else
    for i,
    v in ipairs(rankingRows) do
    row((i-1)*40,
    "#"..i.."  "..tostring(v.Name or
    v.name or
    "Lutador").." • "..tostring(v.KOs or
    v.Value or
    v.value or
    0).." KOs",
    function()
    end
    )
    end
    end
    end

renderVoice=function()

    show("FRASES DO ECLIPSE");
    local lines={"Você não passa do eclipse!",
    "Domínio liberado!",
    "A noite está do meu lado!",
    "Seu próximo passo será o último!",
    "A luz ainda não venceu!",
    "Meu brilho encerra esta batalha!",
    "A arena reconhece meu poder!"}

    for i,
    v in ipairs(lines) do
    local index,
    phrase=i,
    v;
    row((index-1)*43,
    phrase,
    function() act:FireServer("VoiceLine",
    {index=index})
    end
    )
    end

    end

local function renderRules()

    show("REGRAS DO ECLIPSE");
    local rules={"1. Proibidos trapaças, exploits, scripts externos e automações.",
    "2. Respeite todos os jogadores; assédio, ameaças e perseguição não são aceitos.",
    "3. Não publique nomes, mensagens ou conteúdo impróprio.",
    "4. Não abuse de falhas para duplicar moedas, itens ou vantagens.",
    "5. Denuncie problemas à equipe sem retaliar outros jogadores."}

    for i,
    v in ipairs(rules) do
    text(body,
    v,
    UDim2.fromOffset(5,
    (i-1)*48),
    UDim2.new(1,
    -10,
    0,
    42))
    end

    end

local saveSettingsLocal

    task.spawn(function() local old=pg:WaitForChild("EclipseHUD",
    15);
    if old then
    local nav=old:FindFirstChild("TopPill");
    if nav then
    nav.Visible=false
    end
    end
    end
    )

    local names={"Personagens",
    "Loja",
    "Configurações",
    "Emotes",
    "Ranking",
    "Buscar lutador",
    "Bloquear layout",
    "Correr"}

local shopButton

    for i,
    name in ipairs(names) do

local menuName=name

    local navButton=button(top,
    menuName=="Loja" and
    "Loja ◈" or
    menuName,
    UDim2.new((i-1)/8,
    2,
    0,
    5),
    UDim2.new(1/8,
    -4,
    0,
    32),
    function()

    if menuName=="Personagens" or
    menuName=="Buscar lutador" then
    renderCharacters("")

    elseif
    menuName=="Loja" then
    renderShop("Loja")

    elseif
    menuName=="Configurações" then
    renderSettings("Geral")

    elseif
    menuName=="Emotes" then
    renderCollection("Emotes")

    elseif
    menuName=="Ranking" then
    renderRanking()

    elseif
    menuName=="Bloquear layout" then
    local h=pg:FindFirstChild("EclipseHUD");
    local lock=h and
    h:FindFirstChild("LayoutLock",
    true);
    if lock then
    local cfgPanel=h:FindFirstChild("LayoutConfigPanel",
    true);
    if cfgPanel then
    cfgPanel.Visible=true
    end
    ;
    lock:Activate()
    else
    title.Text="Layout sem botão de trava disponível."
    end

    elseif
    menuName=="Correr" then
    sprint=not sprint;
    act:FireServer("Sprint",
    {enabled=sprint})

    end

    end
    )

    if menuName=="Loja" then
    shopButton=navButton
    end

    end

local function refreshShopBalance()

    local stats=p:FindFirstChild("leaderstats");
    local coins=stats and
    stats:FindFirstChild("Coins")

    if shopButton and
    coins then
    shopButton.Text="Loja ◈ "..tostring(coins.Value)
    end

    end

refreshShopBalance()

    task.spawn(function() local stats=p:WaitForChild("leaderstats",
    20);
    local coins=stats and
    stats:WaitForChild("Coins",
    10);
    if coins then
    coins.Changed:Connect(refreshShopBalance);
    refreshShopBalance()
    end
    end
    )

    button(panel,
    "REGRAS DO JOGO",
    UDim2.new(0,
    10,
    1,
    -36),
    UDim2.new(.5,
    -15,
    0,
    28),
    renderRules)

    notify.OnClientEvent:Connect(function(k,
    a,
    b,
    c,
    d)

    if k=="ClientSettings" and
    typeof(a)=="table" then
    for key,
    value in pairs(a) do
    settings[key]=value
    end
    ;
    saveSettingsLocal()

    elseif
    k=="CollectionData" and
    typeof(a)=="table" then
    inventory=a;
    if activePage=="COLEÇÃO" then
    renderCollection(activeCollectionTab)
    end

    elseif
    k=="Message" then
    title.Text=tostring(a)

    elseif
    k=="GiftOffer" then

    show("CONFIRMAR PRESENTE");
    text(body,
    "De: "..tostring(b).." • "..tostring(c).." ("..tostring(d)..")",
    UDim2.fromOffset(4,
    0),
    UDim2.new(1,
    -8,
    0,
    42))

    row(48,
    "ACEITAR PRESENTE",
    function() act:FireServer("GiftAccept",
    {});
    panel.Visible=false
    end
    )

    row(92,
    "RECUSAR PRESENTE",
    function() act:FireServer("GiftDecline",
    {});
    panel.Visible=false
    end
    )

    elseif
    k=="GlobalTop" then
    rankingRows=typeof(a)=="table" and
    a or
    {};
    if activePage=="RANKING GLOBAL" then
    renderRanking()
    end

    elseif
    k=="TitleUnlocked" then
    title.Text="Novo título: "..tostring(b)

    elseif
    k=="VoiceLine" then

    local pl=Players:GetPlayerByUserId(a);
    local head=pl and
    pl.Character and
    pl.Character:FindFirstChild("Head")

    if head then
    local bb=Instance.new("BillboardGui");
    bb.Size=UDim2.fromOffset(235,
    52);
    bb.StudsOffset=Vector3.new(0,
    3.6,
    0);
    bb.Adornee=head;
    bb.AlwaysOnTop=true;
    bb.Parent=gui

    local t=Instance.new("TextLabel");
    t.Size=UDim2.fromScale(1,
    1);
    t.Text=tostring(b);
    t.TextWrapped=true;
    t.BackgroundColor3=Color3.fromRGB(10,
    15,
    25);
    t.TextColor3=Color3.new(1,
    1,
    1);
    t.Font=Enum.Font.GothamBold;
    t.TextSize=12;
    t.Parent=bb;
    corner(t);
    task.delay(3,
    function() bb:Destroy()
    end
    )

    end

    elseif
    k=="PlayEmote" then

    local pl=Players:GetPlayerByUserId(a);
    local ch=pl and
    pl.Character

    if ch then
    local tilt=b=="Dance" and
    .42 or
    b=="Taunt" and
    -.55 or
    b=="Power" and
    .7 or
    -.3

    for _,
    m in ipairs(ch:GetDescendants()) do
    if m:IsA("Motor6D") and
    (m.Name=="LeftShoulder" or
    m.Name=="RightShoulder" or
    m.Name=="Waist" or
    m.Name=="Root") then

    local sign=m.Name=="LeftShoulder" and
    -1 or
    1;
    local original=m.Transform

    local function pose(angle,
    duration) if m.Parent then
    TweenService:Create(m,
    TweenInfo.new(duration,
    Enum.EasingStyle.Back,
    Enum.EasingDirection.Out),
    {Transform=CFrame.Angles(angle*sign,
    0,
    angle)}):Play()
    end
    end

    pose(tilt,
    .25)

    if b=="Dance" then

    task.delay(.28,
    function() pose(-tilt,
    .22)
    end
    );
    task.delay(.54,
    function() pose(tilt,
    .22)
    end
    )

    task.delay(.82,
    function() if m.Parent then
    TweenService:Create(m,
    TweenInfo.new(.3),
    {Transform=original}):Play()
    end
    end
    )

    else

    task.delay(1.1,
    function() if m.Parent then
    TweenService:Create(m,
    TweenInfo.new(.3),
    {Transform=original}):Play()
    end
    end
    )

    end

    end
    end

    end

    elseif
    k=="VictoryFlash" then

    local pl=Players:GetPlayerByUserId(a);
    local root=pl and
    pl.Character and
    pl.Character:FindFirstChild("HumanoidRootPart")

    if root then
    local part=Instance.new("Part");
    part.Anchored=true;
    part.CanCollide=false;
    part.CanQuery=false;
    part.Transparency=1;
    part.Position=root.Position;
    part.Parent=workspace

    local att=Instance.new("Attachment");
    att.Parent=part;
    local em=Instance.new("ParticleEmitter");
    em.Texture="rbxasset://textures/particles/sparkles_main.dds";
    em.Rate=0;
    em.Speed=NumberRange.new(12,
    22);
    em.Lifetime=NumberRange.new(.4,
    .9);
    em.SpreadAngle=Vector2.new(180,
    180);
    em.Color=ColorSequence.new(b=="Petals" and
    Color3.fromRGB(255,
    140,
    190) or
    b=="Comet" and
    Color3.fromRGB(100,
    205,
    255) or
    Color3.fromRGB(255,
    220,
    100));
    em.Parent=att;
    em:Emit(45);
    task.delay(1.2,
    function() part:Destroy()
    end
    )

    end

    end

    end
    )

    local statsLabel=text(gui,
    "",
    UDim2.new(1,
    -150,
    0,
    50),
    UDim2.fromOffset(140,
    40));
    statsLabel.Position=UDim2.new(1,
    -145,
    0,
    52);
    statsLabel.Visible=false

    game.DescendantAdded:Connect(function(obj) if obj:IsA("Sound") then
    local n=string.lower(obj.Name);
    local group=string.find(n,
    "music") and
    "EclipseMusic" or
    (string.find(n,
    "combat") or
    string.find(n,
    "hit") or
    string.find(n,
    "impact")) and
    "EclipseCombat" or
    "EclipseEffects";
    local g=SoundService:FindFirstChild(group);
    if g then
    obj.SoundGroup=g
    end
    end
    end
    )

    workspace.DescendantAdded:Connect(function(obj) if obj:IsA("ParticleEmitter") and
    not settings.smoke and
    (string.find(string.lower(obj.Name),
    "smoke") or
    string.find(string.lower(obj.Name),
    "debris")) then
    obj.Enabled=false
    end
    end
    )

    local last=0;
    local frames=0

RunService.RenderStepped:Connect(function(dt)

    frames+=1;
    if os.clock()-last>=1 then

    local fps=frames;
    frames=0;
    last=os.clock()

    if settings.stats then
    local ping="—";
    pcall(function() ping=tostring(math.floor(Players.LocalPlayer:GetNetworkPing()*1000))
    end
    );
    statsLabel.Text="FPS "..fps.."  •  Ping "..ping.." ms";
    statsLabel.Visible=true
    else
    statsLabel.Visible=false
    end

    end

    if settings.auto then
    local h=p.Character and
    p.Character:FindFirstChildOfClass("Humanoid");
    local moving=h and
    h.MoveDirection.Magnitude>.08;
    if moving~=autoSprintActive then
    autoSprintActive=moving;
    act:FireServer("Sprint",
    {enabled=autoSprintActive})
    end
    elseif
    autoSprintActive then
    autoSprintActive=false;
    act:FireServer("Sprint",
    {enabled=false})
    end

    if settings.gravity and
    workspace.CurrentCamera and
    not pg:FindFirstChild("EclipseDomainCinematic") then
    workspace.CurrentCamera.FieldOfView=73+math.sin(os.clock()*1.35)*1.2
    end

    if rainPart and
    p.Character and
    p.Character:FindFirstChild("HumanoidRootPart") then
    rainPart.Position=p.Character.HumanoidRootPart.Position+Vector3.new(0,
    24,
    0)
    end

    end
    )

    saveSettingsLocal=function() syncSettings();
    updateRain()
    end

    syncSettings();
    updateRain()

    task.spawn(function() while not p:GetAttribute("DataReady") do
    task.wait(.1)
    end
    ;
    act:FireServer("RequestMenuData",
    {})
    end
    )

