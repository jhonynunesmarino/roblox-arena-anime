-- Original Eclipse Station: daylight urban plaza, all built from code.

-- Services and shared arena state.
local Lighting=game:GetService("Lighting")
local CollectionService=game:GetService("CollectionService")
local Debris=game:GetService("Debris")
local A={}
local C={floor=Color3.fromRGB(231,231,225),white=Color3.fromRGB(250,248,242),dark=Color3.fromRGB(22,24,29),
blue=Color3.fromRGB(150,190,235),cyan=Color3.fromRGB(143,218,207),yellow=Color3.fromRGB(250,220,139),
glass=Color3.fromRGB(190,225,235),green=Color3.fromRGB(166,213,164),pink=Color3.fromRGB(242,180,202),
purple=Color3.fromRGB(158,105,222),road=Color3.fromRGB(24,25,29)}
local arena
local windowStart,brokenCount=os.clock(),0

-- Reusable world geometry.

local function part(parent,n,s,p,c,m)
    local x=Instance.new("Part")
    x.Name=n
    x.Size=s
    x.Position=p
    x.Anchored=true
    x.Color=c
    x.Material=m or Enum.Material.SmoothPlastic
    x.TopSurface=Enum.SurfaceType.Smooth
    x.BottomSurface=Enum.SurfaceType.Smooth
    x.Parent=parent
    return x
end

-- Plaza-facing station signage.

local function sign(parent,n,txt,pos,size,color)
    local p=part(parent,n,size,pos,C.dark)
    local g=Instance.new("SurfaceGui")
    g.Face=pos.Z < 0 and Enum.NormalId.Back or Enum.NormalId.Front
    g.LightInfluence=0
    g.Parent=p
    local t=Instance.new("TextLabel")
    t.Size=UDim2.fromScale(1,1)
    t.BackgroundTransparency=1
    t.Text=txt
    t.TextColor3=color
    t.Font=Enum.Font.GothamBold
    t.TextScaled=true
    t.Parent=g
end

local function fragile(parent,n,s,p,c,m,hp)
    local x=part(parent,n,s,p,c,m)
    x:SetAttribute("BreakHP",hp or 30)
    x:SetAttribute("BreakMaxHP",hp or 30)
    CollectionService:AddTag(x,"EclipseBreakable")
    return x
end

-- Inward-facing original posters.

local function poster(pos,title,copy,accent)
    local p=part(arena,"OriginalPoster",Vector3.new(8,10,.3),pos,C.white)
    local g=Instance.new("SurfaceGui")
    g.Face=pos.X < 0 and Enum.NormalId.Right or Enum.NormalId.Left
    g.Parent=p
    local a=Instance.new("TextLabel")
    a.Size=UDim2.new(1,-8,.4,0)
    a.Position=UDim2.fromOffset(4,5)
    a.BackgroundTransparency=1
    a.Text=title
    a.TextColor3=accent
    a.TextScaled=true
    a.Font=Enum.Font.GothamBlack
    a.Parent=g
    local b=Instance.new("TextLabel")
    b.Size=UDim2.new(1,-12,.5,0)
    b.Position=UDim2.new(0,6,.45,0)
    b.BackgroundTransparency=1
    b.Text=copy
    b.TextColor3=C.dark
    b.TextWrapped=true
    b.TextScaled=true
    b.Parent=g
end

local function shop(x,name,accent)
    local c=Vector3.new(x,8,-112)
    part(arena,name.."Facade",Vector3.new(38,16,2),c,C.white,Enum.Material.Concrete)
    part(arena,name.."Header",Vector3.new(38,2,2.4),c+Vector3.new(0,7,-.3),accent)
    sign(arena,name.."Sign",name,c+Vector3.new(0,7,-1.5),Vector3.new(30,1.8,.3),C.white)
    for i=-1,1 do
        local w=fragile(arena,name.."Glass",Vector3.new(9,8,.35),c+Vector3.new(i*11,-2,-1.2),C.glass,
    Enum.Material.Glass,20)
        w.Transparency=.38
    end
    part(arena,name.."InteriorFloor",Vector3.new(34,.5,18),c+Vector3.new(0,-7,7),Color3.fromRGB(238,231,218),
    Enum.Material.SmoothPlastic)
    part(arena,name.."Counter",Vector3.new(22,2,3),c+Vector3.new(0,-5,2),accent)
    for i=-1,1 do
        local tableTop=fragile(arena,name.."CafeTable",Vector3.new(4,.35,4),c+Vector3.new(i*10,-4,10),
    Color3.fromRGB(177,139,
        110),Enum.Material.Wood,20)
        for side=-1,1,2 do
            fragile(arena,name.."CafeChair",Vector3.new(1.4,2,1.4),tableTop.Position+Vector3.new(side*3,-1,0),C.pink,
            Enum.Material.Wood,16)
        end
    end
end

-- Regenerative training targets.

local function dummy(pos,index)
    local model=Instance.new("Model")
    model.Name="TrainingDummy"..index
    model:SetAttribute("TrainingDummy",true)
    model.Parent=arena
    local root=part(model,"HumanoidRootPart",Vector3.new(2,2,1),pos+Vector3.new(0,3,0),C.dark)
    root.Transparency=1
    root.CanCollide=false
    local torso=part(model,"Torso",Vector3.new(2.5,3,1.3),pos+Vector3.new(0,3,0),C.blue,Enum.Material.Metal)
    local head=part(model,"Head",Vector3.new(1.5,1.5,1.5),pos+Vector3.new(0,5.3,0),C.white)
    head.Shape=Enum.PartType.Ball
    local h=Instance.new("Humanoid")
    h.MaxHealth=250
    h.Health=250
    h.DisplayName="Alvo de treino"
    h.Parent=model
    for _,pair in ipairs({{root,torso},{torso,head}}) do
        local w=Instance.new("WeldConstraint")
        w.Part0=pair[1]
        w.Part1=pair[2]
        w.Parent=pair[1]
    end
    model.PrimaryPart=root
    task.spawn(function() while model.Parent do
            task.wait(1)
            if h.Health<=0 then
                task.wait(2)
                if model.Parent then
                    h.Health=h.MaxHealth
                end
            elseif
            h.Health<h.MaxHealth then
                h.Health=math.min(h.MaxHealth,h.Health+12)
            end
        end
    end
    )
end

-- Station lighting and atmosphere.

local function setupLight()
    Lighting.ClockTime=14.2
    Lighting.Brightness=2.35
    Lighting.ExposureCompensation=-.18
    Lighting.Ambient=Color3.fromRGB(175,184,198)
    Lighting.OutdoorAmbient=Color3.fromRGB(205,215,226)
    Lighting.EnvironmentDiffuseScale=1
    Lighting.EnvironmentSpecularScale=.2
    local a=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    a.Density=0
    a.Offset=.18
    a.Color=Color3.fromRGB(205,225,245)
    a.Decay=Color3.fromRGB(235,225,220)
    a.Glare=.02
    a.Haze=0
    a.Parent=Lighting
    Lighting.FogStart=0
    Lighting.FogEnd=100000
    local b=Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    b.Intensity=.025
    b.Size=12
    b.Threshold=2
    b.Parent=Lighting
    local cc=Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    cc.Brightness=-.015
    cc.Contrast=.04
    cc.Saturation=-.02
    cc.TintColor=Color3.fromRGB(245,249,250)
    cc.Parent=Lighting
    local sky=Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.CelestialBodiesShown=true
    sky.StarCount=0
    sky.SunAngularSize=12
    sky.MoonAngularSize=0
    sky.Parent=Lighting
    local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
    clouds.Cover=0
    clouds.Density=0
    clouds.Color=Color3.fromRGB(245,249,250)
    clouds.Parent=workspace.Terrain
end

local function windowFacade(target,color,columns,rows,face)
    local gui=Instance.new("SurfaceGui")
    gui.Name="WindowGrid"
    gui.Face=face or Enum.NormalId.Front
    gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
    gui.PixelsPerStud=18
    gui.LightInfluence=0
    gui.Parent=target
    local holder=Instance.new("Frame")
    holder.Size=UDim2.fromScale(1,1)
    holder.BackgroundColor3=color
    holder.BorderSizePixel=0
    holder.Parent=gui
    local grid=Instance.new("UIGridLayout")
    grid.CellPadding=UDim2.fromScale(.035,.05)
    grid.CellSize=UDim2.new(1/columns,-4,1/rows,-4)
    grid.Parent=holder
    for i=1,columns*rows do
        local pane=Instance.new("Frame")
        pane.BackgroundColor3=Color3.fromRGB(105,157,177)
        pane.BackgroundTransparency=.12+(i%4)*.08
        pane.BorderSizePixel=0
        pane.Parent=holder
    end
end

