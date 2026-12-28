-- HUD.client: responsive Eclipse Station interface.

-- The client handles presentation and input; the server owns gameplay decisions.

-- Navigation, status bars, touch layout, district compass, and server notifications.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local UserInputService=game:GetService("UserInputService")
local player=Players.LocalPlayer
local configOk, Config = pcall(require, ReplicatedStorage.Shared.GameConfig)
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
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes", 10)
local actionRemote = remotes and remotes:WaitForChild("Action", 5)
local notifyRemote = remotes and remotes:WaitForChild("Notify", 5)
local action = actionRemote or {FireServer = function() warn("[EclipseHUD] Remote Action indisponível.") end}
local notify = notifyRemote or Instance.new("BindableEvent")
local touch=UserInputService.TouchEnabled
local gui=Instance.new("ScreenGui")
gui.Name="EclipseHUD"
gui.ResetOnSpawn=false
gui.IgnoreGuiInset=false
gui.ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Parent=player:WaitForChild("PlayerGui")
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

-- Top navigation and page toggles.

-- Keep the five navigation controls inside the safe width on compact phones.
local compactTouch = touch and (
not workspace.CurrentCamera or workspace.CurrentCamera.ViewportSize.X < 380
)
local compactTopWidth = compactTouch and 286 or 306
local topWidth = touch and compactTopWidth or 480
local topOffset = topWidth / -2
local top=panel(gui,"TopPill",UDim2.new(0,topWidth,0,42),UDim2.new(.5,topOffset,0,6),
Color3.fromRGB(13,19,26))
local nav={}
local defs={{"Characters","LUTADORES"},{"Shop","LOJA"},{"Coins","MOEDAS 0"},{"Config","AJUSTES"},{"Ranking","RANK"}}
for i,item in ipairs(defs) do
    local w = i == 3 and (compactTouch and 58 or 62) or (touch and (compactTouch and 50 or 54) or 92)
    local x=5
    for j=1,i-1 do
        x+=nav[j].Size.X.Offset+3
    end
    nav[i]=button(top,item[1],item[2],UDim2.fromOffset(w,32),UDim2.fromOffset(x,5),Color3.fromRGB(36,49,60),function()
    end
    )
    nav[i].TextSize = compactTouch and 8 or (touch and 9 or 11)
end

local function updateNavigation(viewportWidth)
    local compact = touch and viewportWidth < 380
    local x = 5
    for index = 1, #nav do
        local width = index == 3 and (compact and 58 or 62)
        or (touch and (compact and 50 or 54) or 92)
        nav[index].Size = UDim2.fromOffset(width, 32)
        nav[index].Position = UDim2.fromOffset(x, 5)
        nav[index].TextSize = compact and 8 or (touch and 9 or 11)
        x += width + 3
    end
end
updateNavigation(topWidth)
local pg=player:WaitForChild("PlayerGui")
local selectGui=pg:WaitForChild("EclipseSelect",12)
local shopGui=pg:WaitForChild("EclipseShop",12)
nav[1].Activated:Connect(function() if selectGui then
        selectGui.Enabled=not selectGui.Enabled
    end
end
)
nav[2].Activated:Connect(function() if shopGui then
        shopGui.Enabled=not shopGui.Enabled
    end
end
)

-- Mission and round scoreboard.
local mission=panel(gui,"MissionPill",UDim2.fromOffset(190,30),UDim2.new(0,10,0,55),Color3.fromRGB(25,39,50))
local missionText=label(mission,"Mission","MISSÃO 0 / 10 KOs",UDim2.new(1,-10,1,0),UDim2.fromOffset(5,0),11,
Color3.fromRGB(255,220,150))
local scoreToggle=button(gui,"ScoreToggle","PLACAR ▾",UDim2.fromOffset(92,28),UDim2.new(1,-104,0,55),Color3.fromRGB(25,
39,50),function()
end
)
local score=panel(gui,"ScorePanel",UDim2.fromOffset(180,132),UDim2.new(1,-192,0,88),Color3.fromRGB(20,30,40))
score.Visible=false
local scoreText=label(score,"Score","KOs 0 • Streak 0",UDim2.new(1,-12,0,22),UDim2.fromOffset(6,4),11)
local roundText=label(score,"Round","AGUARDANDO",UDim2.new(1,-12,0,24),UDim2.fromOffset(6,28),11,Color3.fromRGB(255,220,
155))
local modeText=label(score,"Mode","LÍDER: —",UDim2.new(1,-12,0,20),UDim2.fromOffset(6,53),10,Color3.fromRGB(130,220,
210))
local pointsText=label(score,"Points","SEUS PONTOS: 0",UDim2.new(1,-12,0,18),UDim2.fromOffset(6,74),10,
Color3.fromRGB(200,190,255))
local topText=label(score,"GlobalTop","TOP GLOBAL • carregando",UDim2.new(1,-12,0,32),UDim2.fromOffset(6,95),9)
scoreToggle.Activated:Connect(function() score.Visible=not score.Visible
    scoreToggle.Text=score.Visible and "PLACAR ▴" or "PLACAR ▾"
end
)

