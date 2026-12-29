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
local configOk,cfg=pcall(require,RS.Shared.GameConfig)
if not configOk or typeof(cfg)~="table" then
    warn("[EclipseMenus] GameConfig indisponível; menus em modo de segurança: "..tostring(cfg))
    cfg={Characters={},Cosmetics={Titles={}},Gamepasses={DoubleCoins={Id=0,DisplayName="Moedas em dobro",Price=0},
        VIP={Id=0,DisplayName="VIP",Price=0},FastAwakening={Id=0,DisplayName="Despertar rápido",Price=0}}}
end
local rem=RS:WaitForChild("EclipseRemotes",10)
local actionRemote=rem and rem:WaitForChild("Action",5)
local notifyRemote=rem and rem:WaitForChild("Notify",5)
local act=actionRemote or {FireServer=function() warn("[EclipseMenus] Remote Action indisponível.") end}
local notifySignal=notifyRemote and notifyRemote.OnClientEvent or Instance.new("BindableEvent").Event
local pg=p:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui")
gui.Name="EclipseMenus"
gui.ResetOnSpawn=false
gui.DisplayOrder=40
gui.Parent=pg
local scale=Instance.new("UIScale")
scale.Parent=gui

-- Reusable menu widgets.

local function corner(o,r) local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,r or 8)
    c.Parent=o
end

local function button(parent,txt,pos,size,fn)
    local b=Instance.new("TextButton")
    b.Text=txt
    b.Position=pos
    b.Size=size
    b.BackgroundColor3=Color3.fromRGB(239,243,248)
    b.TextColor3=Color3.fromRGB(38,47,60)
    b.Font=Enum.Font.GothamBold
    b.TextSize=11
    b.TextWrapped=true
    b.AutoButtonColor=true
    b.Parent=parent
    corner(b)
    b.Activated:Connect(fn)
    return b
end

local function text(parent,txt,pos,size)
    local t=Instance.new("TextLabel")
    t.Text=txt
    t.Position=pos
    t.Size=size
    t.BackgroundTransparency=1
    t.TextColor3=Color3.fromRGB(42,51,65)
    t.Font=Enum.Font.GothamMedium
    t.TextSize=12
    t.TextWrapped=true
    t.TextXAlignment=Enum.TextXAlignment.Left
    t.Parent=parent
    return t
end

local function input(parent,placeholder,pos,size)
    local t=Instance.new("TextBox")
    t.PlaceholderText=placeholder
    t.Text=""
    t.Position=pos
    t.Size=size
    t.BackgroundColor3=Color3.fromRGB(248,250,253)
    t.TextColor3=Color3.fromRGB(35,45,60)
    t.PlaceholderColor3=Color3.fromRGB(155,168,184)
    t.Font=Enum.Font.Gotham
    t.TextSize=12
    t.ClearTextOnFocus=false
    t.Parent=parent
    corner(t)
    return t
end
local top=Instance.new("Frame")
top.Name="TopPill"
top.Size=UDim2.fromOffset(360,34)
top.Position=UDim2.new(.5,-180,0,5)
top.ClipsDescendants=true
top.BackgroundColor3=Color3.fromRGB(7,10,16)
top.Parent=gui
corner(top,22)
-- HUD.client.lua owns the single visible navigation pill; keep this legacy
-- menu-layer container hidden to prevent a second empty black pill.
top.Visible=false
local panel=Instance.new("Frame")
panel.Size=UDim2.new(.62,0,.62,0)
panel.Position=UDim2.new(.19,0,.19,0)
panel.BackgroundColor3=Color3.fromRGB(226,233,242)
panel.BackgroundTransparency=.14
panel.Visible=false
panel.Parent=gui
corner(panel,14)
local setMenuOpen
local title=text(panel,"ECLIPSE ARENA",UDim2.fromOffset(14,7),UDim2.new(1,-60,0,30))
title.Font=Enum.Font.Fantasy
title.TextColor3=Color3.fromRGB(32,43,58)
title.TextSize=20
button(panel,"×",UDim2.new(1,-42,0,6),UDim2.fromOffset(32,30),function() setMenuOpen(false)
end)
local tabs=Instance.new("Frame")
tabs.Position=UDim2.fromOffset(10,42)
tabs.Size=UDim2.new(1,-20,0,34)
tabs.BackgroundTransparency=1
tabs.Parent=panel
local body=Instance.new("ScrollingFrame")
body.Position=UDim2.fromOffset(10,82)
body.Size=UDim2.new(1,-20,1,-92)
body.BackgroundTransparency=1
body.BorderSizePixel=0
body.ScrollBarThickness=5
body.AutomaticCanvasSize=Enum.AutomaticSize.Y
body.CanvasSize=UDim2.new()
body.Parent=panel
local inventory={titles={"Rookie"},emotes={},skins={},flashes={},equippedTitle="Rookie",equippedEmote="",equippedSkin="",equippedFlash=""}

-- Local presentation preferences; gameplay authority remains on the server.
local settings={damage=true,shake=true,auto=false,scale=1,sfx=.7,music=.7,combat=.8,shadows=true,smoke=true,stats=false,invert=false,
    gravity=false,sunset=false,dark=false,rain=false}
-- Cache only objects affected by settings; later descendants invalidate incrementally.
local soundCache = {}
local smokeEmitterCache = {}

local function isSmokeEmitter(object)
    if not object:IsA("ParticleEmitter") then
        return false
    end
    local name = string.lower(object.Name)
    return string.find(name, "smoke") ~= nil or string.find(name, "debris") ~= nil
end

local function cacheSound(sound)
    if sound:IsA("Sound") then
        soundCache[sound] = true
    end
end

local function cacheSmokeEmitter(emitter)
    if isSmokeEmitter(emitter) then
        smokeEmitterCache[emitter] = true
    end