local function cityBuilding(x,z,w,d,h,accent,far)
    local body=part(arena,far and "PastelSkyline" or "PastelCityBuilding",Vector3.new(w,h,d),Vector3.new(x,h/2,z),
    accent,
    Enum.Material.SmoothPlastic)
    body.CanCollide=true
    local roof=part(arena,"PastelRoofline",Vector3.new(w+1,1,d+1),Vector3.new(x,h+.5,z),accent,Enum.Material.SmoothPlastic)
    roof.CanCollide=true
    local facade=part(arena,"WindowFacade",Vector3.new(w*.88,h*.82,.18),Vector3.new(x,h*.52,z-d/2-.11),
    Color3.fromRGB(185,
    220,232),Enum.Material.Glass)
    facade.CanCollide=false
    windowFacade(facade,Color3.fromRGB(25,43,58),math.clamp(math.floor(w/5),3,8),math.clamp(math.floor(h/7),3,10))
    local rearFacade=part(arena,"WindowFacadeRear",Vector3.new(w*.88,h*.82,.18),
        Vector3.new(x,h*.52,z+d/2+.11),Color3.fromRGB(185,220,232),Enum.Material.Glass)
    rearFacade.CanCollide=false
    windowFacade(rearFacade,Color3.fromRGB(25,43,58),math.clamp(math.floor(w/5),3,8),
        math.clamp(math.floor(h/7),3,10),Enum.NormalId.Back)
    if not far then
        local signPanel=fragile(arena,"BreakableDistrictSign",Vector3.new(w*.72,2,.35),Vector3.new(x,h*.78,z-d/2-.22),
    accent,
        Enum.Material.SmoothPlastic,32)
        signPanel.CanCollide=false
    end
    return body
end

local function streetLamp(x,z)
    fragile(arena,"BreakableLampPole",Vector3.new(.55,9,.55),Vector3.new(x,4.5,z),C.dark,Enum.Material.Metal,38)
    local head=part(arena,"LampHead",Vector3.new(2,.35,.8),Vector3.new(x,9,z),Color3.fromRGB(255,245,210),
    Enum.Material.SmoothPlastic)
    head.CanCollide=false
    local glow=Instance.new("PointLight")
    glow.Name="StreetLampGlow"
    glow.Color=Color3.fromRGB(255,226,174)
    glow.Brightness=1.15
    glow.Range=24
    glow.Shadows=false
    glow.Parent=head
end

local function cityTree(x,z)
    part(arena,"ParkTreeTrunk",Vector3.new(1.3,7,1.3),Vector3.new(x,3.5,z),Color3.fromRGB(105,78,55),
    Enum.Material.Wood)
    local crown=part(arena,"ParkTreeCanopy",Vector3.new(7,7,7),Vector3.new(x,8,z),Color3.fromRGB(69,137,102),
    Enum.Material.Grass)
    crown.Shape=Enum.PartType.Ball
end

local function crack(pos,accent)
    local anchor=part(arena,"EclipseRiftAnchor",Vector3.new(.2,.2,.2),pos,accent,Enum.Material.Neon)
    anchor.Transparency=1
    anchor.CanCollide=false
    for i=1,3 do
        local beam=part(arena,"EclipseRift",Vector3.new(.22,5-i*.8,.22),pos+Vector3.new((i-2)*1.1,2,0),accent,
        Enum.Material.Neon)
        beam.CFrame=CFrame.new(beam.Position)*CFrame.Angles(0,0,math.rad((i-2)*24))
        beam.CanCollide=false
    end
    local emitter=Instance.new("ParticleEmitter")
    emitter.Name="EclipseDrift"
    emitter.Rate=2
    emitter.Lifetime=NumberRange.new(1.2,2.1)
    emitter.Speed=NumberRange.new(.15,.65)
    emitter.SpreadAngle=Vector2.new(180,180)
    emitter.LightEmission=.25
    emitter.Color=ColorSequence.new(accent)
    emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(1,0)})
    emitter.Parent=anchor
end

local function cityNpc(pos,accent,name)
    local model=Instance.new("Model")
    model.Name=name
    model.Parent=arena
    part(model,"Torso",Vector3.new(2,3,1),pos+Vector3.new(0,3,0),accent)
    local head=part(model,"Head",Vector3.new(1.4,1.4,1.4),pos+Vector3.new(0,5.2,0),C.white)
    head.Shape=Enum.PartType.Ball
    part(model,"LeftArm",Vector3.new(.65,2.5,.65),pos+Vector3.new(-1.3,3,0),accent)
    part(model,"RightArm",Vector3.new(.65,2.5,.65),pos+Vector3.new(1.3,3,0),accent)
    sign(model,"NPCLabel",name,pos+Vector3.new(0,6.2,-.2),Vector3.new(4,.5,.2),C.white)
end

-- Connected city districts and navigation landmarks.

