-- HUD.client: responsive Eclipse Station interface.

-- The client handles presentation and input; the server owns gameplay decisions.

-- Navigation, status bars, touch layout, district compass, and server notifications.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local sharedFolder=ReplicatedStorage:FindFirstChild("Shared")
local configModule=sharedFolder and sharedFolder:FindFirstChild("GameConfig")
local configOk, Config = pcall(function()
    if not configModule then error("Shared.GameConfig ainda nao replicado") end
    return require(configModule)
end)
if not configOk or typeof(Config) ~= "table" then
    warn("[EclipseHUD] GameConfig indisponível; carregando HUD em modo de segurança: " .. tostring(Config))
    Config = {
        Characters = {Kaito = {DisplayName = "Eclipse", Skills = {
            {Name = "Habilidade 1", Cooldown = 1}, {Name = "Habilidade 2", Cooldown = 1},
            {Name = "Habilidade 3", Cooldown = 1}, {Name = "Habilidade 4", Cooldown = 1},
        }}},
        Cosmetics = {Titles = {}},
    }
end
local remotes = ReplicatedStorage:FindFirstChild("EclipseRemotes")
local actionRemote = remotes and remotes:FindFirstChild("Action")
local notifyRemote = remotes and remotes:FindFirstChild("Notify")
local action = {FireServer = function(_, ...)
    local folder=ReplicatedStorage:FindFirstChild("EclipseRemotes")
    local remote=folder and folder:FindFirstChild("Action")
    if remote and remote:IsA("RemoteEvent") then remote:FireServer(...) else warn("[EclipseHUD] Remote Action ainda indisponivel.") end
end}
local notify = Instance.new("BindableEvent")
local touch=UserInputService.TouchEnabled
local playerGui=player:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui")
gui.Name="EclipseHUD"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=true
pcall(function() gui.ScreenInsets=Enum.ScreenInsets.None end)
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.DisplayOrder=50
gui.Parent=playerGui
-- Emergency UI is visible immediately and survives failures in optional HUD sections.
local fallback=Instance.new("Frame")
fallback.Name="HUDRecovery"
fallback.Size=UDim2.new(.72,0,0,38)
fallback.Position=UDim2.new(.14,0,0,2)
fallback.BackgroundColor3=Color3.fromRGB(7,9,13)
fallback.BorderSizePixel=0
fallback.Parent=gui
Instance.new("UICorner",fallback).CornerRadius=UDim.new(1,0)
local fallbackText=Instance.new("TextLabel")
fallbackText.Size=UDim2.fromScale(1,1); fallbackText.BackgroundTransparency=1
fallbackText.Text="X     PERSONAGENS       LOJA $5       CONFIG       COLECAO       RANK       BUSCAR       LOCK       CORRER"
fallbackText.TextColor3=Color3.new(1,1,1); fallbackText.Font=Enum.Font.GothamBold; fallbackText.TextScaled=true; fallbackText.Parent=fallback
local fallbackBars=Instance.new("Frame")
fallbackBars.Name="RecoveryBars"; fallbackBars.Size=UDim2.fromOffset(280,24); fallbackBars.Position=UDim2.new(.5,-140,1,-62)
fallbackBars.BackgroundColor3=Color3.fromRGB(95,105,115); fallbackBars.BorderSizePixel=0; fallbackBars.Parent=gui
local fallbackHP=Instance.new("Frame"); fallbackHP.Size=UDim2.new(1,0,0,15); fallbackHP.BackgroundColor3=Color3.fromRGB(145,150,158); fallbackHP.BorderSizePixel=0; fallbackHP.Parent=fallbackBars
local fallbackEclipse=Instance.new("Frame"); fallbackEclipse.Size=UDim2.new(1,0,0,5); fallbackEclipse.Position=UDim2.new(0,0,1,-5); fallbackEclipse.BackgroundColor3=Color3.fromRGB(30,145,220); fallbackEclipse.BorderSizePixel=0; fallbackEclipse.Parent=fallbackBars
local fallbackActions=Instance.new("TextLabel"); fallbackActions.Name="RecoveryActions"; fallbackActions.Size=UDim2.fromOffset(76,300); fallbackActions.Position=UDim2.new(1,-82,.42,0); fallbackActions.BackgroundTransparency=1; fallbackActions.Text="DEF\n\n*\n\nR\n\nM1\n\nUP"; fallbackActions.TextColor3=Color3.new(1,1,1); fallbackActions.Font=Enum.Font.GothamBold; fallbackActions.TextScaled=true; fallbackActions.Parent=gui
local scale=Instance.new("UIScale")
scale.Parent=gui

-- Reusable UI construction helpers.

local function panel(parent,name,size,pos,color)
    local f=Instance.new("Frame")
    f.Name=name
    f.Size=size
    f.Position=pos
    f.BackgroundColor3=color or Color3.fromRGB(18,27,37)
    f.BackgroundTransparency=.07
    f.BorderSizePixel=0
    f.ZIndex=parent:IsA("GuiObject") and parent.ZIndex+1 or 1
    f.Parent=parent
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,12)
    c.Parent=f
    return f
end

local function label(parent,name,value,size,pos,n,color)
    local t=Instance.new("TextLabel")
    t.Name=name
    t.Text=value
    t.Size=size
    t.Position=pos
    t.BackgroundTransparency=1
    t.TextColor3=color or Color3.fromRGB(245,248,250)
    t.Font=Enum.Font.GothamMedium
    t.TextSize=n
    t.TextWrapped=true
    t.ZIndex=parent:IsA("GuiObject") and parent.ZIndex+1 or 1
    t.Parent=parent
    return t
end

local function button(parent,name,value,size,pos,color,callback,circle)
    local b=Instance.new("TextButton")
    b.Name=name
    b.Text=value
    b.Size=size
    b.Position=pos
    b.BackgroundColor3=color
    b.BackgroundTransparency=.05
    b.TextColor3=Color3.new(1,1,1)
    b.Font=Enum.Font.GothamBold
    b.TextSize=12
    b.TextWrapped=true
    b.ZIndex=parent:IsA("GuiObject") and parent.ZIndex+1 or 1
    b.Parent=parent
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(circle and 1 or 0,circle and 0 or 9)
    c.Parent=b
    b.Activated:Connect(callback)
    return b