end

-- One startup scan; settings changes thereafter only touch cached instances.
for _, object in ipairs(game:GetDescendants()) do
    cacheSound(object)
end
for _, object in ipairs(workspace:GetDescendants()) do
    cacheSmokeEmitter(object)
end

local activePage=""
local activeCollectionTab="Emotes"
local selectedGiftTarget=nil
local selectedGiftName=""
local giftCategory="Coins"
local sprint=false
local autoSprintActive=false

local function clear() for _,v in ipairs(body:GetChildren()) do
        v:Destroy()
    end
end

local function row(y,caption,fn)
    local b=button(body,caption,UDim2.fromOffset(3,y),UDim2.new(1,-8,0,38),fn)
    local roster=activePage=="PERSONAGENS" or activePage=="BUSCAR LUTADOR"
    b.BackgroundColor3=roster and Color3.fromRGB(10,13,19) or Color3.fromRGB(239,243,248)
    b.TextColor3=roster and Color3.fromRGB(245,247,250) or Color3.fromRGB(38,47,60)
    b.Font=roster and Enum.Font.GothamMedium or Enum.Font.Gotham
    b.TextSize=roster and 12 or 11
    return b
end

local function pageTabs(items,selected,fn)
    for _,v in ipairs(tabs:GetChildren()) do v:Destroy() end
    local w=1/#items
    for i,name in ipairs(items) do
        local tabName=name
        local b=button(tabs,tabName,UDim2.new((i-1)*w,2,0,0),UDim2.new(w,-4,1,0),function() fn(tabName) end)
        b.BackgroundTransparency=1
        b.TextColor3=Color3.fromRGB(40,49,64)
        b.Font=Enum.Font.GothamMedium
        b.TextSize=10
        local underline=Instance.new("Frame")
        underline.Name="ActiveUnderline"
        underline.Size=UDim2.new(1,-12,0,3)
        underline.Position=UDim2.new(0,6,1,-3)
        underline.BackgroundColor3=Color3.fromRGB(48,135,232)
        underline.BorderSizePixel=0
        underline.Visible=name==selected
        underline.Parent=b
    end
end

local function show(name) activePage=name
    panel.Visible=true
    local roster=name=="PERSONAGENS" or name=="BUSCAR LUTADOR"
    panel.BackgroundColor3=roster and Color3.fromRGB(9,12,18) or Color3.fromRGB(226,233,242)
    panel.BackgroundTransparency=roster and .02 or .14
    title.Text=name:upper()
    title.TextColor3=roster and Color3.fromRGB(245,248,252) or Color3.fromRGB(32,43,58)
    title.Font=Enum.Font.Fantasy
    clear()
    for _,v in ipairs(tabs:GetChildren()) do
        v:Destroy()
    end
end

-- Apply local presentation settings.

local function syncSettings()
    for _,groupName in ipairs({"EclipseEffects","EclipseMusic","EclipseCombat"}) do
        local g=SoundService:FindFirstChild(groupName)
        if not g then
            g=Instance.new("SoundGroup")
            g.Name=groupName
            g.Parent=SoundService
        end
        g.Volume=groupName=="EclipseEffects" and settings.sfx or groupName=="EclipseMusic" and settings.music or settings.combat
    end
    p:SetAttribute("EclipseSetting_damage",settings.damage)
    p:SetAttribute("EclipseSetting_shake",settings.shake)
    scale.Scale=settings.scale
    Lighting.GlobalShadows=settings.shadows
    local grade=Lighting:FindFirstChild("EclipseLocalGrade") or Instance.new("ColorCorrectionEffect")
    grade.Name="EclipseLocalGrade"
    grade.Parent=Lighting
    grade.Saturation=settings.invert and -0.9 or 0
    grade.Contrast=settings.invert and -.45 or settings.dark and .32 or 0
    grade.TintColor=settings.invert and Color3.fromRGB(185,210,255) or settings.sunset and Color3.fromRGB(255,190,145) or Color3.new(1,1,1)
    Lighting.ClockTime=settings.dark and .35 or settings.sunset and 17.5 or 13.2
    Lighting.Brightness=settings.dark and .65 or 2
    local fov=workspace.CurrentCamera
    if fov and not pg:FindFirstChild("EclipseDomainCinematic") then
        fov.FieldOfView=settings.gravity and 73 or 70
    end
    for sound in pairs(soundCache) do
        if not sound.Parent then
            soundCache[sound] = nil
        else
            local name = string.lower(sound.Name)
            local groupName = string.find(name, "music") and "EclipseMusic"
                or (string.find(name, "combat") or string.find(name, "hit") or string.find(name, "impact"))
                    and "EclipseCombat" or "EclipseEffects"
            local group = SoundService:FindFirstChild(groupName)
            if group then
                sound.SoundGroup = group
            end
        end
    end
    for emitter in pairs(smokeEmitterCache) do
        if not emitter.Parent then
            smokeEmitterCache[emitter] = nil
        else
            emitter.Enabled = settings.smoke
        end
    end
    for _,screen in ipairs(pg:GetChildren()) do
        if screen:IsA("ScreenGui") and screen~=gui then
            local u=screen:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
            u.Parent=screen
            u.Scale=settings.scale
        end
    end
end
local rainPart