-- Health, Eclipse meter, and skill dock.
local status=panel(gui,"CombatStatus",UDim2.new(0,touch and 310 or 390,0,72),UDim2.new(.5,touch and -155 or -195,1,
-142),Color3.fromRGB(15,24,34))
local fighterName=label(status,"FighterName","ECLIPSE ARENA",UDim2.new(1,-18,0,16),UDim2.fromOffset(9,1),11,
Color3.fromRGB(220,235,242))
local hpBack,hpFill=makeBar(status,"HP",UDim2.fromOffset(10,22),UDim2.new(1,-20,0,24),Color3.fromRGB(70,160,220))
local hpText=label(hpBack,"HPText","100% HP",UDim2.fromScale(1,1),UDim2.fromScale(0,0),12)
local eclipseBack,eclipseFill=makeBar(status,"Eclipse",UDim2.fromOffset(10,52),UDim2.new(1,-20,0,8),Color3.fromRGB(65,
190,195))
local dock=panel(gui,"SkillDock",UDim2.fromOffset(touch and 106 or 390,touch and 106 or 58),touch and UDim2.new(1,-114,1,-394) or UDim2.new(.5,-195,1,-64),
Color3.fromRGB(16,25,34))
local skillButtons,skillBars,skillEnds={},{},{}
local characterId=player:GetAttribute("SelectedCharacter") or "Kaito"
local kit=Config.Characters[characterId] or Config.Characters.Kaito
local selected=true
for slot=1,4 do
    local w=touch and 48 or 88
    local skillColumn=touch and ((slot-1)%2) or (slot-1)
    local skillRow=touch and math.floor((slot-1)/2) or 0
    local skillPosition=touch and UDim2.fromOffset(3+skillColumn*52,3+skillRow*52) or UDim2.fromOffset(4+(slot-1)*(w+4),5)
    local b=button(dock,"Skill"..slot,"",UDim2.fromOffset(w,48),skillPosition,Color3.fromRGB(37,57,
    72),function() action:FireServer("Skill",{slot=slot})
    end
    )
    b.Visible=false
    b.TextSize=touch and 8 or 11
    if touch then local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(1,0);corner.Parent=b end
    local fill=panel(b,"CooldownFill",UDim2.new(1,0,0,4),UDim2.new(0,0,1,-4),Color3.fromRGB(55,175,225))
    fill.Visible=false
    skillButtons[slot],skillBars[slot]=b,fill
end

-- Touch action buttons and draggable layout state.
local names={"M1","Dash","Block","Special","Awaken","Ultimate"}
local glyph={M1="M1",Dash="Q",Block="DEF",Special="R",Awaken="G",Ultimate="T"}
local colors={M1=Color3.fromRGB(42,92,132),Dash=Color3.fromRGB(42,115,126),Block=Color3.fromRGB(75,87,116),
Special=Color3.fromRGB(125,93,145),Awaken=Color3.fromRGB(155,125,62),Ultimate=Color3.fromRGB(100,75,145)}
local ends,actionButtons={},{}
local locked=false
local layout={}
local dragging,dragStart,startPos

local function resetLayout() for i,n in ipairs(names) do
        local col=(i-1)%2
        local row=math.floor((i-1)/2)
        layout[n]=UDim2.new(1,-(62+col*54),1,-(60+row*54))
        if actionButtons[n] then actionButtons[n].Position=layout[n] end
    end