end

local function makeBar(parent,name,pos,size,color)
    local back=panel(parent,name,size,pos,Color3.fromRGB(58,72,82))
    local fill=panel(back,"Fill",UDim2.fromScale(1,1),UDim2.fromScale(0,0),color)
    return back,fill
end
-- Icons are composed from native vector GuiObjects. This avoids EditableImage's
-- runtime capability/permission gate and avoids relying on unverified asset ids.
local function drawIcon(parent,kind)
    local host=Instance.new("Frame"); host.Name="VectorIcon"; host.Size=UDim2.fromOffset(32,32); host.AnchorPoint=Vector2.new(.5,.5); host.Position=UDim2.fromScale(.5,.5); host.BackgroundTransparency=1; host.Parent=parent
    local function p(n,w,h,x,y,r,round)
        local f=Instance.new("Frame"); f.Name=n; f.Size=UDim2.fromOffset(w,h); f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale(x,y); f.Rotation=r or 0; f.BackgroundColor3=Color3.new(1,1,1); f.BorderSizePixel=0; f.Parent=host
        if round then local u=Instance.new("UICorner"); u.CornerRadius=UDim.new(1,0); u.Parent=f end
    end
    local function ring(n,w,h,x,y)
        local f=Instance.new("Frame"); f.Name=n; f.Size=UDim2.fromOffset(w,h); f.AnchorPoint=Vector2.new(.5,.5); f.Position=UDim2.fromScale(x,y); f.BackgroundTransparency=1; f.Parent=host
        local s=Instance.new("UIStroke"); s.Color=Color3.new(1,1,1); s.Thickness=2; s.Parent=f; local u=Instance.new("UICorner"); u.CornerRadius=UDim.new(1,0); u.Parent=f
    end
    if kind=="person" then p("Head",8,8,.5,.2,0,true); p("Torso",11,12,.5,.57,0,true); p("LegL",4,9,.37,.85,-10,true); p("LegR",4,9,.63,.85,10,true)
    elseif kind=="store" then p("Roof",25,3,.5,.22,-8); p("Awning",22,5,.5,.37); p("Wall",18,12,.5,.66); p("Door",4,9,.5,.72); p("StripeL",3,6,.24,.37); p("StripeR",3,6,.76,.37)
    elseif kind=="gear" then ring("Gear",17,17,.5,.5); p("Hub",6,6,.5,.5,0,true); for i=0,7 do local a=i*math.pi/4; p("Tooth"..i,4,7,.5+.37*math.cos(a),.5+.37*math.sin(a),i*45) end
    elseif kind=="bag" then ring("Bag",17,18,.5,.58); ring("Flap",10,7,.5,.26); p("Pocket",9,2,.5,.64)
    elseif kind=="trophy" then p("Cup",13,11,.5,.34); ring("HandleL",8,8,.23,.36); ring("HandleR",8,8,.77,.36); p("Stem",4,6,.5,.67); p("Base",15,3,.5,.84)
    elseif kind=="search" then ring("Lens",14,14,.43,.42); p("Handle",3,11,.77,.77,-45,true)
    elseif kind=="lock" then ring("Shackle",12,12,.5,.34); p("Body",17,13,.5,.65,0,true); p("Keyhole",3,5,.5,.65,0,true)
    elseif kind=="run" then p("Head",6,6,.65,.18,0,true); p("Body",4,13,.52,.48,-25,true); p("Arm",3,11,.34,.38,45,true); p("LegA",3,13,.36,.79,35,true); p("LegB",3,13,.68,.79,-42,true)
    elseif kind=="shield" then p("Top",18,12,.5,.36); p("Lower",14,15,.5,.68,45); p("Cut",8,12,.5,.65,45)
    elseif kind=="star" then p("Vertical",8,27,.5,.5); p("Horizontal",8,27,.5,.5,90)
    elseif kind=="fist" then for i=0,3 do p("Knuckle"..i,5,9,.29+i*.14,.34,0,true) end; p("Palm",18,12,.5,.64,0,true); p("Thumb",7,5,.23,.65,-35,true)
    elseif kind=="up" then p("Shaft",4,14,.5,.64,0,true); p("ArrowL",4,12,.34,.37,-45,true); p("ArrowR",4,12,.66,.37,45,true)
    elseif kind=="close" then p("SlashA",3,20,.5,.5,45,true); p("SlashB",3,20,.5,.5,-45,true) end
end


-- Icon-only navigation pill with quick lock-on and emote controls.
local score
local pg=playerGui
local top=panel(gui,"TopPill",UDim2.new(0,318,0,34),UDim2.new(.5,-159,0,6),Color3.fromRGB(7,9,13))
top.BackgroundTransparency=.08
top:FindFirstChildOfClass("UICorner").CornerRadius=UDim.new(1,0)
top.ClipsDescendants=true
local navScroll=Instance.new("ScrollingFrame")
navScroll.Name="NavigationItems"
navScroll.Size=UDim2.new(1,-10,1,-6)
navScroll.Position=UDim2.fromOffset(5,3)
navScroll.BackgroundTransparency=1
navScroll.BorderSizePixel=0
navScroll.ScrollBarThickness=0
navScroll.ScrollingDirection=Enum.ScrollingDirection.X
navScroll.AutomaticCanvasSize=Enum.AutomaticSize.X
navScroll.CanvasSize=UDim2.new(0,0,0,0)
navScroll.Parent=top
local navLayout=Instance.new("UIListLayout")
navLayout.FillDirection=Enum.FillDirection.Horizontal
navLayout.SortOrder=Enum.SortOrder.LayoutOrder
navLayout.Padding=UDim.new(0,2)
navLayout.HorizontalAlignment=Enum.HorizontalAlignment.Center
navLayout.Parent=navScroll
local selectGui=pg:FindFirstChild("EclipseSelect")
local shopGui=pg:FindFirstChild("EclipseShop")
pg.ChildAdded:Connect(function(child)
    if child.Name=="EclipseSelect" then selectGui=child
    elseif child.Name=="EclipseShop" then shopGui=child end
end)
local collectionPanel
local settingsPanel
local lockPanel
local emoteWheel
local quickPhrasePanel
local function toggleScreen(screen) if screen then screen.Enabled=not screen.Enabled end end
local nav={}
local function navButton(name,kind,callback,width,caption)
    local b=button(navScroll,name,"",UDim2.fromOffset(width or 46,38),UDim2.fromOffset(0,0),Color3.fromRGB(7,9,13),callback)
    b.BackgroundTransparency=1; b.Text=""; b.LayoutOrder=#navScroll:GetChildren()
    local host=Instance.new("Frame"); host.Name="IconHost"; host.Size=UDim2.fromOffset(30,30); host.Position=UDim2.new(0,caption and 5 or 0,.5,-15); host.BackgroundTransparency=1; host.Parent=b
    drawIcon(host,kind)
    if caption then local t=Instance.new("TextLabel"); t.Name="Caption"; t.BackgroundTransparency=1; t.Position=UDim2.fromOffset(36,0); t.Size=UDim2.new(1,-38,1,0); t.Text=caption; t.TextColor3=Color3.new(1,1,1); t.Font=Enum.Font.GothamBold; t.TextSize=15; t.TextXAlignment=Enum.TextXAlignment.Left; t.Parent=b end
    return b