local function updateRain()
    if settings.rain and not rainPart then
        rainPart=Instance.new("Part")
        rainPart.Name="EclipseLocalRain"
        rainPart.Anchored=true
        rainPart.CanCollide=false
        rainPart.CanTouch=false
        rainPart.CanQuery=false
        rainPart.Transparency=1
        rainPart.Size=Vector3.new(1,1,1)
        rainPart.Parent=workspace
        local a=Instance.new("Attachment")
        a.Parent=rainPart
        local e=Instance.new("ParticleEmitter")
        e.Name="EclipseRain"
        e.Texture="rbxasset://textures/particles/sparkles_main.dds"
        e.Rate=150
        e.Lifetime=NumberRange.new(.65,1.1)
        e.Speed=NumberRange.new(45,60)
        e.Acceleration=Vector3.new(0,-18,0)
        e.SpreadAngle=Vector2.new(8,8)
        e.EmissionDirection=Enum.NormalId.Bottom
        e.Size=NumberSequence.new(.045)
        e.Transparency=NumberSequence.new(.25)
        e.Parent=a
    elseif not settings.rain and rainPart then
        rainPart:Destroy()
        rainPart=nil
    end
end

local function saveSettings()
    syncSettings()
    updateRain()
    act:FireServer("SaveSettings",{settings=settings})
end
pg.ChildAdded:Connect(function(screen) if screen:IsA("ScreenGui") and screen~=gui then
        local u=screen:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
        u.Parent=screen
        u.Scale=settings.scale
    end
end)
local activeSettingsTab="Geral"
local renderSettings

local function addToggle(rows,label,key)
    table.insert(rows,{label.." • "..(settings[key] and "LIGADO" or "DESLIGADO"),function() settings[key]=not settings[key]
        saveSettings()
        renderSettings(activeSettingsTab)
    end})