local function buildCity()
    for x=130,370,40 do
        part(arena,"BoulevardSection",Vector3.new(40,2,34),Vector3.new(x,-1,0),C.road,
    Enum.Material.Asphalt,95)
    end
    for x=558.75,821.25,37.5 do
        part(arena,"BoulevardSection",Vector3.new(37.5,2,34),Vector3.new(x,-1,0),C.road,
    Enum.Material.Asphalt,95)
    end
    for z=135,405,38.6 do
        part(arena,"BoulevardSection",Vector3.new(34,2,38.6),Vector3.new(420,-1,z),C.road,
    Enum.Material.Asphalt,95)
    end
    for z=-412.5,-157.5,36.25 do
        part(arena,"BoulevardSection",Vector3.new(34,2,36.25),Vector3.new(420,-1,z),C.road,
    Enum.Material.Asphalt,95)
    end
    part(arena,"CentralCrossing",Vector3.new(230,3,230),Vector3.new(420,-2,0),Color3.fromRGB(229,222,211),
    Enum.Material.Concrete)
    for lane=-3,3 do
        for side=-1,1,2 do
            part(arena,"CrosswalkStripe",Vector3.new(4,.12,34),Vector3.new(420+lane*9,.05,side*79),C.white)
            part(arena,"CrosswalkStripe",Vector3.new(34,.12,4),Vector3.new(420+side*79,.05,lane*9),C.white)
        end
    end
    for x=165,820,28 do
        part(arena,"WhiteLaneDash",Vector3.new(12,.1,.55),Vector3.new(x,.08,0),C.white)
    end
    for z=-390,390,28 do
        part(arena,"WhiteLaneDash",Vector3.new(.55,.1,12),Vector3.new(420,.08,z),C.white)
    end
    for _,p in ipairs({Vector3.new(250,0,20),Vector3.new(250,0,-20),Vector3.new(690,0,20),Vector3.new(690,0,-20),
    Vector3.new(400,0,270),Vector3.new(440,0,270),Vector3.new(400,0,-285),Vector3.new(440,0,-285)}) do
        part(arena,"PaleSidewalk",Vector3.new(34,.5,5),p+Vector3.new(0,.5,0),Color3.fromRGB(224,222,216),
        Enum.Material.Concrete,72)
    end
    for _,p in ipairs({Vector3.new(420,18,-116),Vector3.new(420,18,116)}) do
        local screen=part(arena,"EclipseCityScreen",Vector3.new(38,22,2),p,C.dark,Enum.Material.Metal)
        local g=Instance.new("SurfaceGui")
        g.Face=Enum.NormalId.Front
        g.LightInfluence=0
        g.Parent=screen
        local t=Instance.new("TextLabel")
        t.Size=UDim2.fromScale(1,1)
        t.BackgroundColor3=Color3.fromRGB(24,45,65)
        t.BackgroundTransparency=.1
        t.Text="ECLIPSE CITY\nENERGIA • CORAGEM • EQUILÍBRIO"
        t.TextColor3=Color3.fromRGB(115,220,235)
        t.TextScaled=true
        t.Font=Enum.Font.GothamBlack
        t.Parent=g
    end
    for i=0,5 do
        local x=610+(i%3)*82
        local z=(i<3 and -115 or 115)
        cityBuilding(x,z,54,42,34+(i%3)*8,({C.yellow,C.green,C.pink,C.blue,C.purple,C.white})[i+1],false)
    end
    for i=0,7 do
        local x=570+(i%4)*85
        local z=(i<4 and -205 or 205)
        cityBuilding(x,z,50,38,24+(i%3)*5,({C.pink,C.yellow,C.purple,C.green,C.blue,C.cyan,C.yellow,C.pink})[i+1],
    true)
    end
    for i=0,5 do
        local x=315+(i%3)*72
        local z=210+math.floor(i/3)*78
        cityBuilding(x,z,42,38,22+(i%3)*5,({C.green,C.pink,C.yellow,C.purple,C.blue,C.white})[(i%6)+1],false)
        for step=1,5 do
            part(arena,"FireEscapeStep",Vector3.new(7,.45,2),Vector3.new(x+25,step*2.3,z-17),C.dark,
    Enum.Material.Metal)
        end
        fragile(arena,"AlleyCrate",Vector3.new(3,3,3),Vector3.new(x-25,1.5,z+15),Color3.fromRGB(153,119,82),
        Enum.Material.WoodPlanks,25)
    end
    for i=0,5 do
        local x=620+i*42
        local z=300+(i%2)*38
        local height=18+(i%3)*5
        cityBuilding(x,z,34,32,height,({C.yellow,C.green,C.pink,C.purple,C.blue,C.cyan})[(i%6)+1],true)
        local roof=part(arena,"ParkourRoof",Vector3.new(30,1,28),Vector3.new(x,height+1,z),Color3.fromRGB(72,91,112),
        Enum.Material.Metal)
        roof:SetAttribute("ParkourRoof",true)
        if i>0 then
            part(arena,"ParkourBridge",Vector3.new(16,1,5),Vector3.new(x-21,height-2,z),C.white,Enum.Material.Metal)
        end
    end
    part(arena,"EclipseParkGround",Vector3.new(220,3,190),Vector3.new(420,-2,-355),Color3.fromRGB(147,178,145),
    Enum.Material.Grass)
    for i=0,17 do
        local x=330+(i%6)*34
        local z=-420+math.floor(i/6)*55
        cityTree(x,z)
    end
    part(arena,"CentralTreePlanter",Vector3.new(34,1.2,34),Vector3.new(420,.6,0),Color3.fromRGB(220,208,185),
    Enum.Material.SmoothPlastic)
    part(arena,"CentralFestivalTreeTrunk",Vector3.new(5,18,5),Vector3.new(420,10,0),Color3.fromRGB(126,91,66),
    Enum.Material.Wood)
    local crown=part(arena,"CentralFestivalTreeCrown",Vector3.new(24,24,24),Vector3.new(420,23,0),Color3.fromRGB(118,
    184,
    126),Enum.Material.Grass)
    crown.Shape=Enum.PartType.Ball
    for i=1,18 do
        local angle=i*math.pi*2/18
        local ornament=part(arena,"FestivalTreeOrnament",Vector3.new(1.4,1.4,1.4),Vector3.new(420+math.cos(angle)*10,
    20+(i%4)*2,
        math.sin(angle)*10),({C.yellow,C.pink,C.blue,C.purple})[(i%4)+1],Enum.Material.SmoothPlastic)
        ornament.Shape=Enum.PartType.Ball
    end
    for i=1,8 do
        local angle=i*math.pi/4
        local x=420+math.cos(angle)*19
        local z=math.sin(angle)*19
        local gift=fragile(arena,"DestructibleFestivalGift",Vector3.new(3.5,3.5,3.5),Vector3.new(x,1.75,z),({C.pink,
    C.yellow,
        C.blue,C.purple,C.green})[(i%5)+1],Enum.Material.SmoothPlastic,22)
        local ribbon=part(arena,"GiftRibbon",Vector3.new(3.6,.28,.35),gift.Position,C.white)
        ribbon.CanCollide=false
    end
    for i=0,5 do
        fragile(arena,"ParkBench",Vector3.new(10,.7,2),Vector3.new(350+i*28,1,-330),C.blue,Enum.Material.WoodPlanks,
    28)
        fragile(arena,"ParkPost",Vector3.new(.6,6,.6),Vector3.new(325+i*38,3,-470),C.dark,Enum.Material.Metal,25)
    end
    for i=1,4 do
        dummy(Vector3.new(365+(i-1)*25,0,-350),i+10)
    end
    for x=150,820,70 do
        streetLamp(x,-23)
        streetLamp(x,23)
    end

    -- Continuous boulevard sidewalks, raised curbs and white road-edge markings.
    for _,side in ipairs({-1,1}) do
        local z=side*24
        for x=130,850,36 do
            fragile(arena,"LongPaleSidewalk",Vector3.new(36,.65,10),Vector3.new(x,.325,z),Color3.fromRGB(190,194,197),
    Enum.Material.Concrete,65)
        end
        part(arena,"RaisedCurb",Vector3.new(730,.8,.8),Vector3.new(475,.4,side*17.5),Color3.fromRGB(218,220,218),
    Enum.Material.Concrete)
        part(arena,"RoadEdgeLine",Vector3.new(730,.12,.28),Vector3.new(475,.08,side*15.5),C.white)
    end
    for _,side in ipairs({-1,1}) do
        for z=-390,390,36 do
            fragile(arena,"CrossStreetSidewalk",Vector3.new(10,.65,36),Vector3.new(420+side*24,.325,z),
    Color3.fromRGB(205,207,207),Enum.Material.Concrete,65)
        end
        part(arena,"CrossStreetCurb",Vector3.new(.8,.8,690),Vector3.new(420+side*17.5,.4,0),Color3.fromRGB(238,237,
    231),Enum.Material.Concrete)
        part(arena,"CrossStreetEdgeLine",Vector3.new(.28,.12,690),Vector3.new(420+side*15.5,.08,0),C.white)
    end
    for _,cx in ipairs({300,540}) do
        for stripe=-4,4 do
            part(arena,"JunctionCrosswalk",Vector3.new(2.6,.14,28),Vector3.new(cx+stripe*4,.12,0),C.white)
        end
    end

    -- Colorful street-level shopfronts and original rooftop billboards.
    for i=0,5 do
        local x=610+(i%3)*82
        local z=i<3 and -115 or 115
        local tint=({C.yellow,Color3.fromRGB(151,95,218),C.green,C.blue,C.white,C.pink})[i+1]
        sign(arena,"DistrictBillboard",({"LUA MARKET","CAFÉ DAS ESTRELAS","JARDIM MENTA","OFICINA AZUL",
    "CASA DO ECLIPSE","PRAÇA DO SOL"})[i+1],
            Vector3.new(x,27,z-21),Vector3.new(24,4,.6),tint)
        for bay=1,3 do
            local frontZ=z-21.3
            local frame=part(arena,"RecessedShopFrame",Vector3.new(11,7,.6),Vector3.new(x+(bay-2)*13,4,frontZ),C.dark,
    Enum.Material.Metal)
            frame.CanCollide=false
            local glass=fragile(arena,"PastelShopWindow",Vector3.new(9.4,5.5,.22),frame.Position+Vector3.new(0,0,
    -.38),tint,Enum.Material.Glass,18)
            glass.Transparency=.28
            local display=part(arena,"VisibleShopInterior",Vector3.new(8.8,1,.55),Vector3.new(frame.Position.X,1.4,
    frontZ+.42),tint,
                Enum.Material.SmoothPlastic)
            display.CanCollide=false
            for product=1,3 do
                local stock=part(arena,"ColorfulWindowStock",Vector3.new(1.1,1.4,.7),
    Vector3.new(frame.Position.X-3.2+(product-1)*3.2,2.65,frontZ+.4),({C.yellow,
                    C.pink,C.cyan})[product],Enum.Material.SmoothPlastic)
                stock.CanCollide=false
            end
        end
    end

    -- Red vending machine; its ProximityPrompt is wired to a server-side paid heal.
    local soda=part(arena,"EclipseSodaMachine",Vector3.new(3.2,5.5,2.2),Vector3.new(575,2.75,-25),Color3.fromRGB(194,
    45,52),Enum.Material.Metal)
    local sodaFace=part(arena,"SodaMachineDisplay",Vector3.new(2.2,2.8,.12),soda.Position+Vector3.new(0,.55,-1.17),
    Color3.fromRGB(80,185,205),
        Enum.Material.Glass)
    sodaFace.CanCollide=false
    local sodaGui=Instance.new("SurfaceGui")
    sodaGui.Face=Enum.NormalId.Front
    sodaGui.Parent=sodaFace
    local sodaText=Instance.new("TextLabel")
    sodaText.Size=UDim2.fromScale(1,1)
    sodaText.BackgroundTransparency=1
    sodaText.Text="SODA • 35 ◈"
    sodaText.TextColor3=Color3.fromRGB(255,255,255)
    sodaText.Font=Enum.Font.GothamBlack
    sodaText.TextScaled=true
    sodaText.Parent=sodaGui
    local prompt=Instance.new("ProximityPrompt")
    prompt.Name="EclipseVendingPrompt"
    prompt.ActionText="Comprar refrigerante • 35 moedas"
    prompt.ObjectText="Máquina Eclipse"
    prompt.HoldDuration=.35
    prompt.MaxActivationDistance=10
    prompt.RequiresLineOfSight=false
    prompt.Parent=soda

    -- Central clock, pale snow patches, sturdy bins and breakable benches.
    local clock=part(arena,"CentralBuildingClock",Vector3.new(13,13,1),Vector3.new(420,31,-118),C.white,
    Enum.Material.SmoothPlastic)
    clock.Shape=Enum.PartType.Cylinder
    clock.CFrame=CFrame.new(clock.Position)*CFrame.Angles(0,0,math.rad(90))
    local clockGui=Instance.new("SurfaceGui")
    clockGui.Face=Enum.NormalId.Front
    clockGui.Parent=clock
    local clockText=Instance.new("TextLabel")
    clockText.Size=UDim2.fromScale(1,1)
    clockText.BackgroundTransparency=1
    clockText.Text="ECLIPSE\n12:00"
    clockText.TextColor3=C.dark
    clockText.Font=Enum.Font.GothamBlack
    clockText.TextScaled=true
    clockText.Parent=clockGui
    for i=1,9 do
        local x=355+(i%3)*64
        local z=-55+math.floor(i/3)*55
        local patch=part(arena,"SoftSnowPatch",Vector3.new(12,.08,8),Vector3.new(x,.08,z),Color3.fromRGB(244,247,249),
    Enum.Material.Snow)
        patch.CanCollide=false
    end
    for i=1,5 do
        local x=345+i*38
        local bin=fragile(arena,"BreakablePlazaBin",Vector3.new(2,2.8,2),Vector3.new(x,1.4,52),Color3.fromRGB(72,91,
    100),Enum.Material.Metal,22)
        local lid=part(arena,"BinLid",Vector3.new(2.2,.2,2.2),bin.Position+Vector3.new(0,1.5,0),C.dark,
    Enum.Material.Metal)
        lid.CanCollide=false
        fragile(arena,"BreakablePlazaBench",Vector3.new(9,.65,2),Vector3.new(x,1.2,-65),Color3.fromRGB(130,95,74),
    Enum.Material.WoodPlanks,28)
    end

    -- Striped black posts and short strings of colorful plaza lights.
    local points={}
    for i=0,5 do
        local x=320+i*40
        local pole=fragile(arena,"StripedFestivalPost",Vector3.new(.7,10,.7),Vector3.new(x,5,-72),C.dark,
    Enum.Material.Metal,32)
        for band=1,4 do
            local stripe=part(arena,"PostStripe",Vector3.new(.76,.55,.76),pole.Position+Vector3.new(0,-3.8+band*1.8,
    0),C.white)
            stripe.CanCollide=false
        end
        points[#points+1]=pole.Position+Vector3.new(0,9.5,0)
    end
    for i=1,#points-1 do
        local a=points[i]
        local b=points[i+1]
        local mid=(a+b)/2
        local cable=part(arena,"FestivalLightCable",Vector3.new(.12,.12,(b-a).Magnitude),mid,C.dark,
    Enum.Material.Metal)
        cable.CFrame=CFrame.lookAt(mid,b)
        cable.CanCollide=false
        for bulb=1,4 do
            local t=bulb/5
            local pos=a:Lerp(b,t)+Vector3.new(0,-1.3*math.sin(t*math.pi),0)
            local light=part(arena,"FestivalBulb",Vector3.new(.65,.65,.65),pos,({C.pink,C.yellow,C.cyan,
    C.blue})[((i+bulb-2)%4)+1],Enum.Material.Neon)
            light.Shape=Enum.PartType.Ball
            light.CanCollide=false
        end
    end

    -- White slat fence, brick piers, dry trees and an accessible short checker-plate underpass.

    local function fenceRun(x,z,count,step,alongX)
        for n=0,count-1 do
            local px=x+(alongX and n*step or 0)
            local pz=z+(alongX and 0 or n*step)
            if n%4==0 then
                fragile(arena,"BrickFencePier",Vector3.new(2.2,5,2.2),Vector3.new(px,2.5,pz),Color3.fromRGB(150,91,
    75),Enum.Material.Brick,36)
            end
            fragile(arena,"BreakableWhiteFenceSlat",Vector3.new(.55,3.8,.55),Vector3.new(px,2,pz),C.white,
    Enum.Material.Wood,16)
            if n<count-1 then
                fragile(arena,"BreakableFenceRail",Vector3.new(alongX and step or .35,.45,alongX and .35 or step),
    Vector3.new(px+(alongX and step/2 or
                    0),2.5,pz+(alongX and 0 or step/2)),C.white,Enum.Material.Wood,20)
            end
        end
    end
    fenceRun(300,-465,56,2,true)
    fenceRun(300,-465,56,2,false)
    for i=0,5 do
        local x=560+i*42
        local z=255+(i%2)*45
        local trunk=part(arena,"DryTreeTrunk",Vector3.new(1.2,9,1.2),Vector3.new(x,4.5,z),Color3.fromRGB(104,72,48),
    Enum.Material.Wood)
        for branch=1,4 do
            local limb=part(arena,"DryTreeBranch",Vector3.new(.55,5,.55),trunk.Position+Vector3.new((branch-2.5)*1.2,
    2.5,(branch%2==0 and 1 or
                -1)*.7),Color3.fromRGB(112,79,52),Enum.Material.Wood)
            limb.CFrame=CFrame.new(limb.Position)*CFrame.Angles(0,0,math.rad((branch-2.5)*22))
        end
    end
    local tc=Vector3.new(555,-8,0)
    part(arena,"UnderpassFloor",Vector3.new(18,1,66),tc,Color3.fromRGB(85,91,98),Enum.Material.Metal)
    part(arena,"UnderpassCeiling",Vector3.new(18,1,66),tc+Vector3.new(0,6.5,0),C.dark,Enum.Material.Metal)
    for side=-1,1,2 do
        local wall=part(arena,"CheckerMetalTunnelWall",Vector3.new(1,7.5,66),tc+Vector3.new(side*8.5,3.75,0),
    Color3.fromRGB(118,128,137),
            Enum.Material.DiamondPlate)
        wall.Reflectance=.08
        local ramp=part(arena,"UnderpassAccessRamp",Vector3.new(18,1,18),Vector3.new(555,-3.5,side*41),
    Color3.fromRGB(155,160,165),
            Enum.Material.Concrete)
        ramp.CFrame=CFrame.new(ramp.Position)*CFrame.Angles(math.rad(side*18),0,0)
        for step=1,5 do
            part(arena,"UnderpassStair",Vector3.new(18,.7,2.4),Vector3.new(555,-step*1.2,side*(28+step*2)),C.white,
    Enum.Material.Concrete)
        end
    end

    -- Low-rise storefront glazing and signal posts add destructible street-level detail.
    for _,x in ipairs({585,670,755,840}) do
        for _,z in ipairs({-42,42}) do
            local pane=fragile(arena,"CityStoreGlass",Vector3.new(12,7,.3),Vector3.new(x,3.5,z),C.glass,
    Enum.Material.Glass,20)
            pane.Transparency=.38
        end
    end
    for _,p in ipairs({Vector3.new(300,0,-90),Vector3.new(540,0,-90),Vector3.new(300,0,90),Vector3.new(540,0,90)}) do
        fragile(arena,"TrafficSignalPole",Vector3.new(.65,8,.65),p+Vector3.new(0,4,0),C.dark,Enum.Material.Metal,35)
        local lamp=fragile(arena,"TrafficSignalHead",Vector3.new(1.6,3,.8),p+Vector3.new(0,8,0),Color3.fromRGB(70,85,
    95),
        Enum.Material.Metal,24)
        local red=part(arena,"SignalRed",Vector3.new(.55,.55,.2),lamp.Position+Vector3.new(0,.75,-.5),
    Color3.fromRGB(225,70,75),
        Enum.Material.Neon)
        red.CanCollide=false
        local green=part(arena,"SignalGreen",Vector3.new(.55,.55,.2),lamp.Position+Vector3.new(0,-.75,-.5),
    Color3.fromRGB(75,
        205,135),Enum.Material.Neon)
        green.CanCollide=false
    end
    for _,p in ipairs({Vector3.new(420,1,0),Vector3.new(700,1,0),Vector3.new(420,1,280),Vector3.new(420,1,-355),
    Vector3.new(0,1,0)}) do
        crack(p,Color3.fromRGB(93,125,232))
    end
    sign(arena,"SpawnWelcome","PRAÇA SEGURA • BEM-VINDO À ECLIPSE CITY",Vector3.new(0,14,-28),Vector3.new(48,6,1),
    C.white)
    sign(arena,"TutorialBoard","TUTORIAL • M1 / DASH / BLOCK / SKILLS",Vector3.new(-34,8,-24),Vector3.new(14,8,1),
    C.cyan)
    sign(arena,"MissionBoard","MISSÕES • 10 KOs • RECOMPENSAS",Vector3.new(34,8,-24),Vector3.new(14,8,1),C.yellow)
    sign(arena,"RankingBoard","RANKING GLOBAL • TOP 10",Vector3.new(0,8,32),Vector3.new(18,8,1),C.blue)
    cityNpc(Vector3.new(-24,0,18),C.cyan,"Guia Eclipse")
    cityNpc(Vector3.new(24,0,18),C.yellow,"Treinador")
    cityNpc(Vector3.new(0,0,40),C.blue,"Mensageiro")

    -- Denser pastel blocks close to the main avenues, with windows on both sides.
    local streetPalette={C.yellow,C.green,C.pink,C.blue,C.purple,C.cyan}
    for index,x in ipairs({170,260,350,440,530,620,710,800}) do
        for _,side in ipairs({-1,1}) do
            local z=side*62
            local height=38+(index%4)*8
            local tint=streetPalette[((index+side+7)%#streetPalette)+1]
            cityBuilding(x,z,34,26,height,tint,false)
            local roadSide=z>0 and -1 or 1
            local faceZ=z+roadSide*13.15
            local frame=part(arena,"StreetShopFrame",Vector3.new(13,7,.55),
                Vector3.new(x,3.8,faceZ),C.dark,Enum.Material.Metal)
            frame.CanCollide=false
            local pane=fragile(arena,"StreetShopGlass",Vector3.new(11.8,5.8,.22),
                Vector3.new(x,3.8,faceZ+roadSide*.38),C.glass,Enum.Material.Glass,20)
            pane.Transparency=.3
            pane.CanCollide=false
            local counter=part(arena,"StreetShopDisplay",Vector3.new(10,.8,1.1),
                Vector3.new(x,1.1,faceZ-roadSide*.35),tint,Enum.Material.SmoothPlastic)
            counter.CanCollide=false
            for stock=1,4 do
                local item=part(arena,"StreetShopStock",Vector3.new(1.1,1.4,.8),
                    Vector3.new(x-4.2+(stock-1)*2.8,2.1,faceZ-roadSide*.45),
                    streetPalette[((stock+index)%#streetPalette)+1],Enum.Material.SmoothPlastic)
                item.CanCollide=false
            end
            sign(arena,"StreetShopSign",({"MERCADO","CAFÉ","ATELIÊ","LIVRARIA"})[((index+side+8)%4)+1],
                Vector3.new(x,8,faceZ),Vector3.new(15,1.7,.45),C.white)
        end
    end

    -- Trees alternate with buildings along the sidewalks; cross streets get matching greenery.
    for x=210,780,95 do
        cityTree(x,-31)
        cityTree(x,31)
    end
    for z=-330,330,110 do
        cityTree(389,z)
        cityTree(451,z)
    end

    -- A compact gift cluster makes the central festival tree read as one plaza feature.
    for index=1,12 do
        local angle=index*math.pi/6
        local radius=11+(index%2)*2
        local gift=fragile(arena,"SmallFestivalGift",Vector3.new(2.2,2.2,2.2),
            Vector3.new(420+math.cos(angle)*radius,1.1,math.sin(angle)*radius),
            streetPalette[(index%#streetPalette)+1],Enum.Material.SmoothPlastic,18)
        local ribbon=part(arena,"SmallGiftRibbon",Vector3.new(2.3,.2,.28),gift.Position,C.white)
        ribbon.CanCollide=false
    end
    -- Candidate markers are spread through the connected districts; Main.server
    -- raycasts the actual floor and selects a clear point for each character.
    local spawnFolder=Instance.new("Folder")
    spawnFolder.Name="CitySpawnPoints"
    spawnFolder.Parent=arena
    local spawnPoints={
        Vector3.new(155,2,0),Vector3.new(225,2,0),Vector3.new(305,2,0),Vector3.new(355,2,0),
        Vector3.new(590,2,0),Vector3.new(675,2,0),Vector3.new(760,2,0),Vector3.new(815,2,0),
        Vector3.new(420,2,165),Vector3.new(420,2,235),Vector3.new(420,2,315),Vector3.new(420,2,385),
        Vector3.new(420,2,-185),Vector3.new(420,2,-255),Vector3.new(420,2,-335),Vector3.new(420,2,-405),
        Vector3.new(420,2,72),Vector3.new(420,2,-72),Vector3.new(0,2,-42),Vector3.new(0,2,80),
        Vector3.new(0,2,150),Vector3.new(350,2,255),Vector3.new(420,2,-355),Vector3.new(490,2,255),
    }
    for index,position in ipairs(spawnPoints) do
        local marker=Instance.new("Part")
        marker.Name="StreetSpawn"..index
        marker.Size=Vector3.new(2,.2,2)
        marker.Position=position
        marker.Anchored=true
        marker.Transparency=1
        marker.CanCollide=false
        marker.CanTouch=false
        marker.CanQuery=false
        marker:SetAttribute("SpawnDistrict",index<=8 and "Avenidas" or (index<=16 and "Ruas" or "Becos e Praça"))
        marker.Parent=spawnFolder
    end
end

-- Full station and city assembly.

-- Construct the station plaza and connected city districts.

function A.Build()
    local old=workspace:FindFirstChild("EclipseArena")
    if old then
        old:Destroy()
    end
    setupLight()
    arena=Instance.new("Model")
    arena.Name="EclipseArena"
    pcall(function() arena.ModelStreamingMode=Enum.ModelStreamingMode.Persistent end)
    arena.Parent=workspace
    -- A single permanent collision floor covers the station, plaza and every city district.
    -- It is created before decorative geometry or spawn locations.
    local worldBase=part(arena,"EclipseWorldBaseplate",Vector3.new(1500,4,1300),Vector3.new(420,-6,0),
        Color3.fromRGB(104,111,119),Enum.Material.Concrete)
    worldBase.TopSurface=Enum.SurfaceType.Smooth
    worldBase.BottomSurface=Enum.SurfaceType.Smooth
    worldBase:SetAttribute("WorldSafetyFloor",true)
    arena:SetAttribute("WorldBaseplateReady",true)
    part(arena,"StationPlazaFloor",Vector3.new(260,6,260),Vector3.new(0,-3,0),C.floor,Enum.Material.Concrete)
    for x=-120,120,20 do
        part(arena,"PavingJoint",Vector3.new(.12,.03,250),Vector3.new(x,.04,0),Color3.fromRGB(185,194,198))
    end
    for z=-120,120,20 do
        part(arena,"PavingJoint",Vector3.new(250,.03,.12),Vector3.new(0,.04,z),Color3.fromRGB(185,194,198))
    end
    for _,z in ipairs({-54,54}) do
        part(arena,"TactileStrip",Vector3.new(210,.08,2.2),Vector3.new(0,.12,z),C.yellow)
        for x=-100,100,4 do
            part(arena,"TactileRidge",Vector3.new(.12,.04,1.8),Vector3.new(x,.19,z),Color3.fromRGB(255,220,120))
        end
    end
    for _,x in ipairs({-9,9}) do
        part(arena,"Rail",Vector3.new(1.4,.18,210),Vector3.new(x,.05,-5),C.dark,Enum.Material.Metal)
    end
    for z=-108,92,5 do
        part(arena,"Sleeper",Vector3.new(22,.22,1.2),Vector3.new(0,.02,z),Color3.fromRGB(110,119,122),
    Enum.Material.WoodPlanks)
    end
    part(arena,"PlatformEdge",Vector3.new(230,.22,1.4),Vector3.new(0,.18,-103),C.yellow)
    part(arena,"MetroTrainBody",Vector3.new(68,12,18),Vector3.new(0,7,-82),C.white,Enum.Material.Metal)
    part(arena,"TrainBlueBand",Vector3.new(68.2,2,18.2),Vector3.new(0,3,-82),C.blue)
    for x=-27,27,9 do
        local w=part(arena,"TrainWindow",Vector3.new(7,4,.3),Vector3.new(x,8,-72.7),C.glass,Enum.Material.Glass)
        w.Transparency=.35
    end

    -- Breakable pillars are single pieces.
    -- Intact pillars alone keep decorative stripes and bases.
    for x = -96, -48, 24 do
        for z = -36, 84, 40 do
            if x == -72 and z == 44 then
                fragile(arena, "LightStationPillar", Vector3.new(3, 15, 3), Vector3.new(x, 7.5, z), C.white,
    Enum.Material.Concrete, 55)
            else
                part(arena, "StationPillar", Vector3.new(5, 23, 5), Vector3.new(x, 11.5, z), C.white,
    Enum.Material.Concrete)
                part(arena, "PillarStripe", Vector3.new(5.1, 1.1, 5.1), Vector3.new(x, 18, z),
    (x + z) % 3 == 0 and C.cyan or C.blue)
                part(arena, "PillarBase", Vector3.new(6, 0.8, 6), Vector3.new(x, 0.4, z), Color3.fromRGB(185, 194,
    198),
                Enum.Material.Concrete)
            end
        end
    end
    for x = 48, 96, 24 do
        for z = -36, 84, 40 do
            if x == 72 and z == 44 then
                fragile(arena, "LightStationPillar", Vector3.new(3, 15, 3), Vector3.new(x, 7.5, z), C.white,
    Enum.Material.Concrete, 55)
            else
                part(arena, "StationPillar", Vector3.new(5, 23, 5), Vector3.new(x, 11.5, z), C.white,
    Enum.Material.Concrete)
                part(arena, "PillarStripe", Vector3.new(5.1, 1.1, 5.1), Vector3.new(x, 18, z), C.blue)
                part(arena, "PillarBase", Vector3.new(6, 0.8, 6), Vector3.new(x, 0.4, z), Color3.fromRGB(185, 194,
    198),
                Enum.Material.Concrete)
            end
        end
    end
    shop(-72,"ECLIPSE STORE",C.blue)
    shop(0,"CAFÉ LUNAR",C.cyan)
    shop(72,"ARENA SHOP",C.green)
    poster(Vector3.new(-119,8,-30),"ESTAÇÃO ECLIPSE","Conecte-se. Treine. Supere seus limites.",C.blue)
    poster(Vector3.new(119,8,-30),"DESAFIO DIÁRIO","Entre na arena e conquiste seu lugar.",C.cyan)
    for _,z in ipairs({-28,30,90}) do
        for _,x in ipairs({-96,96}) do
            fragile(arena,"BenchSeat",Vector3.new(12,.7,2.2),Vector3.new(x,2.2,z),C.blue,Enum.Material.WoodPlanks,28)
            fragile(arena,"BenchBack",Vector3.new(12,2.4,.6),Vector3.new(x,3.6,z+.8),C.blue,Enum.Material.Metal,28)
            for side=-1,1,2 do
                fragile(arena,"BenchLeg",Vector3.new(.65,2,1.5),Vector3.new(x+side*4.5,1.1,z),C.dark,
    Enum.Material.Metal,22)
            end
        end
    end
    for i=1,8 do
        local x=(i%2==0 and 1 or -1)*(42+(i%3)*8)
        local z=-12+math.floor(i/2)*22
        fragile(arena,"SupplyCrate",Vector3.new(4,4,4),Vector3.new(x,2,z),Color3.fromRGB(177,145,105),
    Enum.Material.WoodPlanks,
        30)
    end
    for _,x in ipairs({-112,112}) do
        local w=fragile(arena,"GlassPartition",Vector3.new(.4,10,26),Vector3.new(x,5,40),C.glass,Enum.Material.Glass,
    22)
        w.Transparency=.42
    end
    local zone=part(arena,"KingZoneOutline",Vector3.new(.18,48,48),Vector3.new(420,.11,0),C.blue)
    zone.Shape=Enum.PartType.Cylinder
    zone.CFrame*=CFrame.Angles(0,0,math.pi/2)
    zone.Transparency=.62
    zone.CanCollide=false
    zone.CanQuery=false
    for _,ang in ipairs({0,90,180,270}) do
        local r=math.rad(ang)
        local m=part(arena,"ZoneMarker",Vector3.new(1.5,.08,7),Vector3.new(420+math.cos(r)*25,.17,math.sin(r)*25),
    C.blue)
        m.CFrame=CFrame.new(m.Position)*CFrame.Angles(0,r,0)
    end
    sign(arena,"Wayfinding","ECLIPSE ARENA  •  PLATAFORMA CENTRAL",Vector3.new(0,19,-122),Vector3.new(46,5,1),C.white)
    part(arena,"TrainingWalkway",Vector3.new(24,3,34),Vector3.new(0,-1.5,143),C.white,Enum.Material.Concrete)
    part(arena,"TrainingFloor",Vector3.new(90,4,72),Vector3.new(0,-2,188),C.floor,Enum.Material.Concrete)
    sign(arena,"TrainingSign","ÁREA DE TREINO  •  ALVOS REGENERATIVOS",Vector3.new(0,13,151),Vector3.new(44,7,1),
    C.white)
    for i=1,4 do
        dummy(Vector3.new(-27+(i-1)*18,0,188),i)
    end
    for side=-1,1,2 do
        for step=1,7 do
            part(arena,"StationStair",Vector3.new(18,1,3),Vector3.new(side*105,step*.65,70+step*2.5),C.white,
    Enum.Material.Concrete)
        end
    end
    buildCity()
    local parts=0
    local permanentRoads=0
    local buildingCount=0
    for _,item in ipairs(arena:GetDescendants()) do
        if item:IsA("BasePart") then
            parts+=1
            if item.Name=="BoulevardSection" then
                permanentRoads+=1
                if not item.Anchored or not item.CanCollide then
                    warn("[EclipseArenaAudit] Boulevard collision invalid: "..item:GetFullName())
                end
            elseif item.Name=="PastelCityBuilding" or item.Name=="PastelSkyline" then
                buildingCount+=1
                if not item.Anchored or not item.CanCollide then
                    warn("[EclipseArenaAudit] Building collision invalid: "..item:GetFullName())
                end
            end
        end
    end
    local spawnFolder=arena:FindFirstChild("CitySpawnPoints")
    local spawnCount=spawnFolder and #spawnFolder:GetChildren() or 0
    arena:SetAttribute("GeneratedPartCount",parts)
    arena:SetAttribute("PermanentRoadCount",permanentRoads)
    arena:SetAttribute("CityBuildingCount",buildingCount)
    arena:SetAttribute("StreetSpawnCount",spawnCount)
    arena:SetAttribute("CollisionAuditPassed",permanentRoads>0 and buildingCount>0 and spawnCount>0)
    arena:SetAttribute("WorldReady",true)
    print(string.format("[EclipseArena] City generated: %d BaseParts, %d permanent roads, %d buildings, %d spawn points",
        parts,permanentRoads,buildingCount,spawnCount))
end

-- Builds an isolated, original Eclipse Total arena away from the city.

function A.CreateDomain(domainName,accent,sequence)
    local index=sequence or 1
    local center=Vector3.new(2600+(index%8)*190,0,2200+math.floor(index/8)*190)
    local model=Instance.new("Model")
    model.Name="EclipseTotalArena_"..tostring(index)
    model.Parent=workspace
    local lower=string.lower(domainName or "")
    local theme="Eclipse"
    if string.find(lower,"jardim das sombras") then
        theme="Invocação"
    elseif
    string.find(lower,"mil sombras") then
        theme="Sombras"
    elseif
    string.find(lower,"aurora") or string.find(lower,"solar") then
        theme="Solar"
    elseif
    string.find(lower,"núcleo") or string.find(lower,"colapsado") or string.find(lower,"gravidade") then
        theme="Gravidade"
    elseif
    string.find(lower,"glaciar") or string.find(lower,"gelo") then
        theme="Gelo"
    elseif
    string.find(lower,"ígne") or string.find(lower,"meteoro") or string.find(lower,"vulc") then
        theme="Vulcão"
    elseif
    string.find(lower,"oceano") or string.find(lower,"maré") then
        theme="Maré"
    elseif
    string.find(lower,"jardim verde") or string.find(lower,"verde") then
        theme="Flora"
    elseif
    string.find(lower,"furacão") or string.find(lower,"vórtice") then
        theme="Vórtice"
    elseif
    string.find(lower,"forja") or string.find(lower,"martelo") then
        theme="Forja"
    elseif
    string.find(lower,"cântico") or string.find(lower,"voz") then
        theme="Voz"
    elseif
    string.find(lower,"pedra estelar") or string.find(lower,"golem") then
        theme="Pedra"
    elseif
    string.find(lower,"arsenal") or string.find(lower,"carmesim") then
        theme="Arsenal"
    elseif
    string.find(lower,"mar vermelho") then
        theme="Sangue"
    elseif
    string.find(lower,"festival") then
        theme="Festival"
    elseif
    string.find(lower,"jackpot") then
        theme="Jackpot"
    elseif
    string.find(lower,"tribunal") then
        theme="Tribunal"
    elseif
    string.find(lower,"quadros") or string.find(lower,"animação") then
        theme="Quadros"
    elseif
    string.find(lower,"anatomia") then
        theme="Precisão"
    elseif
    string.find(lower,"mecânica") or string.find(lower,"parada mecânica") then
        theme="Máquina"
    elseif
    string.find(lower,"horizonte") or string.find(lower,"linha longa") then
        theme="Águia"
    elseif
    string.find(lower,"ringue") then
        theme="Ringue"
    elseif
    string.find(lower,"olho do         eclipse") then
            theme="Vazio"
        elseif
        string.find(lower,"sombras") then
            theme="Sombras"
        elseif
        string.find(lower,"relâmpago") or string.find(lower,"céu partido") then
            theme="Tempestade"
        end
        local floorColor=({Sombras=Color3.fromRGB(91,91,101),['Invocação']=Color3.fromRGB(68,83,75),
    Solar=Color3.fromRGB(214,177,
        94),Gravidade=Color3.fromRGB(57,53,78),Gelo=Color3.fromRGB(178,220,235),['Vulcão']=Color3.fromRGB(64,48,45),
        ['Maré']=Color3.fromRGB(54,112,139),Flora=Color3.fromRGB(77,112,80),['Vórtice']=Color3.fromRGB(94,119,157),
        Forja=Color3.fromRGB(126,83,68),Voz=Color3.fromRGB(91,76,122),Pedra=Color3.fromRGB(103,102,99),
        Arsenal=Color3.fromRGB(91,55,74),Sangue=Color3.fromRGB(107,45,57),Festival=Color3.fromRGB(113,84,131),
        Jackpot=Color3.fromRGB(130,102,48),Tribunal=Color3.fromRGB(78,83,98),Quadros=Color3.fromRGB(87,79,124),
        ['Precisão']=Color3.fromRGB(103,69,69),['Máquina']=Color3.fromRGB(82,89,99),['Águia']=Color3.fromRGB(75,101,126),
        Ringue=Color3.fromRGB(80,78,74),Vazio=Color3.fromRGB(35,38,57),Tempestade=Color3.fromRGB(66,78,102),
        Eclipse=Color3.fromRGB(68,73,91)})[theme]
        part(model,"DomainFloor",Vector3.new(150,5,150),center+Vector3.new(0,-3,0),floorColor,Enum.Material.Slate)
        part(model,"DomainInnerFloor",Vector3.new(112,.3,112),center+Vector3.new(0,-.3,0),accent,
    Enum.Material.SmoothPlastic)
        for _,edge in ipairs({Vector3.new(0,10,-76),Vector3.new(0,10,76),Vector3.new(-76,10,0),Vector3.new(76,10,
    0)}) do
            local wall=part(model,"DomainBoundary",Vector3.new(edge.X==0 and 152 or 2,20,edge.Z==0 and 152 or 2),
    center+edge,
            Color3.fromRGB(42,43,55),Enum.Material.Slate)
            wall.Transparency=.22
            wall.CanCollide=true
        end
        for i=1,8 do
            local angle=(i-1)*math.pi/4
            local x=math.cos(angle)*62
            local z=math.sin(angle)*62
            local pillar=part(model,"DomainPillar",Vector3.new(4,math.random(12,19),4),center+Vector3.new(x,7,z),
    accent,
            Enum.Material.Slate)
            pillar.CFrame*=CFrame.Angles(0,angle,math.rad((i%2==0 and 1 or -1)*5))
        end
        if theme=="Sombras" then
            for i=1,5 do
                local x=center.X-40+i*16
                local cross=part(model,"BrokenShadowCross",Vector3.new(2,18,2),Vector3.new(x,9,center.Z-42),
    Color3.fromRGB(174,174,188),
                Enum.Material.Slate)
                cross.CFrame*=CFrame.Angles(0,0,math.rad(12*(i%2==0 and 1 or -1)))
            end
            for i=1,12 do
                local angle=i*math.pi/6
                local sword=part(model,"EclipseBuriedBlade",Vector3.new(.65,9,.9),
    center+Vector3.new(math.cos(angle)*32,3,
                math.sin(angle)*32),Color3.fromRGB(176,183,196),Enum.Material.Metal)
                sword.CFrame*=CFrame.Angles(0,angle,math.rad(22))
            end
            local shade=part(model,"GiantShadowInvocation",Vector3.new(25,32,20),center+Vector3.new(0,17,-32),
    Color3.fromRGB(28,29,
            40),Enum.Material.Slate)
            shade.Shape=Enum.PartType.Ball
            shade.Transparency=.12
            for _,x in ipairs({-6,6}) do
                local eye=part(model,"ShadowEye",Vector3.new(2,2,.5),shade.Position+Vector3.new(x,5,-9),accent,
    Enum.Material.Neon)
                eye.CanCollide=false
            end
        elseif
        theme=="Solar" then
            for i=1,5 do
                local band=part(model,"SolarAuroraRibbon",Vector3.new(120,.45,3),center+Vector3.new(0,20+i*3,
    -28+i*14),
                Color3.fromRGB(255,221,139),Enum.Material.Glass)
                band.Transparency=.28
                band.CFrame*=CFrame.Angles(0,0,math.rad((i-3)*7))
            end
            local sun=part(model,"EclipseSun",Vector3.new(24,24,24),center+Vector3.new(0,24,-52),Color3.fromRGB(255,
    211,116),
            Enum.Material.Glass)
            sun.Shape=Enum.PartType.Ball
            sun.CanCollide=false
        elseif
        theme=="Gravidade" then
            local core=part(model,"CollapsedEclipseCore",Vector3.new(18,18,18),center+Vector3.new(0,13,0),
    Color3.fromRGB(25,20,42),
            Enum.Material.Slate)
            core.Shape=Enum.PartType.Ball
            for i=1,3 do
                local ring=part(model,"GravityOrbit",Vector3.new(.7,34+i*8,34+i*8),core.Position,accent,
    Enum.Material.Glass)
                ring.Shape=Enum.PartType.Cylinder
                ring.CFrame*=CFrame.Angles(math.rad(90+i*22),0,math.rad(i*28))
                ring.Transparency=.28
                ring.CanCollide=false
            end
        elseif
        theme=="Gelo" then
            for i=1,18 do
                local angle=i*math.pi*2/18
                local spike=part(model,"GlacierSpire",Vector3.new(3,math.random(10,22),3),
    center+Vector3.new(math.cos(angle)*48,7,
                math.sin(angle)*48),Color3.fromRGB(189,232,246),Enum.Material.Ice)
                spike.Shape=Enum.PartType.Wedge
                spike.CFrame*=CFrame.Angles(0,angle,0)
            end
            local crystal=part(model,"GlacierHeart",Vector3.new(13,22,13),center+Vector3.new(0,10,0),accent,
    Enum.Material.Ice)
            crystal.Shape=Enum.PartType.Ball
            crystal.Transparency=.22
        elseif
        theme=="Vulcão" then
            for i=1,9 do
                local angle=i*math.pi*2/9
                local pool=part(model,"LavaRiver",Vector3.new(2,.28,24),center+Vector3.new(math.cos(angle)*20,-.2,
    math.sin(angle)*20),
                Color3.fromRGB(235,106,55),Enum.Material.Slate)
                pool.CFrame*=CFrame.Angles(0,angle,0)
                pool.CanCollide=false
            end
            local vent=part(model,"VolcanicVent",Vector3.new(20,12,20),center+Vector3.new(0,4,0),Color3.fromRGB(107,
    54,44),
            Enum.Material.Slate)
            vent.Shape=Enum.PartType.Ball
        elseif
        theme=="Maré" then
            for i=1,4 do
                local ring=part(model,"TidalRing",Vector3.new(.5,42+i*10,42+i*10),center+Vector3.new(0,2+i*2,0),
    Color3.fromRGB(111,204,
                225),Enum.Material.Glass)
                ring.Shape=Enum.PartType.Cylinder
                ring.CFrame*=CFrame.Angles(math.rad(90),0,math.rad(i*18))
                ring.Transparency=.35
                ring.CanCollide=false
            end
        elseif
        theme=="Invocação" then
            for i=1,9 do
                local angle=i*math.pi*2/9
                local beast=part(model,"ShadowSummonMonolith",Vector3.new(5,13,5),
    center+Vector3.new(math.cos(angle)*35,6,
                math.sin(angle)*35),Color3.fromRGB(38,40,49),Enum.Material.Slate)
                beast.CFrame*=CFrame.Angles(0,angle,math.rad(8))
            end
            local summon=part(model,"GiantEclipseSummon",Vector3.new(23,28,18),center+Vector3.new(0,15,-30),
    Color3.fromRGB(25,28,
            38),Enum.Material.Slate)
            summon.Shape=Enum.PartType.Ball
        elseif
        theme=="Vórtice" or theme=="Tempestade" then
            for i=1,5 do
                local ring=part(model,"CycloneOrbit",Vector3.new(.7,22+i*7,22+i*7),center+Vector3.new(0,4+i*3,0),
    accent,
                Enum.Material.Glass)
                ring.Shape=Enum.PartType.Cylinder
                ring.CFrame*=CFrame.Angles(math.rad(90),0,math.rad(i*32))
                ring.Transparency=.32
                ring.CanCollide=false
            end
        elseif
        theme=="Forja" or theme=="Ringue" then
            for i=1,4 do
                local post=part(model,"EclipseForgePillar",Vector3.new(5,18,5),
    center+Vector3.new((i%2==0 and 1 or -1)*43,8,
                (i<=2 and -1 or 1)*43),Color3.fromRGB(130,83,66),Enum.Material.Slate)
            end
            for i=1,6 do
                local an=i*math.pi/3
                local anvil=part(model,"ArenaForgeAnvil",Vector3.new(7,3,5),center+Vector3.new(math.cos(an)*25,1.5,
    math.sin(an)*25),
                accent,Enum.Material.Metal)
            end
        elseif
        theme=="Voz" then
            for i=1,6 do
                local ring=part(model,"ResonanceRing",Vector3.new(.4,28+i*8,28+i*8),center+Vector3.new(0,2+i*2,0),
    accent,
                Enum.Material.Glass)
                ring.Shape=Enum.PartType.Cylinder
                ring.CFrame*=CFrame.Angles(math.rad(90),0,math.rad(i*12))
                ring.Transparency=.35
                ring.CanCollide=false
            end
        elseif
        theme=="Pedra" then
            for i=1,12 do
                local angle=i*math.pi*2/12
                local boulder=part(model,"StoneColossusFragment",Vector3.new(6,math.random(6,12),6),
                center+Vector3.new(math.cos(angle)*43,4,math.sin(angle)*43),Color3.fromRGB(129,126,117),
    Enum.Material.Slate)
                boulder.Shape=Enum.PartType.Ball
            end
        elseif
        theme=="Arsenal" then
            for i=1,16 do
                local angle=i*math.pi/8
                local blade=part(model,"EclipseWeaponPillar",Vector3.new(.8,13,1.4),
    center+Vector3.new(math.cos(angle)*43,7,
                math.sin(angle)*43),accent,Enum.Material.Metal)
                blade.CFrame*=CFrame.Angles(0,angle,math.rad(18))
            end
        elseif
        theme=="Sangue" then
            for i=1,5 do
                local pool=part(model,"CrimsonTidePool",Vector3.new(.3,24+i*12,24+i*12),center+Vector3.new(0,.2+i,0),
    Color3.fromRGB(151,
                58,75),Enum.Material.Glass)
                pool.Shape=Enum.PartType.Cylinder
                pool.CFrame*=CFrame.Angles(math.rad(90),0,math.rad(i*19))
                pool.Transparency=.42
                pool.CanCollide=false
            end
        elseif
        theme=="Festival" or theme=="Jackpot" then
            for i=1,12 do
                local angle=i*math.pi/6
                local orb=part(model,"EclipseFortuneLantern",Vector3.new(4,4,4),center+Vector3.new(math.cos(angle)*39,
    7+(i%3)*4,
                math.sin(angle)*39),i%2==0 and Color3.fromRGB(255,215,116) or accent,Enum.Material.Glass)
                orb.Shape=Enum.PartType.Ball
            end
        elseif
        theme=="Tribunal" then
            for i=1,5 do
                local column=part(model,"EclipseJudgementColumn",Vector3.new(5,20,5),center+Vector3.new(-40+i*20,9,
    -36),
                Color3.fromRGB(146,151,166),Enum.Material.Slate)
            end
            local dais=part(model,"EclipseJudgementDais",Vector3.new(28,3,14),center+Vector3.new(0,1.5,-42),accent,
            Enum.Material.Slate)
        elseif
        theme=="Quadros" then
            for i=1,7 do
                local frame=part(model,"FrozenFramePanel",Vector3.new(18,.5,13),center+Vector3.new(0,5+i*2,-48+i*13),
    accent,
                Enum.Material.Glass)
                frame.Transparency=.28
                frame.CFrame*=CFrame.Angles(0,math.rad((i%2==0 and 1 or -1)*8),0)
            end
        elseif
        theme=="Precisão" or theme=="Águia" then
            for i=1,5 do
                local target=part(model,"EclipseAimTarget",Vector3.new(5,5,1),center+Vector3.new(-42+i*21,7,-48),
    accent,
                Enum.Material.SmoothPlastic)
                target.Shape=Enum.PartType.Cylinder
                target.CFrame*=CFrame.Angles(0,math.rad(90),0)
            end
        elseif
        theme=="Máquina" then
            for i=1,5 do
                local gear=part(model,"MarionetteGear",Vector3.new(7,7,1),center+Vector3.new(-42+i*21,8,-35),accent,
    Enum.Material.Metal)
                gear.Shape=Enum.PartType.Cylinder
                gear.CFrame*=CFrame.Angles(math.rad(90),0,0)
            end
        elseif
        theme=="Vazio" then
            local void=part(model,"EclipseVoidCore",Vector3.new(32,32,32),center+Vector3.new(0,20,-38),
    Color3.fromRGB(25,27,43),
            Enum.Material.Slate)
            void.Shape=Enum.PartType.Ball
        elseif
        theme=="Flora" then
            for i=1,14 do
                local angle=i*math.pi*2/14
                local vine=part(model,"EclipseRootVine",Vector3.new(1.5,14,1.5),center+Vector3.new(math.cos(angle)*38,
    6,
                math.sin(angle)*38),Color3.fromRGB(91,158,99),Enum.Material.Wood)
                vine.CFrame*=CFrame.Angles(0,angle,math.rad(18))
            end
            for i=1,7 do
                local flower=part(model,"EclipseBloom",Vector3.new(5,5,5),center+Vector3.new(math.cos(i)*22,2,
    math.sin(i)*22),accent,
                Enum.Material.SmoothPlastic)
                flower.Shape=Enum.PartType.Ball
            end
        end
        local spawn=center+Vector3.new(0,3.5,0)
        model:SetAttribute("Theme",theme)
        model:SetAttribute("DomainName",domainName or "Eclipse Total")
        return model,spawn
    end

    -- Server-authoritative break damage and regeneration.

    -- Server-owned destructible damage, cleanup, and timed regeneration.

    function A.DamageAt(pos,power)
        if not arena or typeof(pos)~="Vector3" or typeof(power)~="number" then
            return 0
        end
        local now=os.clock()
        if now-windowStart>=1 then
            windowStart,brokenCount=now,0
        end
        local total=0
        for _,p in ipairs(CollectionService:GetTagged("EclipseBreakable")) do
            if brokenCount>=6 then
                break
            end
            if p:IsA("BasePart") and p:IsDescendantOf(arena) and not p:GetAttribute("Broken") and
    (p.Position-pos).Magnitude<=10 and
            power>=15 then
                local hp=(p:GetAttribute("BreakHP") or 30)-math.clamp(power,15,60)
                p:SetAttribute("BreakHP",hp)
                if hp<=0 then
                    p:SetAttribute("Broken",true)
                    brokenCount+=1
                    total+=1
                    local parent=p.Parent
                    local template=p:Clone()
                    if string.find(p.Name,"BoulevardSection") then
                        p.Color=Color3.fromRGB(118,123,130)
                        p.Material=Enum.Material.Concrete
                    end
                    template.Anchored=true
                    template:SetAttribute("Broken",false)
                    template:SetAttribute("BreakHP",template:GetAttribute("BreakMaxHP") or 30)
                    CollectionService:RemoveTag(p,"EclipseBreakable")
                    p.Anchored=false
                    p.CanCollide=true
                    p.AssemblyLinearVelocity=Vector3.new(math.random(-24,24),math.random(12,28),math.random(-24,24))
                    p.AssemblyAngularVelocity=Vector3.new(math.random(-8,8),math.random(-8,8),math.random(-8,8))
                    local smokeAttachment=Instance.new("Attachment")
                    smokeAttachment.Name="EclipseDestructionSmokeAttachment"
                    smokeAttachment.Parent=p
                    local smoke=Instance.new("ParticleEmitter")
                    smoke.Name="EclipseDestructionSmoke"
                    smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
                    smoke.Rate=22
                    smoke.Lifetime=NumberRange.new(.35,.75)
                    smoke.Speed=NumberRange.new(1,3)
                    smoke.SpreadAngle=Vector2.new(180,180)
                    smoke.Color=ColorSequence.new(Color3.fromRGB(115,120,128))
                    smoke.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.55),NumberSequenceKeypoint.new(1,0)})
                    smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),
    NumberSequenceKeypoint.new(1,1)})
                    smoke.Parent=smokeAttachment
                    Debris:AddItem(smoke,1.4)
                    local sound=Instance.new("Sound")
                    sound.SoundId="rbxasset://sounds/switch.wav"
                    sound.Volume=.35
                    sound.Parent=p
                    sound:Play()
                    Debris:AddItem(p,7)
                    task.delay(30,function() if parent and parent.Parent and arena and arena.Parent then
                            local replacement=template:Clone()
                            replacement.CFrame=template.CFrame
                            replacement.Parent=parent
                            CollectionService:AddTag(replacement,"EclipseBreakable")
                        end
                        template:Destroy()
                    end
                    )
                end
            end
        end
        return total
    end
    return A