end
nav[1]=navButton("CloseHUD","close",function()
    if collectionPanel then collectionPanel.Visible=false end
    if settingsPanel then settingsPanel.Visible=false end
    if lockPanel then lockPanel.Visible=false end
    if emoteWheel then emoteWheel.Visible=false end
    if quickPhrasePanel then quickPhrasePanel.Visible=false end
    if shopGui then shopGui.Enabled=false end
    if selectGui then selectGui.Enabled=false end
end)
local closeRing=Instance.new("UIStroke"); closeRing.Color=Color3.new(1,1,1); closeRing.Thickness=1.4; closeRing.Parent=nav[1]
local closeCorner=nav[1]:FindFirstChildOfClass("UICorner"); if closeCorner then closeCorner.CornerRadius=UDim.new(1,0) end
nav[1].Size=UDim2.fromOffset(42,38)
nav[2]=navButton("Characters","person",function() selectGui=selectGui or pg:FindFirstChild("EclipseSelect"); toggleScreen(selectGui) end,150,"Personagens")
nav[3]=navButton("Shop","store",function() shopGui=shopGui or pg:FindFirstChild("EclipseShop"); toggleScreen(shopGui) end,82,"$5")
nav[4]=navButton("Config","gear",function() if settingsPanel then settingsPanel.Visible=not settingsPanel.Visible end end)
nav[5]=navButton("Collection","bag",function() if collectionPanel then collectionPanel.Visible=not collectionPanel.Visible end end)
nav[6]=navButton("Ranking","trophy",function() score.Visible=not score.Visible end)
nav[7]=navButton("SearchFighter","search",function() selectGui=selectGui or pg:FindFirstChild("EclipseSelect"); toggleScreen(selectGui) end)
local locked=false
player:SetAttribute("EclipseLayoutLocked",false)
nav[8]=navButton("LockLayout","lock",function()
    locked=not locked
    if lockPanel then lockPanel.Visible=true end
end)
local running=false
nav[9]=navButton("RunToggle","run",function()
    running=not running
    action:FireServer("Sprint",{enabled=running})
end)
local lockTargetHighlight
local lockOn
lockOn=button(gui,"LockOn","",UDim2.fromOffset(54,54),UDim2.new(0,18,.48,-27),Color3.fromRGB(13,17,24),function()
    if lockTargetHighlight then
        lockTargetHighlight:Destroy(); lockTargetHighlight=nil
        player:SetAttribute("LockOnEnabled",false); return
    end
    local own=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local nearest,distance=nil,100
    if own then
        for _,other in ipairs(Players:GetPlayers()) do
            if other~=player and other.Character then
                local root=other.Character:FindFirstChild("HumanoidRootPart")
                local hum=other.Character:FindFirstChildOfClass("Humanoid")
                local d=root and (root.Position-own.Position).Magnitude or math.huge
                if hum and hum.Health>0 and d<distance then nearest=other; distance=d end
            end
        end
    end
    if nearest and nearest.Character then
        lockTargetHighlight=Instance.new("Highlight")
        lockTargetHighlight.Name="LocalLockOnHighlight"
        lockTargetHighlight.FillTransparency=.78
        lockTargetHighlight.OutlineColor=Color3.fromRGB(80,175,255)
        lockTargetHighlight.Parent=nearest.Character
        player:SetAttribute("LockOnEnabled",true)
    end
end,true)
lockOn.BackgroundTransparency=.34
local lockRing=Instance.new("UIStroke"); lockRing.Color=Color3.fromRGB(235,240,248); lockRing.Thickness=1.5; lockRing.Transparency=.2; lockRing.Parent=lockOn
local lockIconHost=Instance.new("Frame"); lockIconHost.Size=UDim2.fromOffset(34,34); lockIconHost.AnchorPoint=Vector2.new(.5,.5); lockIconHost.Position=UDim2.fromScale(.5,.5); lockIconHost.BackgroundTransparency=1; lockIconHost.Parent=lockOn
drawIcon(lockIconHost,"lock")
local quick=button(gui,"QuickEmotes","...",UDim2.fromOffset(46,46),UDim2.new(1,-58,0,8),Color3.fromRGB(13,17,24),function()
    if quickPhrasePanel then quickPhrasePanel.Visible=not quickPhrasePanel.Visible end
end,true)
quick.BackgroundTransparency=.16
-- Mission and round scoreboard.
local mission=panel(gui,"MissionPill",UDim2.fromOffset(190,30),UDim2.new(0,10,0,55),Color3.fromRGB(25,39,50))
mission.Visible=false
local missionText=label(mission,"Mission","MISSÃO 0 / 10 KOs",UDim2.new(1,-10,1,0),UDim2.fromOffset(5,0),11,
Color3.fromRGB(255,220,150))
local scoreToggle=button(gui,"ScoreToggle","PLACAR ▾",UDim2.fromOffset(92,28),UDim2.new(1,-104,0,55),Color3.fromRGB(25,
39,50),function()
end
)
score=panel(gui,"ScorePanel",UDim2.fromOffset(180,132),UDim2.new(1,-192,0,48),Color3.fromRGB(20,30,40))
score.Visible=false
local scoreText=label(score,"Score","KOs 0 • Streak 0",UDim2.new(1,-12,0,22),UDim2.fromOffset(6,4),11)
local roundText=label(score,"Round","AGUARDANDO",UDim2.new(1,-12,0,24),UDim2.fromOffset(6,28),11,Color3.fromRGB(255,220,
155))
local modeText=label(score,"Mode","LÍDER: —",UDim2.new(1,-12,0,20),UDim2.fromOffset(6,53),10,Color3.fromRGB(130,220,
210))
local pointsText=label(score,"Points","SEUS PONTOS: 0",UDim2.new(1,-12,0,18),UDim2.fromOffset(6,74),10,
Color3.fromRGB(200,190,255))
local topText=label(score,"GlobalTop","TOP GLOBAL • carregando",UDim2.new(1,-12,0,32),UDim2.fromOffset(6,95),9)
scoreToggle.Visible=false
scoreToggle.Activated:Connect(function() score.Visible=not score.Visible
    scoreToggle.Text=score.Visible and "PLACAR ▴" or "PLACAR ▾"
end
)