end
renderSettings=function(tab)
    activeSettingsTab=tab
    show("CONFIGURAÇÕES")
    pageTabs({"Geral","Controles","Áudio","Desempenho","Diversão"},tab,function(n) renderSettings(n) end)
    local rows={}
    local sliderRows={}
    if tab=="Geral" then
        addToggle(rows,"Contador de dano","damage")
        addToggle(rows,"Tremor de tela","shake")
        addToggle(rows,"Correr automático","auto")
    elseif tab=="Controles" then
        addToggle(rows,"Correr automático","auto")
        table.insert(rows,{"Bloqueio de layout • use o cadeado superior",function()
            local hud=pg:FindFirstChild("EclipseHUD")
            local lockPanel=hud and hud:FindFirstChild("LayoutLockPanel",true)
            if lockPanel then lockPanel.Visible=not lockPanel.Visible end
        end})
        table.insert(rows,{"Redefinir posição dos botões",function()
            local hud=pg:FindFirstChild("EclipseHUD")
            local reset=hud and hud:FindFirstChild("ResetLayout",true)
            if reset then reset:Activate() end
        end})
    elseif tab=="Áudio" then
        sliderRows={{"Efeitos","sfx"},{"Música","music"},{"Combate","combat"}}
    elseif tab=="Desempenho" then
        addToggle(rows,"Sombras","shadows")
        addToggle(rows,"Fumaça de destruição","smoke")
        addToggle(rows,"Contador FPS / ping","stats")
    elseif tab=="Diversão" then
        addToggle(rows,"Inverter cores","invert")
        addToggle(rows,"Gravidade visual","gravity")
        addToggle(rows,"Pôr do sol","sunset")
        addToggle(rows,"Escuridão","dark")
        addToggle(rows,"Chuva local","rain")
    end
    for i,v in ipairs(rows) do
        local b=row((i-1)*43,v[1],v[2])
        local enabled=string.find(v[1],"LIGADO",1,true)~=nil or string.find(v[1],"ON",1,true)~=nil
        local disabled=string.find(v[1],"DESLIGADO",1,true)~=nil or string.find(v[1],"OFF",1,true)~=nil
        if enabled or disabled then
            b.Text=string.match(v[1],"^(.-) •") or v[1]
            b.TextXAlignment=Enum.TextXAlignment.Left
            b.BackgroundColor3=Color3.fromRGB(239,243,248)
            local switch=Instance.new("Frame")
            switch.Name="ToggleState"
            switch.Size=UDim2.fromOffset(46,20)
            switch.Position=UDim2.new(1,-54,.5,-10)
            switch.BackgroundColor3=enabled and Color3.fromRGB(58,174,103) or Color3.fromRGB(202,76,82)
            switch.BorderSizePixel=0
            switch.Parent=b
            local corner=Instance.new("UICorner")
            corner.CornerRadius=UDim.new(1,0)
            corner.Parent=switch
            local state=Instance.new("TextLabel")
            state.Size=UDim2.fromScale(1,1)
            state.BackgroundTransparency=1
            state.Text=enabled and "ON" or "OFF"
            state.TextColor3=Color3.new(1,1,1)
            state.Font=Enum.Font.GothamBold
            state.TextSize=9
            state.Parent=switch
        end
    end
    for i,v in ipairs(sliderRows) do
        local settingName,settingKey=v[1],v[2]
        local y=(i-1)*58
        text(body,settingName,UDim2.fromOffset(8,y),UDim2.new(.34,0,0,28))
        local track=Instance.new("TextButton")
        track.Name="Slider_"..settingKey
        track.Text=""
        track.Position=UDim2.new(.38,0,0,y+8)
        track.Size=UDim2.new(.5,0,0,12)
        track.BackgroundColor3=Color3.fromRGB(180,192,207)
        track.Parent=body
        local fill=Instance.new("Frame")
        fill.Size=UDim2.new(settings[settingKey],0,1,0)
        fill.BackgroundColor3=Color3.fromRGB(69,174,211)
        fill.BorderSizePixel=0
        fill.Parent=track
        local value=text(body,string.format("%.0f%%",settings[settingKey]*100),UDim2.new(.89,0,0,y),UDim2.new(.1,0,0,28))
        fill.Active=false
        local draggingSlider=false
        local function updateSlider(inputObject)
            local px=inputObject and inputObject.Position and inputObject.Position.X or track.AbsolutePosition.X+track.AbsoluteSize.X*.5
            settings[settingKey]=math.clamp((px-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
            fill.Size=UDim2.new(settings[settingKey],0,1,0)
            value.Text=string.format("%.0f%%",settings[settingKey]*100)
        end
        track.InputBegan:Connect(function(inputObject)
            if inputObject.UserInputType==Enum.UserInputType.MouseButton1 or inputObject.UserInputType==Enum.UserInputType.Touch then
                draggingSlider=true
                updateSlider(inputObject)
            end
        end)
        track.InputChanged:Connect(function(inputObject)
            if draggingSlider and (inputObject.UserInputType==Enum.UserInputType.MouseMovement or inputObject.UserInputType==Enum.UserInputType.Touch) then
                updateSlider(inputObject)
            end
        end)
        track.InputEnded:Connect(function(inputObject)
            if draggingSlider and (inputObject.UserInputType==Enum.UserInputType.MouseButton1 or inputObject.UserInputType==Enum.UserInputType.Touch) then
                draggingSlider=false
                saveSettings()
            end
        end)
    end
end

local renderVoice

local function renderCollection(tab)
    activeCollectionTab=tab
    show("COLEÇÃO")
    pageTabs({"Emotes","Skins","Títulos","Vitórias"},tab,function(n) renderCollection(n) end)
    local rows={}
    if tab=="Emotes" then
        for _,v in ipairs({{"Dança do Eclipse","Dance",180},{"Provocação Lunar","Taunt",220},{"Pose de Poder","Power",260},{"Reverência","Bow",120}}) do
            local id,name,price=v[2],v[1],v[3]
            local owned=table.find(inventory.emotes,id)~=nil
            table.insert(rows,{name.." • "..(owned and "Possuído" or price.." moedas"),function()
                if owned then act:FireServer("CollectionEquip",{category="Emote",id=id}); act:FireServer("PlayEmote",{id=id})
                else act:FireServer("CollectionBuy",{category="Emote",id=id}) end
            end})
        end
    elseif tab=="Skins" then
        for _,v in ipairs({{"Aurora Azul","Azure",350},{"Rosa Crepuscular","Rose",450},{"Menta Astral","Mint",500},{"Ouro Solar","Gold",800}}) do
            local id,name,price=v[2],v[1],v[3]
            local owned=table.find(inventory.skins,id)~=nil
            local state=owned and (inventory.equippedSkin==id and "Equipado" or "Equipar") or price.." moedas"
            table.insert(rows,{name.." • "..state,function() act:FireServer(owned and "CollectionEquip" or "CollectionBuy",{category="Skin",id=id}) end})
        end
    elseif tab=="Títulos" then
        for _,v in ipairs(cfg.Cosmetics.Titles) do
            local id,name,required,cost=v.Id,v.Name,v.RequiredKOs,v.Cost
            local owned=table.find(inventory.titles,id)~=nil
            local state=owned and (inventory.equippedTitle==id and "Equipado" or "Equipar") or (required and (required.." KOs") or (cost.." moedas"))
            table.insert(rows,{name.." • "..state,function()
                if owned then act:FireServer("CollectionEquip",{category="Title",id=id})
                elseif not required then act:FireServer("BuyCosmetic",{id=id})
                else title.Text="Requer "..required.." KOs" end
            end})
        end
    elseif tab=="Vitórias" then
        for _,v in ipairs({{"Nova de Vitória","Nova",300},{"Chuva de Pétalas","Petals",400},{"Cometa Final","Comet",650}}) do
            local id,name,price=v[2],v[1],v[3]
            local owned=table.find(inventory.flashes,id)~=nil
            local state=owned and (inventory.equippedFlash==id and "Equipado" or "Equipar") or price.." moedas"
            table.insert(rows,{name.." • "..state,function() act:FireServer(owned and "CollectionEquip" or "CollectionBuy",{category="Flash",id=id}) end})
        end
    end
    if tab=="Emotes" then
        table.insert(rows,{"Frases rápidas • abrir",function() if renderVoice then renderVoice() end end})
    end
    local searchBox=input(body,"Buscar na coleção...",UDim2.fromOffset(3,0),UDim2.new(1,-8,0,30))
    local slotFrame=Instance.new("Frame")
    slotFrame.Name="CollectionSlots"
    slotFrame.Position=UDim2.fromOffset(3,34)
    slotFrame.Size=UDim2.new(1,-8,0,34)
    slotFrame.BackgroundTransparency=1
    slotFrame.Parent=body
    for slot=1,3 do
        local slotIndex=slot
        local equipped=tab=="Emotes" and inventory.equippedEmote or tab=="Skins" and inventory.equippedSkin or tab=="Títulos" and inventory.equippedTitle or inventory.equippedFlash
        local b=button(slotFrame,"SLOT "..slot..(equipped and equipped~="" and (" • "..tostring(equipped)) or " • vazio"),
            UDim2.new((slot-1)/3,2,0,0),UDim2.new(1/3,-4,1,0),function()
                if equipped and equipped~="" then title.Text="Slot "..slotIndex..": "..tostring(equipped) else title.Text="Slot "..slotIndex.." vazio" end
            end)
        b.BackgroundColor3=Color3.fromRGB(219,228,239)
        b.TextColor3=Color3.fromRGB(45,58,76)
        b.TextSize=9
    end
    local entryButtons={}
    for i,v in ipairs(rows) do
        local b=row(74+(i-1)*43,v[1],v[2])
        entryButtons[#entryButtons+1]={button=b,caption=string.lower(v[1])}
    end
    searchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q=string.lower(searchBox.Text)
        for _,entry in ipairs(entryButtons) do entry.button.Visible=q=="" or string.find(entry.caption,q,1,true)~=nil end
    end)
end


local function renderShop(tab)
    show("LOJA")
    pageTabs({"Loja","Passe de Jogo","Produtos","Presentear"},tab,function(n) renderShop(n)
    end)
    if tab=="Loja" then
        local rows={{"Emote surpresa • 250 moedas",function() act:FireServer("RandomDrop",{category="Emote"})
        end},{"Skin surpresa • 250 moedas",function() act:FireServer("RandomDrop",{category="Skin"})
        end},{"Flash de vitória • 250 moedas",function() act:FireServer("RandomDrop",{category="Flash"})
        end},{"Entrega de Refrigerante • +18 HP / 45s",function() act:FireServer("UseSoda",{})
        end},{"Entrega de Itens • item aleatório",function() act:FireServer("RandomDrop",{})
        end},{"Recompensa diária",function() act:FireServer("ClaimDaily",{})
        end}}
        for i,v in ipairs(rows) do
            row((i-1)*43,v[1],v[2])
        end
        local code=input(body,"Código promocional",UDim2.fromOffset(4,#rows*43),UDim2.new(.65,0,0,34))
        button(body,"RESGATAR",UDim2.new(.68,0,#rows*43,0),UDim2.new(.3,-8,0,34),function() act:FireServer("RedeemCode",{code=code.Text})
        end)
    elseif tab=="Produtos" then
        local rows={}
        for _,item in ipairs(cfg.Cosmetics.Titles) do
            local itemId,itemName,cost=item.Id,item.Name,item.Cost
            table.insert(rows,{itemName.." • "..cost.." moedas",function() act:FireServer("BuyCosmetic",{id=itemId}) end})
        end
        for i,v in ipairs(rows) do row((i-1)*43,v[1],v[2]) end
    elseif tab=="Passe de Jogo" then
        local rows={}
        for _,key in ipairs({"DoubleCoins","VIP","FastAwakening"}) do
            local pass=cfg.Gamepasses[key]
            local passId,displayName,price=pass.Id,pass.DisplayName,pass.Price
            table.insert(rows,{displayName.." • "..price.." Robux",function() Marketplace:PromptGamePassPurchase(p,passId)
            end})
        end
        for i,v in ipairs(rows) do
            row((i-1)*43,v[1],v[2])
        end
    elseif tab=="Presentear" then
        text(body,"1. Escolha o destinatário abaixo. 2. Selecione moedas ou item. 3. Confirme o envio; o outro jogador precisará aceitar.",
            UDim2.fromOffset(4,0),UDim2.new(1,-8,0,48))
        local amountBox=input(body,"Quantidade de moedas (1 a 1000)",UDim2.fromOffset(4,52),UDim2.new(1,-8,0,34))
        local categoryBox=input(body,"Tipo: Coins / Emote / Skin / Title / Flash",UDim2.fromOffset(4,92),UDim2.new(1,-8,0,34))
        categoryBox.Text=giftCategory
        local idBox=input(body,"ID do item (se for presente de item)",UDim2.fromOffset(4,132),UDim2.new(1,-8,0,34))
        local selected=text(body,"Destinatário: "..(selectedGiftName~="" and selectedGiftName or "nenhum"),UDim2.fromOffset(4,172),UDim2.new(1,-8,0,28))
        local categories={"Coins","Emote","Skin","Title","Flash"}
        for i,cat in ipairs(categories) do
            local category=cat
            button(body,category,UDim2.new((i-1)/5,2,0,205),UDim2.new(.2,-4,0,30),function() giftCategory=category
                renderShop("Presentear")
            end)
        end
        local y=242
        text(body,"Destinatário",UDim2.fromOffset(4,y),UDim2.new(1,-8,0,22))
        y+=24
        for _,target in ipairs(Players:GetPlayers()) do
            if target~=p then
                local targetId,targetDisplay,targetName=target.UserId,target.DisplayName,target.Name
                row(y,"Selecionar "..targetDisplay.."  (@"..targetName..")",function() selectedGiftTarget=targetId
                    selectedGiftName=targetDisplay
                    selected.Text="Destinatário: "..targetDisplay
                end)
                y+=42
            end
        end
        text(body,"Itens que você possui • toque para selecionar",UDim2.fromOffset(4,y),UDim2.new(1,-8,0,22))
        y+=24
        local choices={}
        if categoryBox.Text=="Emote" then
            for _,id in ipairs(inventory.emotes) do
                table.insert(choices,id)
            end
        elseif categoryBox.Text=="Skin" then
            for _,id in ipairs(inventory.skins) do
                table.insert(choices,id)
            end
        elseif categoryBox.Text=="Title" then
            for _,id in ipairs(inventory.titles) do
                if id~="Rookie" then
                    table.insert(choices,id)
                end
            end
        elseif categoryBox.Text=="Flash" then
            for _,id in ipairs(inventory.flashes) do
                table.insert(choices,id)
            end
        end
        for _,id in ipairs(choices) do
            local itemId=id
            row(y,"Selecionar item • "..itemId,function() idBox.Text=itemId
            end)
            y+=40
        end
        row(y,"CONFIRMAR E ENVIAR PRESENTE",function()
            if not selectedGiftTarget then
                title.Text="Escolha um destinatário primeiro."
                return
            end
            local cat=categoryBox.Text
            local amount=tonumber(amountBox.Text) or 0
            if cat~="Coins" and cat~="Emote" and cat~="Skin" and cat~="Title" and cat~="Flash" then
                title.Text="Tipo de presente inválido."
                return
            end
            if cat~="Coins" and idBox.Text=="" then
                title.Text="Selecione um item da sua coleção."
                return
            end
            act:FireServer("GiftOffer",{target=selectedGiftTarget,category=cat,amount=amount,id=idBox.Text})
        end)
    end
end

local function renderCharacters(query)
    show("PERSONAGENS")
    local search=input(body,"Digite o nome do lutador",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,36))
    search.Text=query or ""

    local function fill()
        for _,v in ipairs(body:GetChildren()) do
            if v~=search then
                v:Destroy()
            end
        end
        local y=42
        local q=string.lower(search.Text)
        for id,kit in pairs(cfg.Characters) do
            if string.find(string.lower(id.." "..kit.DisplayName),q,1,true) then
                local selectedId,displayName=id,kit.DisplayName
                row(y,displayName.." • selecionar",function() act:FireServer("SelectCharacter",{id=selectedId})
                    panel.Visible=false
                end)
                y+=42
            end
        end
    end
    search:GetPropertyChangedSignal("Text"):Connect(fill)
    fill()
end
local rankingRows={}

local function renderProgressHub(tab)
    local selected=tab or "Conquistas"
    show("ECLIPSE • PROGRESSO")
    pageTabs({"Ranking","Conquistas","Missões","Modos"},selected,function(nextTab) renderProgressHub(nextTab) end)
    if selected=="Ranking" then
        if #rankingRows==0 then
            text(body,"A classificação global será exibida quando os dados chegarem do servidor.",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,42))
        else
            for i,v in ipairs(rankingRows) do row((i-1)*40,"#"..i.."  "..tostring(v.Name or v.name or "Lutador").." • "..tostring(v.KOs or v.Value or v.value or 0).." KOs",function() end) end
        end
    elseif selected=="Conquistas" then
        local ls=p:FindFirstChild("leaderstats")
        local kos=ls and ls:FindFirstChild("KOs")
        local total=kos and kos.Value or 0
        local milestones={{"Primeiro impacto",1,"Conquiste seu primeiro KO."},{"Caçador urbano",10,"Alcance 10 KOs."},{"Lenda da arena",50,"Alcance 50 KOs."},{"Mestre Eclipse",100,"Alcance 100 KOs."}}
        for i,item in ipairs(milestones) do
            local unlocked=total>=item[2]
            row((i-1)*48,(unlocked and "✓  " or "◇  ")..item[1].." • "..tostring(math.min(total,item[2])).."/"..item[2].." KOs",function()
                title.Text=item[3]
            end)
        end
    elseif selected=="Missões" then
        local ls=p:FindFirstChild("leaderstats")
        local kos=ls and ls:FindFirstChild("KOs")
        local total=kos and kos.Value or 0
        local tasks={{"Entre na arena",1,"Jogue uma rodada para iniciar sua jornada."},{"Vença um confronto",1,"Consiga 1 KO."},{"Domine o combate",5,"Consiga 5 KOs."},{"Rumo à lenda",15,"Consiga 15 KOs."}}
        for i,item in ipairs(tasks) do
            local progress=math.min(total,item[2])
            row((i-1)*48,item[1].." • "..progress.."/"..item[2],function() title.Text=item[3] end)
        end
    else
        local modes={{"Arena Livre","Combate livre no mapa principal."},{"Treino","Pratique movimentos e habilidades sem pressão."},{"Duelo Eclipse","Confronto direto entre lutadores."},{"Sobrevivência","Enfrente ondas e tente permanecer na arena."}}
        for i,item in ipairs(modes) do
            row((i-1)*52,item[1].." • "..item[2],function() title.Text="Modo: "..item[1].." • selecao de modo ainda nao conectada ao servidor." end)
        end
    end
end
local function renderRanking() renderProgressHub("Ranking") end
renderVoice=function()
    show("FRASES DO ECLIPSE")
    local lines={"Você não passa do eclipse!","Domínio liberado!","A noite está do meu lado!","Seu próximo passo será o último!",
        "A luz ainda não venceu!","Meu brilho encerra esta batalha!","A arena reconhece meu poder!"}
    for i,v in ipairs(lines) do
        local index,phrase=i,v
        row((index-1)*43,phrase,function() act:FireServer("VoiceLine",{index=index})
        end)
    end
end

local function renderRules()
    show("REGRAS DO ECLIPSE")
    local rules={"1. Proibidos trapaças, exploits, scripts externos e automações.",
        "2. Respeite todos os jogadores; assédio, ameaças e perseguição não são aceitos.","3. Não publique nomes, mensagens ou conteúdo impróprio.",
        "4. Não abuse de falhas para duplicar moedas, itens ou vantagens.","5. Denuncie problemas à equipe sem retaliar outros jogadores."}
    for i,v in ipairs(rules) do text(body,v,UDim2.fromOffset(5,(i-1)*48),UDim2.new(1,-10,0,42)) end
end
local function renderQuickHub()
    show("ECLIPSE • CENTRAL")
    pageTabs({"Central","Regras","Frases","Conquistas"},"Central",function(tab)
        if tab=="Regras" then renderRules()
        elseif tab=="Frases" then renderVoice()
        elseif tab=="Conquistas" then renderProgressHub("Conquistas")
        else renderQuickHub() end
    end)
    row(4,"📜  Regras da arena",renderRules)
    row(48,"💬  Frases de combate",renderVoice)
    row(92,"🏆  Conquistas",function() renderProgressHub("Conquistas") end)
end
local saveSettingsLocal
local names={{"X","Fechar"},{"P  Personagens","Personagens"},{"$5","Loja"},{"G","Configurações"},{"B","Coleção"},{"T","Ranking"},{"Q","Buscar lutador"},{"L","Bloquear layout"},{"R","Correr"}}
local menuToggleButton=nil
setMenuOpen=function(open)
    panel.Visible=open
    if menuToggleButton then menuToggleButton.Text=open and "X" or "..." end
    if open then renderQuickHub() end
end
local shopButton
for i,entry in ipairs(names) do
    local glyph,menuName=entry[1],entry[2]
    local navButton=button(top,glyph,UDim2.fromOffset(5+(i-1)*39,3),UDim2.fromOffset(35,28),function()
        if menuName=="Fechar" then
            setMenuOpen(not panel.Visible)
        elseif menuName=="Personagens" or menuName=="Buscar lutador" then
            renderCharacters("")
        elseif menuName=="Loja" then
            renderShop("Loja")
        elseif menuName=="Configurações" then
            renderSettings("Geral")
        elseif menuName=="Coleção" then
            renderCollection("Emotes")
        elseif menuName=="Ranking" then
            renderRanking()
        elseif menuName=="Bloquear layout" then
            local hud=pg:FindFirstChild("EclipseHUD")
            local lockPanel=hud and hud:FindFirstChild("LayoutLockPanel",true)
            if lockPanel then lockPanel.Visible=not lockPanel.Visible end
        elseif menuName=="Correr" then
            sprint=not sprint
            act:FireServer("Sprint",{enabled=sprint})
        end
    end)
    navButton.Name="Nav_"..string.gsub(menuName,"%s+","")
    navButton:SetAttribute("MenuLabel",menuName)
    if menuName=="Fechar" then menuToggleButton=navButton; navButton.Text="..." end
    navButton.BackgroundColor3=Color3.fromRGB(7,10,16)
    navButton.BackgroundTransparency=1
    navButton.TextColor3=Color3.fromRGB(245,248,252)
    navButton.TextSize=menuName=="Personagens" and 12 or 17
    navButton.Font=Enum.Font.GothamBold
    navButton.TextColor3=Color3.fromRGB(255,255,255)
    if menuName=="Loja" then shopButton=navButton end
end

-- A pílula desenhada pelo HUD principal encaminha ações para os menus existentes.
local function dispatchHudMenu(menuName)
    if menuName=="Fechar" then
        setMenuOpen(not panel.Visible)
    elseif menuName=="Personagens" or menuName=="Buscar lutador" then
        renderCharacters("")
    elseif menuName=="Loja" then
        renderShop("Loja")
    elseif menuName=="Configurações" then
        renderSettings("Geral")
    elseif menuName=="Coleção" or menuName=="Emotes" then
        renderCollection("Emotes")
    elseif menuName=="Ranking" then
        renderRanking()
    elseif menuName=="Frases" then
        renderQuickHub()
    elseif menuName=="Bloquear layout" then
        p:SetAttribute("EclipseLayoutLocked",not p:GetAttribute("EclipseLayoutLocked"))
    end
end
local function bindHudMenuEvent(event)
    if event and event:IsA("BindableEvent") then
        event.Event:Connect(dispatchHudMenu)
    end
end
bindHudMenuEvent(pg:FindFirstChild("EclipseMenuAction"))
pg.ChildAdded:Connect(function(child)
    if child.Name=="EclipseMenuAction" then bindHudMenuEvent(child) end
end)

local lockIcon=top:FindFirstChild("Nav_Bloquearlayout")
local function refreshLockIcon()
    if lockIcon then lockIcon.Text=p:GetAttribute("EclipseLayoutLocked") and "L" or "U" end
end
p:GetAttributeChangedSignal("EclipseLayoutLocked"):Connect(refreshLockIcon)
refreshLockIcon()

local function refreshShopBalance()
    local stats=p:FindFirstChild("leaderstats")
    local coins=stats and stats:FindFirstChild("Coins")
    if shopButton and coins then
        shopButton.Text="$"..tostring(coins.Value)
    end
end
refreshShopBalance()
task.spawn(function() local stats=p:WaitForChild("leaderstats",20)
    local coins=stats and stats:WaitForChild("Coins",10)
    if coins then
        coins.Changed:Connect(refreshShopBalance)
        refreshShopBalance()
    end
end)
button(panel,"REGRAS DO JOGO",UDim2.new(0,10,1,-36),UDim2.new(.5,-15,0,28),renderRules)
notifySignal:Connect(function(k,a,b,c,d)
    if k=="ClientSettings" and typeof(a)=="table" then
        for key,value in pairs(a) do
            settings[key]=value
        end
        saveSettingsLocal()
    elseif k=="CollectionData" and typeof(a)=="table" then
        inventory=a
        if activePage=="COLEÇÃO" then
            renderCollection(activeCollectionTab)
        end
    elseif k=="Message" then
        title.Text=tostring(a)
    elseif k=="GiftOffer" then
        show("CONFIRMAR PRESENTE")
        text(body,"De: "..tostring(b).." • "..tostring(c).." ("..tostring(d)..")",UDim2.fromOffset(4,0),UDim2.new(1,-8,0,42))
        row(48,"ACEITAR PRESENTE",function() act:FireServer("GiftAccept",{})
            panel.Visible=false
        end)
        row(92,"RECUSAR PRESENTE",function() act:FireServer("GiftDecline",{})
            panel.Visible=false
        end)
    elseif k=="GlobalTop" then
        rankingRows=typeof(a)=="table" and a or {}
        if activePage=="RANKING GLOBAL" then
            renderRanking()
        end
    elseif k=="TitleUnlocked" then
        title.Text="Novo título: "..tostring(b)
    elseif k=="VoiceLine" then
        local pl=Players:GetPlayerByUserId(a)
        local head=pl and pl.Character and pl.Character:FindFirstChild("Head")
        if head then
            local bb=Instance.new("BillboardGui")
            bb.Size=UDim2.fromOffset(235,52)
            bb.StudsOffset=Vector3.new(0,3.6,0)
            bb.Adornee=head
            bb.AlwaysOnTop=true
            bb.Parent=gui
            local t=Instance.new("TextLabel")
            t.Size=UDim2.fromScale(1,1)
            t.Text=tostring(b)
            t.TextWrapped=true
            t.BackgroundColor3=Color3.fromRGB(10,15,25)
            t.TextColor3=Color3.new(1,1,1)
            t.Font=Enum.Font.GothamBold
            t.TextSize=12
            t.Parent=bb
            corner(t)
            task.delay(3,function() bb:Destroy()
            end)
        end
    elseif k=="PlayEmote" then
        local pl=Players:GetPlayerByUserId(a)
        local ch=pl and pl.Character
        if ch then
            local tilt=b=="Dance" and .42 or b=="Taunt" and -.55 or b=="Power" and .7 or -.3
            for _,m in ipairs(ch:GetDescendants()) do
                if m:IsA("Motor6D") and (m.Name=="LeftShoulder" or m.Name=="RightShoulder" or m.Name=="Waist" or m.Name=="Root") then
                    local sign=m.Name=="LeftShoulder" and -1 or 1
                    local original=m.Transform

                    local function pose(angle,duration) if m.Parent then
                            TweenService:Create(m,TweenInfo.new(duration,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Transform=CFrame.Angles(angle*sign,0,
                                angle)}):Play()
                        end
                    end
                    pose(tilt,.25)
                    if b=="Dance" then
                        task.delay(.28,function() pose(-tilt,.22)
                        end)
                        task.delay(.54,function() pose(tilt,.22)
                        end)
                        task.delay(.82,function() if m.Parent then
                                TweenService:Create(m,TweenInfo.new(.3),{Transform=original}):Play()
                            end
                        end)
                    else
                        task.delay(1.1,function() if m.Parent then
                                TweenService:Create(m,TweenInfo.new(.3),{Transform=original}):Play()
                            end
                        end)
                    end
                end
            end
        end
    elseif k=="VictoryFlash" then
        local pl=Players:GetPlayerByUserId(a)
        local root=pl and pl.Character and pl.Character:FindFirstChild("HumanoidRootPart")
        if root then
            local part=Instance.new("Part")
            part.Anchored=true
            part.CanCollide=false
            part.CanQuery=false
            part.Transparency=1
            part.Position=root.Position
            part.Parent=workspace
            local att=Instance.new("Attachment")
            att.Parent=part
            local em=Instance.new("ParticleEmitter")
            em.Texture="rbxasset://textures/particles/sparkles_main.dds"
            em.Rate=0
            em.Speed=NumberRange.new(12,22)
            em.Lifetime=NumberRange.new(.4,.9)
            em.SpreadAngle=Vector2.new(180,180)
            em.Color=ColorSequence.new(b=="Petals" and Color3.fromRGB(255,140,190) or b=="Comet" and Color3.fromRGB(100,205,255) or
                Color3.fromRGB(255,220,100))
            em.Parent=att
            em:Emit(45)
            task.delay(1.2,function() part:Destroy()
            end)
        end
    end
end)
local statsLabel=text(gui,"",UDim2.new(1,-150,0,50),UDim2.fromOffset(140,40))
statsLabel.Position=UDim2.new(1,-145,0,52)
statsLabel.Visible=false
game.DescendantAdded:Connect(function(object)
    if object:IsA("Sound") then
        cacheSound(object)
        local name = string.lower(object.Name)
        local groupName = string.find(name, "music") and "EclipseMusic"
            or (string.find(name, "combat") or string.find(name, "hit") or string.find(name, "impact"))
                and "EclipseCombat" or "EclipseEffects"
        local group = SoundService:FindFirstChild(groupName)
        if group then
            object.SoundGroup = group
        end
    end
end)

workspace.DescendantAdded:Connect(function(object)
    if isSmokeEmitter(object) then
        cacheSmokeEmitter(object)
        object.Enabled = settings.smoke
    end
end)
local last=0
local frames=0
RunService.RenderStepped:Connect(function(dt)
    frames+=1
    if os.clock()-last>=1 then
        local fps=frames
        frames=0
        last=os.clock()
        if settings.stats then
            local ping="—"
            pcall(function() ping=tostring(math.floor(Players.LocalPlayer:GetNetworkPing()*1000))
            end)
            statsLabel.Text="FPS "..fps.."  •  Ping "..ping.." ms"
            statsLabel.Visible=true
        else statsLabel.Visible=false
        end
    end
    if settings.auto then
        local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local moving=h and h.MoveDirection.Magnitude>.08
        if moving~=autoSprintActive then
            autoSprintActive=moving
            act:FireServer("Sprint",{enabled=autoSprintActive})
        end
    elseif autoSprintActive then
        autoSprintActive=false
        act:FireServer("Sprint",{enabled=false})
    end
    if settings.gravity and workspace.CurrentCamera and not pg:FindFirstChild("EclipseDomainCinematic") then
        workspace.CurrentCamera.FieldOfView=73+math.sin(os.clock()*1.35)*1.2
    end
    if rainPart and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
        rainPart.Position=p.Character.HumanoidRootPart.Position+Vector3.new(0,24,0)
    end
end)
saveSettingsLocal=function() syncSettings()
    updateRain()
end
syncSettings()
updateRain()
local function fitNavigation()
    local camera=workspace.CurrentCamera
    local viewportWidth=camera and camera.ViewportSize.X or 900
    local width=math.clamp(viewportWidth*.70,360,1080)
    local cell=(width-12)/9
    top.Size=UDim2.fromOffset(width,44); top.Position=UDim2.new(.5,-width/2,0,0)
    local index=0
    for _,entry in ipairs(names) do
        local child=top:FindFirstChild("Nav_"..string.gsub(entry[2],"%s+",""))
        if child then
            local person=entry[2]=="Personagens"
            child.Size=UDim2.fromOffset(person and cell*1.65 or cell-2,38)
            child.Position=UDim2.fromOffset(6+index*cell,3)
            index+=person and 1.65 or 1
        end
    end
end
fitNavigation()
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitNavigation) end
task.spawn(function() while not p:GetAttribute("DataReady") do
        task.wait(.1)
    end
    act:FireServer("RequestMenuData",{})
end)