end
local actions={
M1=function() action:FireServer("M1",{})
end
,Dash=function() action:FireServer("Dash",{})
end
,
Block=function() end
,
Special=function() action:FireServer("Special",{})
end
,Awaken=function() action:FireServer("Awaken",{})
end
,Ultimate=function() action:FireServer("Ultimate",{})
end
}
for _,n in ipairs(names) do
    local index=table.find(names,n)
    local col=(index-1)%2
    local row=math.floor((index-1)/2)
    local b=button(gui,"Touch"..n,glyph[n],UDim2.fromOffset(48,48),UDim2.new(1,-(62+col*54),1,-(60+row*54)),colors[n],actions[n],true)
    b.TextSize=n=="Block" and 9 or 13
    b.Visible=touch
    actionButtons[n]=b
    b.InputBegan:Connect(function(input)
        if not touch or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then
            return
        end
        if n=="Block" then action:FireServer("Block",{enabled=true}) end
        if locked then return end
        dragging=n
        dragStart=input.Position
        startPos=b.Position
    end)
    b.InputChanged:Connect(function(input) if dragging==n and (input.UserInputType==Enum.UserInputType.Touch or
        input.UserInputType==Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            local camera = workspace.CurrentCamera
            local viewportHeight = camera and camera.ViewportSize.Y or 720
            local safeX = math.clamp(startPos.X.Offset + delta.X, -180, -58)
            local currentY=(startPos.Y.Scale*viewportHeight+startPos.Y.Offset+delta.Y)/viewportHeight
            local safeY=math.clamp(currentY,.24,.92)
            b.Position = UDim2.new(1, safeX, safeY, -24)
            layout[n] = b.Position
        end
    end
    )
    b.InputEnded:Connect(function()
        if n=="Block" then action:FireServer("Block",{enabled=false}) end
        if dragging==n then dragging=nil end
    end)
end
resetLayout()

-- CONFIG opens a dedicated panel below the navigation pill.
local configPanel = panel(
gui,
"LayoutConfigPanel",
UDim2.fromOffset(222, 62),
UDim2.new(0, 10, 0, 55),
Color3.fromRGB(20, 31, 42)
)
configPanel.Visible = false
local lockButton
lockButton = button(
configPanel,
"LayoutLock",
"BLOQUEAR LAYOUT",
UDim2.fromOffset(132, 42),
UDim2.fromOffset(6, 10),
Color3.fromRGB(32, 48, 59),
function()
    locked = not locked
    lockButton.Text = locked and "DESBLOQUEAR LAYOUT" or "BLOQUEAR LAYOUT"
end
)
local resetButton = button(
configPanel,
"LayoutReset",
"REDEFINIR",
UDim2.fromOffset(76, 42),
UDim2.fromOffset(140, 10),
Color3.fromRGB(65, 83, 98),
resetLayout
)
nav[4].Activated:Connect(function()
    configPanel.Visible = not configPanel.Visible
    mission.Visible = not configPanel.Visible
    scoreToggle.Visible = not configPanel.Visible
    if configPanel.Visible then
        score.Visible = false
    end
end
)
nav[5].Activated:Connect(function()
    score.Visible = not score.Visible
end
)
local districtCompass=label(gui,"DistrictCompass","DISTRITO • ESTAÇÃO ECLIPSE",UDim2.fromOffset(220,20),UDim2.new(0,10,
1,-52),10,Color3.fromRGB(145,220,235))
local evasion=label(gui,"Evasion","EVASÃO 100%",UDim2.fromOffset(120,18),UDim2.new(0,10,1,-28),10,Color3.fromRGB(120,
210,200))
local guardStamina=label(gui,"GuardStamina","GUARDA 100%",UDim2.fromOffset(130,18),UDim2.new(0,138,1,-28),10,Color3.fromRGB(185,195,220))
local comboLabel=label(gui,"ComboCounter","",UDim2.fromOffset(190,34),UDim2.new(.5,-95,.43,0),22,Color3.fromRGB(255,225,145))
comboLabel.TextStrokeColor3=Color3.fromRGB(20,25,35)
comboLabel.TextStrokeTransparency=.15
comboLabel.Visible=false
local comboToken=0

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
        skillButtons[s].Text=s.."  "..sk.Name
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
    scale.Scale=math.clamp(math.min(v.X/900,v.Y/650),.68,1)
    local navigationWidth = touch and (v.X < 380 and 286 or 306) or 480
    top.Size = UDim2.new(0, navigationWidth, 0, 42)
    top.Position = UDim2.new(.5, -navigationWidth / 2, 0, 6)
    updateNavigation(v.X)
    status.Position=UDim2.new(.5,touch and -155 or -195,1,-142)
    dock.Position=touch and UDim2.new(1,-114,1,-394) or UDim2.new(.5,-195,1,-64)
end
local viewportConnection
if workspace.CurrentCamera then
    viewportConnection = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(viewport)
end
viewport()
local stats=player:WaitForChild("leaderstats",15)
local coins=stats and stats:WaitForChild("Coins",10)

local function updateCoins() nav[3].Text="M "..tostring(coins and coins.Value or 0)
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
            skillButtons[s].Text=rem>0 and string.format("%d\n%s\n%.0fs",s,sk.Name,rem) or string.format("%d\n%s",s,sk.Name)
            skillBars[s].AnchorPoint=Vector2.new(0,1)
            skillBars[s].Position=UDim2.new(0,0,1,0)
            skillBars[s].Visible=true
            skillBars[s].Size=UDim2.new(1,0,1-f,0)
            skillBars[s].BackgroundColor3=rem>0 and Color3.fromRGB(95,120,135) or Color3.fromRGB(55,175,225)
            skillBars[s].BackgroundTransparency=rem>0 and 0.82 or 0.62
        end
        for n,b in pairs(actionButtons) do
            local rem=math.max(0,(ends[n] or 0)-os.clock())
            b.Text=rem>0 and string.format("%s\n%.1fs",glyph[n],rem) or glyph[n]
        end
        task.wait(.12)
    end
end
)

-- Render notifications sent by the authoritative server.
local notifySignal = notifyRemote and notifyRemote.OnClientEvent or notify.Event
local conn=notifySignal:Connect(function(kind,a,b,c)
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