-- Health, Eclipse meter, and skill dock.
local status=panel(gui,"CombatStatus",UDim2.new(0,touch and 500 or 540,0,64),UDim2.new(.5,touch and -250 or -270,1,-174),Color3.fromRGB(8,12,18))
status.BackgroundTransparency=1
local fighterName=label(status,"FighterName","ECLIPSE ARENA",UDim2.new(1,-18,0,22),UDim2.fromOffset(9,0),18,Color3.fromRGB(255,255,255))
fighterName.Font=Enum.Font.Fantasy
fighterName.TextStrokeColor3=Color3.fromRGB(15,18,24)
fighterName.TextStrokeTransparency=.15
local hpBack,hpFill=makeBar(status,"HP",UDim2.fromOffset(8,25),UDim2.new(1,-16,0,18),Color3.fromRGB(125,132,140))
hpBack.BackgroundColor3=Color3.fromRGB(65,70,78)
hpBack.BackgroundTransparency=.08
local hpText=label(hpBack,"HPText","",UDim2.fromScale(1,1),UDim2.fromScale(0,0),9)
hpText.Visible=false
local eclipseBack,eclipseFill=makeBar(status,"Eclipse",UDim2.fromOffset(8,47),UDim2.new(1,-16,0,6),Color3.fromRGB(30,145,220))
local dock=panel(gui,"SkillDock",UDim2.new(0,touch and 500 or 540,0,42),UDim2.new(.5,touch and -250 or -270,1,-104),Color3.fromRGB(10,14,20))
dock.BackgroundTransparency=1
local skillButtons,skillBars,skillEnds={},{},{}
local characterId=player:GetAttribute("SelectedCharacter") or "Kaito"
local kit=Config.Characters[characterId] or Config.Characters.Kaito
local selected=true
for slot=1,4 do
    local w=touch and 116 or 124
    local b=button(dock,"Skill"..slot,"",UDim2.fromOffset(w,40),UDim2.fromOffset(4+(slot-1)*(w+4),0),Color3.fromRGB(10,14,20),function() action:FireServer("Skill",{slot=slot}) end)
    b.Visible=false
    b.BackgroundTransparency=1
    b.TextSize=touch and 12 or 14
    b.Font=Enum.Font.GothamMedium
    b.TextStrokeColor3=Color3.fromRGB(0,0,0)
    b.TextStrokeTransparency=.18
    local fill=panel(b,"CooldownFill",UDim2.new(1,0,0,2),UDim2.new(0,0,1,-2),Color3.fromRGB(55,175,225))
    fill.Visible=false
    skillButtons[slot],skillBars[slot]=b,fill
end

-- Five compact circular touch actions.
local names={"Dash","Block","Sprint","M1","Jump"}
local glyph={Dash="",Block="",Sprint="",M1="",Jump=""}
local ends,actionButtons={},{}
local layout={}
local dragging,dragStart,startPos
local function resetLayout()
    local positions={Block=UDim2.new(1,-112,.43,-36),Dash=UDim2.new(1,-220,.56,-36),Sprint=UDim2.new(1,-112,.62,-36),M1=UDim2.new(1,-220,.76,-36),Jump=UDim2.new(1,-112,.82,-36)}
    for _,n in ipairs(names) do layout[n]=positions[n]; if actionButtons[n] then actionButtons[n].Position=positions[n] end end
end
local actions={
    Dash=function() action:FireServer("Special",{}) end,
    Block=function() action:FireServer("Block",{enabled=true}) end,
    Sprint=function() running=not running; action:FireServer("Sprint",{enabled=running}) end,
    M1=function() action:FireServer("M1",{}) end,
    Jump=function() local char=player.Character; local hum=char and char:FindFirstChildOfClass("Humanoid"); if hum and hum.Health>0 then hum.Jump=true end end,
}
for _,n in ipairs(names) do
    local size=n=="M1" and 84 or 78
    local b=button(gui,"Touch"..n,glyph[n],UDim2.fromOffset(size,size),UDim2.new(1,-100,.65,0),Color3.fromRGB(18,22,30),actions[n],true)
    b.BackgroundTransparency=.42
    b.TextSize=1; b.Text=""
    b.TextColor3=Color3.fromRGB(255,255,255)
    local kinds={Dash="star",Block="shield",Sprint="run",M1="fist",Jump="up"}
    local ih=Instance.new("Frame"); ih.Name="IconHost"; ih.Size=UDim2.fromOffset(44,44); ih.AnchorPoint=Vector2.new(.5,.5); ih.Position=UDim2.fromScale(.5,.5); ih.BackgroundTransparency=1; ih.Parent=b
    drawIcon(ih,kinds[n])
    local outline=Instance.new("UIStroke")
    outline.Color=Color3.fromRGB(235,240,248)
    outline.Thickness=1.4
    outline.Transparency=.25
    outline.Parent=b
    b.Visible=touch
    actionButtons[n]=b
    b.InputBegan:Connect(function(input)
        if not touch or locked or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        if n=="Block" then action:FireServer("Block",{enabled=true}) end
        dragging=n; dragStart=input.Position; startPos=b.Position
    end)
    b.InputChanged:Connect(function(input)
        if dragging==n and (input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseMovement) then
            local delta=input.Position-dragStart
            local camera=workspace.CurrentCamera
            local vh=camera and camera.ViewportSize.Y or 720
            local safeX=math.clamp(startPos.X.Offset+delta.X,-180,-48)
            local cy=(startPos.Y.Scale*vh+startPos.Y.Offset+delta.Y)/vh
            b.Position=UDim2.new(1,safeX,math.clamp(cy,.24,.92),-22); layout[n]=b.Position
        end
    end)
    b.InputEnded:Connect(function()
        if n=="Block" then action:FireServer("Block",{enabled=false}) end
        if dragging==n then dragging=nil end
    end)
end
resetLayout()

-- Light manga-style translucent menus and radial quick emotes.
local function makeTab(parent,name,x,width,callback)
    local b=button(parent,name,name,UDim2.new(0,width,0,30),UDim2.fromOffset(x,42),Color3.fromRGB(235,241,249),callback)
    b.BackgroundTransparency=1; b.TextColor3=Color3.fromRGB(40,49,64); b.TextSize=9
    local line=Instance.new("Frame"); line.Name="ActiveUnderline"; line.Size=UDim2.new(1,-12,0,3); line.Position=UDim2.new(0,6,1,-3); line.BackgroundColor3=Color3.fromRGB(45,132,235); line.BorderSizePixel=0; line.Visible=false; line.Parent=b
    return b,line
end
local function menuPanel(name,height)
    local p=panel(gui,name,UDim2.new(.88,0,0,height),UDim2.new(.06,0,.16,0),Color3.fromRGB(235,241,249))
    p.BackgroundTransparency=.08; p.ZIndex=20; return p
end
collectionPanel=menuPanel("CollectionPanel",300); collectionPanel.Visible=false
local ct=label(collectionPanel,"CollectionTitle","✧ COLECAO",UDim2.new(1,-48,0,32),UDim2.fromOffset(12,5),18,Color3.fromRGB(30,40,55)); ct.Font=Enum.Font.Fantasy
local collectionTabs={"EMOTES","SKINS","TITULOS","VITORIAS"}
local collectionContent=label(collectionPanel,"CollectionContent","Selecione um item",UDim2.new(1,-20,0,110),UDim2.fromOffset(10,126),12,Color3.fromRGB(45,55,70))
local search=Instance.new("TextBox"); search.Name="CollectionSearch"; search.Size=UDim2.new(1,-20,0,30); search.Position=UDim2.fromOffset(10,82); search.PlaceholderText="Buscar na colecao..."; search.Text=""; search.Font=Enum.Font.Gotham; search.TextSize=12; search.Parent=collectionPanel
local collectionLines={}
for i,name in ipairs(collectionTabs) do
    local _,line=makeTab(collectionPanel,name,8+(i-1)*72,68,function()
        for _,entry in ipairs(collectionLines) do entry.Visible=entry.Name=="Active"..name end
        collectionContent.Text=name=="EMOTES" and "Emotes desbloqueados e equipados" or name=="SKINS" and "Skins desbloqueadas e equipadas" or name=="TITULOS" and "Titulos e conquistas" or "Historico de vitorias"
    end)
    line.Name="Active"..name; line.Visible=i==1; table.insert(collectionLines,line)
end
for i=1,6 do
    local slot=button(collectionPanel,"CollectionSlot"..i,"＋",UDim2.fromOffset(42,42),UDim2.fromOffset(12+(i-1)*48,174),Color3.fromRGB(216,226,239),function() collectionContent.Text="Slot "..i.." • vazio" end,true)
    slot.TextColor3=Color3.fromRGB(80,105,130)
end
button(collectionPanel,"CollectionClose","×",UDim2.fromOffset(30,28),UDim2.new(1,-36,0,5),Color3.fromRGB(185,75,80),function() collectionPanel.Visible=false end)
settingsPanel=menuPanel("SettingsPanel",330); settingsPanel.Visible=false
local st=label(settingsPanel,"SettingsTitle","CONFIGURACOES",UDim2.new(1,-48,0,32),UDim2.fromOffset(12,5),18,Color3.fromRGB(30,40,55)); st.Font=Enum.Font.Fantasy
local settingsContent=label(settingsPanel,"SettingsContent","Preferencias locais",UDim2.new(1,-20,0,24),UDim2.fromOffset(10,82),11,Color3.fromRGB(45,55,70))
local settingsTabs={"GERAL","CONTROLES","AUDIO","DESEMPENHO","DIVERSAO"}
local settingsPages={}
local function toggle(parent,name,y,default)
    local value=default
    local b
    b=button(parent,name,value and "ON" or "OFF",UDim2.fromOffset(58,25),UDim2.new(1,-68,0,y),value and Color3.fromRGB(55,160,100) or Color3.fromRGB(190,70,75),function()
        value=not value; b.BackgroundColor3=value and Color3.fromRGB(55,160,100) or Color3.fromRGB(190,70,75); b.Text=value and "ON" or "OFF"
    end)
end
local function slider(parent,name,y)
    label(parent,name,name,UDim2.new(.48,0,0,24),UDim2.fromOffset(2,y),10,Color3.fromRGB(45,55,70))
    local track=Instance.new("Frame"); track.Size=UDim2.new(.4,0,0,5); track.Position=UDim2.new(.55,0,0,y+10); track.BackgroundColor3=Color3.fromRGB(190,202,218); track.BorderSizePixel=0; track.ZIndex=parent.ZIndex+1; track.Parent=parent
    local fill=Instance.new("Frame"); fill.Size=UDim2.new(.7,0,1,0); fill.BackgroundColor3=Color3.fromRGB(50,135,225); fill.BorderSizePixel=0; fill.ZIndex=track.ZIndex+1; fill.Parent=track
end
for i,name in ipairs(settingsTabs) do
    local _,line=makeTab(settingsPanel,name,4+(i-1)*57,58,function()
        for key,page in pairs(settingsPages) do page.Visible=key==name end
        settingsContent.Text=name.." • preferencias"
    end)
    line.Visible=i==1
    local page=Instance.new("Frame"); page.Name="Page"..name; page.Size=UDim2.new(1,-20,0,190); page.Position=UDim2.fromOffset(10,112); page.BackgroundTransparency=1; page.Visible=i==1; page.ZIndex=settingsPanel.ZIndex+1; page.Parent=settingsPanel; settingsPages[name]=page
    if name=="GERAL" then
        label(page,"CameraLabel","Camera suave",UDim2.new(.6,0,0,24),UDim2.fromOffset(2,4),10,Color3.fromRGB(45,55,70)); toggle(page,"CameraSuave",2,true)
        label(page,"FxLabel","Efeitos visuais",UDim2.new(.6,0,0,24),UDim2.fromOffset(2,38),10,Color3.fromRGB(45,55,70)); toggle(page,"Efeitos",36,true); slider(page,"Brilho",78); slider(page,"Interface",112)
    elseif name=="CONTROLES" then
        label(page,"ControlsHint","Arraste os botoes para mover e use Bloquear para fixar.",UDim2.new(1,0,0,42),UDim2.fromOffset(2,8),10,Color3.fromRGB(45,55,70))
        button(page,"SettingsLock","BLOQUEAR / DESBLOQUEAR",UDim2.fromOffset(170,30),UDim2.fromOffset(2,58),Color3.fromRGB(60,95,130),function() locked=not locked; player:SetAttribute("EclipseLayoutLocked",locked); lockPanel.Visible=true end)
        button(page,"SettingsReset","REDEFINIR LAYOUT",UDim2.fromOffset(140,30),UDim2.fromOffset(2,100),Color3.fromRGB(80,105,130),resetLayout)
    elseif name=="AUDIO" then slider(page,"Musica",8); slider(page,"Efeitos sonoros",48); toggle(page,"Silenciar",92,false)
    elseif name=="DESEMPENHO" then toggle(page,"Baixo desempenho",8,false); toggle(page,"Particulas",44,true); slider(page,"Distancia",88)
    else toggle(page,"Emotes rapidos",8,true); toggle(page,"Frases rapidas",44,true); toggle(page,"Efeitos de tela",88,true) end
end
button(settingsPanel,"SettingsClose","×",UDim2.fromOffset(30,28),UDim2.new(1,-36,0,5),Color3.fromRGB(185,75,80),function() settingsPanel.Visible=false end)
lockPanel=panel(gui,"LayoutLockPanel",UDim2.fromOffset(176,82),UDim2.new(1,-190,0,46),Color3.fromRGB(8,10,15)); lockPanel.Visible=false; lockPanel.ZIndex=30; lockPanel.BackgroundTransparency=.06
label(lockPanel,"LayoutTitle","LAYOUT",UDim2.new(1,-20,0,20),UDim2.fromOffset(10,2),12,Color3.fromRGB(240,244,250))
button(lockPanel,"LockToggle","Bloquear Layout",UDim2.new(1,-12,0,24),UDim2.fromOffset(6,24),Color3.fromRGB(25,29,38),function() locked=not locked; player:SetAttribute("EclipseLayoutLocked",locked); nav[8].Text=locked and "L" or "U" end)
button(lockPanel,"ResetLayout","Redefinir Layout",UDim2.new(1,-12,0,24),UDim2.fromOffset(6,51),Color3.fromRGB(25,29,38),resetLayout)
button(lockPanel,"CloseLayout","×",UDim2.fromOffset(20,20),UDim2.new(1,-24,0,2),Color3.fromRGB(25,29,38),function() lockPanel.Visible=false end)
emoteWheel=menuPanel("EmoteWheel",220); emoteWheel.Size=UDim2.fromOffset(220,220); emoteWheel.Position=UDim2.new(1,-238,.5,-110); emoteWheel.Visible=false; emoteWheel.BackgroundTransparency=1; emoteWheel.ZIndex=30
label(emoteWheel,"EmoteTitle","✧",UDim2.new(1,0,0,24),UDim2.fromOffset(0,8),18,Color3.fromRGB(245,248,252))
local emotes={{"OLA",1},{"BOA LUTA",2},{"VALEU",3},{"DESAFIO",4},{"DANCA",5},{"TCHAU",6}}
for i,item in ipairs(emotes) do
    local angle=(i-1)*math.pi/3-math.pi/2
    local emoteButton=button(emoteWheel,"Emote"..i,item[1],UDim2.fromOffset(62,38),UDim2.fromOffset(88+math.cos(angle)*65-31,105+math.sin(angle)*65-19),Color3.fromRGB(12,16,23),function()
        action:FireServer("PlayEmote",{id=item[2]}); emoteWheel.Visible=false
    end,true)
    emoteButton.BackgroundTransparency=.12; emoteButton.TextColor3=Color3.fromRGB(245,248,252); emoteButton.TextSize=9
end
quickPhrasePanel=panel(gui,"QuickPhrasePanel",UDim2.fromOffset(194,226),UDim2.new(1,-210,0,90),Color3.fromRGB(8,11,17))
quickPhrasePanel.ZIndex=30
quickPhrasePanel.BackgroundTransparency=.05
label(quickPhrasePanel,"QuickPhraseTitle","FRASES RAPIDAS",UDim2.new(1,-12,0,24),UDim2.fromOffset(6,4),12,Color3.fromRGB(245,248,252))
button(quickPhrasePanel,"OpenEmoteWheel","RODA DE EMOTES",UDim2.new(1,-12,0,28),UDim2.fromOffset(6,30),Color3.fromRGB(28,39,54),function()
    quickPhrasePanel.Visible=false
    emoteWheel.Visible=true
end)
local quickPhrases={"Você não passa do eclipse!","Domínio liberado!","A noite está do meu lado!","Seu próximo passo será o último!","A luz ainda não venceu!"}
for i,phrase in ipairs(quickPhrases) do
    local phraseIndex=i
    button(quickPhrasePanel,"QuickPhrase"..i,phrase,UDim2.new(1,-12,0,29),UDim2.fromOffset(6,62+(i-1)*32),Color3.fromRGB(19,25,36),function()
        action:FireServer("VoiceLine",{index=phraseIndex})
        quickPhrasePanel.Visible=false
    end)
end
-- Suppressed legacy status labels remain hidden so existing notifications stay safe.
local districtCompass=label(gui,"DistrictCompass","",UDim2.fromOffset(1,1),UDim2.new(0,0,0,0),1)
districtCompass.Visible=false
local evasion=label(gui,"Evasion","",UDim2.fromOffset(1,1),UDim2.new(0,0,0,0),1)
evasion.Visible=false
local guardStamina=label(gui,"GuardStamina","",UDim2.fromOffset(1,1),UDim2.new(0,0,0,0),1)
guardStamina.Visible=false

-- Character state bindings and viewport adaptation.
local characterConnections={}

local function bindCharacter(char) for _,c in ipairs(characterConnections) do
        c:Disconnect()
    end
    table.clear(characterConnections)
    local hum=char:WaitForChild("Humanoid",10)
    if not hum then
        return
    end

    local function updateGuard()
        local stamina=math.clamp(char:GetAttribute("BlockStamina") or 100,0,100)
        guardStamina.Text=string.format("GUARDA %d%%",math.floor(stamina))
        guardStamina.TextColor3=stamina<25 and Color3.fromRGB(255,135,120) or Color3.fromRGB(185,195,220)
    end
    table.insert(characterConnections,char:GetAttributeChangedSignal("BlockStamina"):Connect(updateGuard))
    updateGuard()
    local function update() local hp=math.clamp(hum.Health/math.max(hum.MaxHealth,1),0,1)
        local e=math.clamp((char:GetAttribute("Awakening") or 0)/100,0,1)
        hpFill.Size=UDim2.fromScale(hp,1)
        eclipseFill.Size=UDim2.fromScale(e,1)
        hpText.Text=string.format("%d%% • %d/%d HP",math.floor(hp*100),math.floor(hum.Health),math.floor(hum.MaxHealth))
    end
    table.insert(characterConnections,hum.HealthChanged:Connect(update))
    table.insert(characterConnections,char:GetAttributeChangedSignal("Awakening"):Connect(update))
    update()
end
if player.Character then
    task.spawn(bindCharacter,player.Character)
end
local charAdded=player.CharacterAdded:Connect(bindCharacter)
local deathPanel=panel(gui,"RespawnPanel",UDim2.fromOffset(270,52),UDim2.new(.5,-135,1,-170),Color3.fromRGB(12,16,24))
deathPanel.BackgroundTransparency=.2
deathPanel.Visible=false
button(deathPanel,"RespawnButton","RENASCER",UDim2.new(1,-12,1,-10),UDim2.fromOffset(6,5),Color3.fromRGB(115,45,52),function() action:FireServer("RequestRespawn",{}) end)
local function watchDeath(char)
    local hum=char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid",10)
    if hum then hum.Died:Connect(function() deathPanel.Visible=true end) end
    deathPanel.Visible=false
end
if player.Character then task.spawn(watchDeath,player.Character) end
player.CharacterAdded:Connect(watchDeath)


local function rebuild() kit=Config.Characters[characterId] or Config.Characters.Kaito
    local titleId=player:GetAttribute("EquippedTitle") or "Rookie"
    local titleName="Novato"
    for _,t in ipairs(Config.Cosmetics.Titles) do
        if t.Id==titleId then
            titleName=t.Name
            break
        end
    end
    fighterName.Text=(player:GetAttribute("IsVIP") and "VIP • " or "")..titleName.."  —  "..kit.DisplayName
    for s,sk in ipairs(kit.Skills) do
        skillButtons[s].Text=tostring(s).."  "..sk.Name
        skillButtons[s].Visible=selected
    end
    for _,n in ipairs(names) do
        actionButtons[n].Visible=touch and selected
    end
end

rebuild()
player:GetAttributeChangedSignal("SelectedCharacter"):Connect(function()
    local current=player:GetAttribute("SelectedCharacter")
    if typeof(current)=="string" and Config.Characters[current] then
        characterId=current
        rebuild()
    end
end)

local function viewport() local cam=workspace.CurrentCamera
    if not cam then
        return
    end
    local v=cam.ViewportSize
    scale.Scale=math.clamp(math.min(v.X/900,v.Y/650),.72,1)
    top.Size = UDim2.new(0,math.clamp(v.X*.60,540,940),0,42)
    top.Position = UDim2.new(.5,-top.Size.X.Offset/2,0,0)
    status.Size=UDim2.new(0,touch and 500 or 540,0,64)
    status.Position=UDim2.new(.5,touch and -250 or -270,1,-174)
    dock.Size=UDim2.new(0,touch and 500 or 540,0,42)
    dock.Position=UDim2.new(.5,touch and -250 or -270,1,-104)
end
local viewportConnection
if workspace.CurrentCamera then
    viewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(viewport)
end
viewport()
local stats=player:WaitForChild("leaderstats",15)
local coins=stats and stats:WaitForChild("Coins",10)

local function updateCoins() local cap=nav[3]:FindFirstChild("Caption"); if cap then cap.Text="$"..tostring(coins and coins.Value or 5) end
end
local coinsConnection
if coins then
    coinsConnection = coins.Changed:Connect(updateCoins)
end
updateCoins()

-- District compass and cooldown display.
local lastDistrictUpdate=0
task.spawn(function() while gui.Parent do
        local ls=player:FindFirstChild("leaderstats")
        if os.clock()-lastDistrictUpdate>.5 then
            lastDistrictUpdate=os.clock()
            local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local p=root.Position
                local district="ESTAÇÃO ECLIPSE"
                if p.X>560 and p.Z<260 and p.Z>-260 then
                    district="AVENIDA NEON"
                elseif
                p.X>250 and p.X<560 and p.Z>=-150 and p.Z<=150 then
                    district="CRUZAMENTO CENTRAL"
                elseif
                p.X>250 and p.Z>150 and p.Z<520 then
                    district=p.X>560 and "TELHADOS" or "BECOS / RUELAS"
                elseif
                p.X>250 and p.Z< -200 then
                    district="PARQUE E PRAÇA"
                end
                districtCompass.Text="DISTRITO • "..district
            end
        end
        local ko=ls and ls:FindFirstChild("KOs")
        scoreText.Text=string.format("KOs %d • Streak %d",ko and ko.Value or 0,player:GetAttribute("Killstreak") or 0)
        for s,sk in ipairs(kit.Skills) do
            local rem=math.max(0,(skillEnds[s] or 0)-os.clock())
            local f=math.clamp(rem/math.max(sk.Cooldown,.1),0,1)
            skillButtons[s].Text=rem>0 and string.format("%d  %s  %.0fs",s,sk.Name,rem) or string.format("%d  %s",s,sk.Name)
            skillButtons[s].TextColor3=rem>0 and Color3.fromRGB(125,130,138) or Color3.fromRGB(255,255,255)
            skillBars[s].AnchorPoint=Vector2.new(0,1)
            skillBars[s].Position=UDim2.new(0,0,1,0)
            -- Skills are text-only like the reference; cooldown is communicated by grey text and seconds.
            skillBars[s].Visible=false
        end
        for n,b in pairs(actionButtons) do
            local rem=math.max(0,(ends[n] or 0)-os.clock())
            if n~="Block" then b.Text=glyph[n] end
        end
        task.wait(.12)
    end
end
)

-- Render notifications sent by the authoritative server.
local conn=notify.Event:Connect(function(kind,a,b,c)
    if kind=="Combo" then
        comboToken+=1
        local token=comboToken
        comboLabel.Text="COMBO  "..tostring(a).." / 4"
        comboLabel.Visible=true
        task.delay(1.1,function() if comboToken==token then comboLabel.Visible=false end end)
    elseif kind=="Timer" then
        roundText.Text=(b=="KING" and "REI DO ECLIPSE" or "FFA").." • "..tostring(a).."s"
    elseif
    kind=="ModeScore" then
        pointsText.Text="SEUS PONTOS: "..tostring(a)
    elseif
    kind=="ModeLeader" then
        modeText.Text="LÍDER: "..tostring(a).." • "..tostring(b)
    elseif
    kind=="ModeWinner" then
        roundText.Text=string.format("%s: %s • %s",a=="KING" and "REI DO ECLIPSE" or "VENCEDOR FFA",tostring(b),tostring(c))
    elseif
    kind=="Round" or kind=="Winner" then
        roundText.Text=tostring(a)
    elseif
    kind=="SkillCooldown" then
        skillEnds[a]=os.clock()+b
    elseif
    kind=="DashCooldown" then
        ends.Dash=os.clock()+a
    elseif
    kind=="SpecialCooldown" then
        ends.Special=os.clock()+a
        ends.Dash=os.clock()+a
    elseif
    kind=="UltimateCooldown" then
        ends.Ultimate=os.clock()+a
    elseif
    kind=="MissionProgress" then
        missionText.Text=string.format("MISSÃO %d / %d KOs",a or 0,b or 10)
    elseif
    kind=="GlobalTop" then
        local rows={"TOP GLOBAL"}
        for i,r in ipairs(a or {}) do
            table.insert(rows,string.format("%d. %s %d",i,r.Name,r.KOs))
        end
        topText.Text=table.concat(rows," • ")
    elseif
    kind=="Evasion" then
        evasion.Text=string.format("EVASÃO %d%%",math.floor((a or 0)/math.max(b or 100,1)*100))
    elseif
    kind=="Selected" then
        characterId=a
        selected=true
        rebuild()
        if selectGui then
            selectGui.Enabled=false
        end
    elseif
    kind=="Killstreak" then
        fighterName.Text=string.format("%s • %d KOs",tostring(a),tonumber(b) or 0)
    elseif
    kind=="StreakEnded" then
        fighterName.Text=kit.DisplayName
    elseif
    kind=="Finisher" or kind=="Special" or kind=="Ultimate" then
        roundText.Text=kind=="Finisher" and string.format("%s: %s!",tostring(a),tostring(b)) or string.format("%s — %s",
        tostring(a),tostring(b))
    elseif
    kind=="Message" then
        roundText.Text=tostring(a)
    elseif
    kind=="Tutorial" then
        local o=panel(gui,"Tutorial",UDim2.fromOffset(330,190),UDim2.new(.5,-165,.5,-95),Color3.fromRGB(20,31,42))
        label(o,"Body",
        "BEM-VINDO À ECLIPSE ARENA\n\nM1 • Q Dash • F Bloqueio\n1–4 Skills • R Especial • G Eclipse\nUltimate durante o despertar.",
        UDim2.new(1,-20,1,-55),UDim2.fromOffset(10,8),15)
        button(o,"Close","ENTENDI",UDim2.fromOffset(120,32),UDim2.new(.5,-60,1,-40),Color3.fromRGB(42,115,150),
        function() o:Destroy()
        end
        )
    end
end
)
local function bindNotify(remote)
    if remote and remote:IsA("RemoteEvent") then
        remote.OnClientEvent:Connect(function(...) notify:Fire(...) end)
    end
end
bindNotify(notifyRemote)
local function watchRemotes(folder)
    if not folder then return end
    bindNotify(folder:FindFirstChild("Notify"))
    folder.ChildAdded:Connect(function(remote)
        if remote.Name=="Notify" then bindNotify(remote) end
    end)
end
watchRemotes(remotes)
pg.ChildAdded:Connect(function(child)
    if child.Name=="EclipseRemotes" then
        remotes=child
        watchRemotes(child)
    end
end)
-- The full HUD is now built; remove the emergency layer only after successful construction.
fallback:Destroy()
script.Destroying:Connect(function() if charAdded.Connected then
        charAdded:Disconnect()
    end
    if conn.Connected then
        conn:Disconnect()
    end
    for _,c in ipairs(characterConnections) do
        c:Disconnect()
    end
    if viewportConnection and viewportConnection.Connected then
        viewportConnection:Disconnect()
    end
    if coinsConnection and coinsConnection.Connected then
        coinsConnection:Disconnect()
    end
end
)
