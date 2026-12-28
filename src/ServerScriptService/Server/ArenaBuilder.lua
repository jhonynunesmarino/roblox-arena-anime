-- Original Eclipse Station: daylight urban plaza, all built from code.
local Lighting=game:GetService("Lighting")
local CollectionService=game:GetService("CollectionService")
local Debris=game:GetService("Debris")
local A={}
local C={floor=Color3.fromRGB(211,218,222),white=Color3.fromRGB(247,249,248),dark=Color3.fromRGB(30,43,55),blue=Color3.fromRGB(38,105,158),cyan=Color3.fromRGB(70,177,190),yellow=Color3.fromRGB(246,190,55),glass=Color3.fromRGB(157,207,218),green=Color3.fromRGB(83,150,126)}
local arena
local windowStart,brokenCount=os.clock(),0
local function part(parent,n,s,p,c,m)
 local x=Instance.new("Part");x.Name=n;x.Size=s;x.Position=p;x.Anchored=true;x.Color=c;x.Material=m or Enum.Material.SmoothPlastic;x.TopSurface=Enum.SurfaceType.Smooth;x.BottomSurface=Enum.SurfaceType.Smooth;x.Parent=parent;return x
end
local function sign(parent,n,txt,pos,size,color)
 local p=part(parent,n,size,pos,C.dark);local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Front;g.LightInfluence=0;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=txt;t.TextColor3=color;t.Font=Enum.Font.GothamBold;t.TextScaled=true;t.Parent=g
end
local function fragile(parent,n,s,p,c,m,hp)
 local x=part(parent,n,s,p,c,m);x:SetAttribute("BreakHP",hp or 30);x:SetAttribute("BreakMaxHP",hp or 30);CollectionService:AddTag(x,"EclipseBreakable");return x
end
local function poster(pos,title,copy,accent)
 local p=part(arena,"OriginalPoster",Vector3.new(8,10,.3),pos,C.white);local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Front;g.Parent=p
 local a=Instance.new("TextLabel");a.Size=UDim2.new(1,-8,.4,0);a.Position=UDim2.fromOffset(4,5);a.BackgroundTransparency=1;a.Text=title;a.TextColor3=accent;a.TextScaled=true;a.Font=Enum.Font.GothamBlack;a.Parent=g
 local b=Instance.new("TextLabel");b.Size=UDim2.new(1,-12,.5,0);b.Position=UDim2.new(0,6,.45,0);b.BackgroundTransparency=1;b.Text=copy;b.TextColor3=C.dark;b.TextWrapped=true;b.TextScaled=true;b.Parent=g
end
local function shop(x,name,accent)
 local c=Vector3.new(x,8,-112);part(arena,name.."Facade",Vector3.new(38,16,2),c,C.white,Enum.Material.Concrete);part(arena,name.."Header",Vector3.new(38,2,2.4),c+Vector3.new(0,7,-.3),accent)
 sign(arena,name.."Sign",name,c+Vector3.new(0,7,-1.5),Vector3.new(30,1.8,.3),C.white)
 for i=-1,1 do local w=fragile(arena,name.."Glass",Vector3.new(9,8,.35),c+Vector3.new(i*11,-2,-1.2),C.glass,Enum.Material.Glass,20);w.Transparency=.38 end
 part(arena,name.."Counter",Vector3.new(28,2,4),c+Vector3.new(0,-5,-4),C.blue)
end
local function dummy(pos,index)
 local model=Instance.new("Model");model.Name="TrainingDummy"..index;model:SetAttribute("TrainingDummy",true);model.Parent=arena
 local root=part(model,"HumanoidRootPart",Vector3.new(2,2,1),pos+Vector3.new(0,3,0),C.dark);root.Transparency=1;root.CanCollide=false
 local torso=part(model,"Torso",Vector3.new(2.5,3,1.3),pos+Vector3.new(0,3,0),C.blue,Enum.Material.Metal)
 local head=part(model,"Head",Vector3.new(1.5,1.5,1.5),pos+Vector3.new(0,5.3,0),C.white);head.Shape=Enum.PartType.Ball
 local h=Instance.new("Humanoid");h.MaxHealth=250;h.Health=250;h.DisplayName="Alvo de treino";h.Parent=model
 for _,pair in ipairs({{root,torso},{torso,head}}) do local w=Instance.new("WeldConstraint");w.Part0=pair[1];w.Part1=pair[2];w.Parent=pair[1] end
 model.PrimaryPart=root
 task.spawn(function() while model.Parent do task.wait(1);if h.Health<=0 then task.wait(2);if model.Parent then h.Health=h.MaxHealth end elseif h.Health<h.MaxHealth then h.Health=math.min(h.MaxHealth,h.Health+12) end end end)
end
local function setupLight()
 Lighting.ClockTime=17.35;Lighting.Brightness=2.6;Lighting.ExposureCompensation=.05;Lighting.Ambient=Color3.fromRGB(102,112,145);Lighting.OutdoorAmbient=Color3.fromRGB(132,145,170);Lighting.EnvironmentDiffuseScale=.8;Lighting.EnvironmentSpecularScale=.35
 local a=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere");a.Density=.16;a.Offset=.12;a.Color=Color3.fromRGB(174,190,225);a.Decay=Color3.fromRGB(112,125,168);a.Glare=.08;a.Haze=.38;a.Parent=Lighting
 local b=Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect");b.Intensity=.12;b.Size=18;b.Threshold=1.6;b.Parent=Lighting
 local cc=Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect");cc.Brightness=.02;cc.Contrast=.04;cc.Saturation=-.02;cc.TintColor=Color3.fromRGB(245,249,250);cc.Parent=Lighting
 local sky=Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky");sky.CelestialBodiesShown=true;sky.StarCount=0;sky.SunAngularSize=12;sky.MoonAngularSize=0;sky.Parent=Lighting
 local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds");clouds.Cover=.28;clouds.Density=.32;clouds.Color=Color3.fromRGB(245,249,250);clouds.Parent=workspace.Terrain
end

local function windowFacade(target,color,columns,rows)
 local gui=Instance.new("SurfaceGui");gui.Name="WindowGrid";gui.Face=Enum.NormalId.Front;gui.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud;gui.PixelsPerStud=18;gui.LightInfluence=0;gui.Parent=target
 local holder=Instance.new("Frame");holder.Size=UDim2.fromScale(1,1);holder.BackgroundColor3=color;holder.BorderSizePixel=0;holder.Parent=gui
 local grid=Instance.new("UIGridLayout");grid.CellPadding=UDim2.fromScale(.035,.05);grid.CellSize=UDim2.new(1/columns,-4,1/rows,-4);grid.Parent=holder
 for i=1,columns*rows do local pane=Instance.new("Frame");pane.BackgroundColor3=Color3.fromRGB(105,157,177);pane.BackgroundTransparency=.12+(i%4)*.08;pane.BorderSizePixel=0;pane.Parent=holder end
end
local function cityBuilding(x,z,w,d,h,accent,far)
 local body=part(arena,far and "SkylineLOD" or "CityBuilding",Vector3.new(w,h,d),Vector3.new(x,h/2,z),far and Color3.fromRGB(104,119,132) or Color3.fromRGB(75,91,107),Enum.Material.Concrete)
 part(arena,"Roofline",Vector3.new(w+1,1,d+1),Vector3.new(x,h+.5,z),accent,Enum.Material.Metal)
 local facade=part(arena,"WindowFacade",Vector3.new(w*.88,h*.82,.18),Vector3.new(x,h*.52,z-d/2-.11),Color3.fromRGB(25,43,58),Enum.Material.Glass);facade.CanCollide=false
 windowFacade(facade,Color3.fromRGB(25,43,58),math.clamp(math.floor(w/5),3,8),math.clamp(math.floor(h/7),3,10))
 if not far then local neon=fragile(arena,"BreakableDistrictSign",Vector3.new(w*.72,2,.35),Vector3.new(x,h*.78,z-d/2-.22),accent,Enum.Material.Neon,32);neon.CanCollide=false end
 return body
end
local function streetLamp(x,z)
 fragile(arena,"BreakableLampPole",Vector3.new(.55,9,.55),Vector3.new(x,4.5,z),C.dark,Enum.Material.Metal,38)
 local head=part(arena,"LampHead",Vector3.new(2,.35,.8),Vector3.new(x,9,z),Color3.fromRGB(255,235,190),Enum.Material.Neon);head.CanCollide=false
end
local function cityTree(x,z)
 part(arena,"ParkTreeTrunk",Vector3.new(1.3,7,1.3),Vector3.new(x,3.5,z),Color3.fromRGB(105,78,55),Enum.Material.Wood)
 local crown=part(arena,"ParkTreeCanopy",Vector3.new(7,7,7),Vector3.new(x,8,z),Color3.fromRGB(69,137,102),Enum.Material.Grass);crown.Shape=Enum.PartType.Ball
end
local function crack(pos,accent)
 local anchor=part(arena,"EclipseRiftAnchor",Vector3.new(.2,.2,.2),pos,accent,Enum.Material.Neon);anchor.Transparency=1;anchor.CanCollide=false
 for i=1,3 do local beam=part(arena,"EclipseRift",Vector3.new(.22,5-i*.8,.22),pos+Vector3.new((i-2)*1.1,2,0),accent,Enum.Material.Neon);beam.CFrame=CFrame.new(beam.Position)*CFrame.Angles(0,0,math.rad((i-2)*24));beam.CanCollide=false end
 local emitter=Instance.new("ParticleEmitter");emitter.Name="EclipseDrift";emitter.Rate=2;emitter.Lifetime=NumberRange.new(1.2,2.1);emitter.Speed=NumberRange.new(.15,.65);emitter.SpreadAngle=Vector2.new(180,180);emitter.LightEmission=.25;emitter.Color=ColorSequence.new(accent);emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.18),NumberSequenceKeypoint.new(1,0)});emitter.Parent=anchor
end
local function cityNpc(pos,accent,name)
 local model=Instance.new("Model");model.Name=name;model.Parent=arena
 part(model,"Torso",Vector3.new(2,3,1),pos+Vector3.new(0,3,0),accent)
 local head=part(model,"Head",Vector3.new(1.4,1.4,1.4),pos+Vector3.new(0,5.2,0),C.white);head.Shape=Enum.PartType.Ball
 part(model,"LeftArm",Vector3.new(.65,2.5,.65),pos+Vector3.new(-1.3,3,0),accent)
 part(model,"RightArm",Vector3.new(.65,2.5,.65),pos+Vector3.new(1.3,3,0),accent)
 sign(model,"NPCLabel",name,pos+Vector3.new(0,6.2,-.2),Vector3.new(4,.5,.2),C.white)
end
local function buildCity()
 part(arena,"BoulevardWest",Vector3.new(280,2,34),Vector3.new(250,-1,0),Color3.fromRGB(55,62,69),Enum.Material.Asphalt)
 part(arena,"BoulevardEast",Vector3.new(300,2,34),Vector3.new(690,-1,0),Color3.fromRGB(55,62,69),Enum.Material.Asphalt)
 part(arena,"BoulevardNorth",Vector3.new(34,2,270),Vector3.new(420,-1,270),Color3.fromRGB(55,62,69),Enum.Material.Asphalt)
 part(arena,"BoulevardSouth",Vector3.new(34,2,290),Vector3.new(420,-1,-285),Color3.fromRGB(55,62,69),Enum.Material.Asphalt)
 part(arena,"CentralCrossing",Vector3.new(230,3,230),Vector3.new(420,-2,0),Color3.fromRGB(190,199,204),Enum.Material.Concrete)
 for lane=-3,3 do for side=-1,1,2 do
  part(arena,"CrosswalkStripe",Vector3.new(4,.12,34),Vector3.new(420+lane*9,.05,side*79),C.white)
  part(arena,"CrosswalkStripe",Vector3.new(34,.12,4),Vector3.new(420+side*79,.05,lane*9),C.white)
 end end
 for _,p in ipairs({Vector3.new(420,18,-116),Vector3.new(420,18,116)}) do
  local screen=part(arena,"EclipseCityScreen",Vector3.new(38,22,2),p,C.dark,Enum.Material.Metal)
  local g=Instance.new("SurfaceGui");g.Face=Enum.NormalId.Front;g.LightInfluence=0;g.Parent=screen
  local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(24,45,65);t.BackgroundTransparency=.1;t.Text="ECLIPSE CITY\nENERGIA • CORAGEM • EQUILÍBRIO";t.TextColor3=Color3.fromRGB(115,220,235);t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.Parent=g
 end
 for i=0,5 do local x=610+(i%3)*82;local z=(i<3 and -115 or 115);cityBuilding(x,z,58,48,72+(i%3)*18,({C.cyan,C.blue,C.green})[(i%3)+1],false) end
 for i=0,7 do local x=570+(i%4)*85;local z=(i<4 and -205 or 205);cityBuilding(x,z,54,42,38+(i%3)*8,C.blue,true) end
 for i=0,5 do
  local x=315+(i%3)*72;local z=210+math.floor(i/3)*78
  cityBuilding(x,z,42,38,26+(i%3)*7,C.cyan,false)
  for step=1,5 do part(arena,"FireEscapeStep",Vector3.new(7,.45,2),Vector3.new(x+25,step*2.3,z-17),C.dark,Enum.Material.Metal) end
  fragile(arena,"AlleyCrate",Vector3.new(3,3,3),Vector3.new(x-25,1.5,z+15),Color3.fromRGB(153,119,82),Enum.Material.WoodPlanks,25)
 end
 for i=0,5 do
  local x=620+i*42;local z=300+(i%2)*38;local height=18+(i%3)*5
  cityBuilding(x,z,34,32,height,C.blue,true)
  local roof=part(arena,"ParkourRoof",Vector3.new(30,1,28),Vector3.new(x,height+1,z),Color3.fromRGB(72,91,112),Enum.Material.Metal);roof:SetAttribute("ParkourRoof",true)
  if i>0 then part(arena,"ParkourBridge",Vector3.new(16,1,5),Vector3.new(x-21,height-2,z),C.white,Enum.Material.Metal) end
 end
 part(arena,"EclipseParkGround",Vector3.new(220,3,190),Vector3.new(420,-2,-355),Color3.fromRGB(147,178,145),Enum.Material.Grass)
 for i=0,17 do local x=330+(i%6)*34;local z=-420+math.floor(i/6)*55;cityTree(x,z) end
 for i=0,5 do
  fragile(arena,"ParkBench",Vector3.new(10,.7,2),Vector3.new(350+i*28,1,-330),C.blue,Enum.Material.WoodPlanks,28)
  fragile(arena,"ParkPost",Vector3.new(.6,6,.6),Vector3.new(325+i*38,3,-470),C.dark,Enum.Material.Metal,25)
 end
 for i=1,4 do dummy(Vector3.new(365+(i-1)*25,0,-350),i+10) end
 for x=150,820,70 do streetLamp(x,-23);streetLamp(x,23) end
 -- Low-rise storefront glazing and signal posts add destructible street-level detail.
 for _,x in ipairs({585,670,755,840}) do
  for _,z in ipairs({-42,42}) do local pane=fragile(arena,"CityStoreGlass",Vector3.new(12,7,.3),Vector3.new(x,3.5,z),C.glass,Enum.Material.Glass,20);pane.Transparency=.38 end
 end
 for _,p in ipairs({Vector3.new(300,0,-90),Vector3.new(540,0,-90),Vector3.new(300,0,90),Vector3.new(540,0,90)}) do
  fragile(arena,"TrafficSignalPole",Vector3.new(.65,8,.65),p+Vector3.new(0,4,0),C.dark,Enum.Material.Metal,35)
  local lamp=fragile(arena,"TrafficSignalHead",Vector3.new(1.6,3,.8),p+Vector3.new(0,8,0),Color3.fromRGB(70,85,95),Enum.Material.Metal,24)
  local red=part(arena,"SignalRed",Vector3.new(.55,.55,.2),lamp.Position+Vector3.new(0,.75,-.5),Color3.fromRGB(225,70,75),Enum.Material.Neon);red.CanCollide=false
  local green=part(arena,"SignalGreen",Vector3.new(.55,.55,.2),lamp.Position+Vector3.new(0,-.75,-.5),Color3.fromRGB(75,205,135),Enum.Material.Neon);green.CanCollide=false
 end
 for _,p in ipairs({Vector3.new(420,1,0),Vector3.new(700,1,0),Vector3.new(420,1,280),Vector3.new(420,1,-355),Vector3.new(0,1,0)}) do crack(p,Color3.fromRGB(93,125,232)) end
 sign(arena,"SpawnWelcome","PRAÇA SEGURA • BEM-VINDO À ECLIPSE CITY",Vector3.new(0,14,-28),Vector3.new(48,6,1),C.white)
 sign(arena,"TutorialBoard","TUTORIAL • M1 / DASH / BLOCK / SKILLS",Vector3.new(-34,8,-24),Vector3.new(14,8,1),C.cyan)
 sign(arena,"MissionBoard","MISSÕES • 10 KOs • RECOMPENSAS",Vector3.new(34,8,-24),Vector3.new(14,8,1),C.yellow)
 sign(arena,"RankingBoard","RANKING GLOBAL • TOP 10",Vector3.new(0,8,32),Vector3.new(18,8,1),C.blue)
 cityNpc(Vector3.new(-24,0,18),C.cyan,"Guia Eclipse");cityNpc(Vector3.new(24,0,18),C.yellow,"Treinador");cityNpc(Vector3.new(0,0,40),C.blue,"Mensageiro")
 for i=1,8 do local angle=math.rad((i-1)*45);local spawn=Instance.new("SpawnLocation");spawn.Name="CitySafeSpawn"..i;spawn.Size=Vector3.new(7,.6,7);spawn.Position=Vector3.new(math.cos(angle)*28,.3,math.sin(angle)*28);spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=3;spawn.Color=C.blue;spawn.Material=Enum.Material.SmoothPlastic;spawn.Parent=arena end
end

function A.Build()
 local old=workspace:FindFirstChild("EclipseArena");if old then old:Destroy() end;setupLight()
 arena=Instance.new("Model");arena.Name="EclipseArena";arena.Parent=workspace
 part(arena,"StationPlazaFloor",Vector3.new(260,6,260),Vector3.new(0,-3,0),C.floor,Enum.Material.Concrete)
 for x=-120,120,20 do part(arena,"PavingJoint",Vector3.new(.12,.03,250),Vector3.new(x,.04,0),Color3.fromRGB(185,194,198)) end
 for z=-120,120,20 do part(arena,"PavingJoint",Vector3.new(250,.03,.12),Vector3.new(0,.04,z),Color3.fromRGB(185,194,198)) end
 for _,z in ipairs({-54,54}) do part(arena,"TactileStrip",Vector3.new(210,.08,2.2),Vector3.new(0,.12,z),C.yellow);for x=-100,100,4 do part(arena,"TactileRidge",Vector3.new(.12,.04,1.8),Vector3.new(x,.19,z),Color3.fromRGB(255,220,120)) end end
 for _,x in ipairs({-9,9}) do part(arena,"Rail",Vector3.new(1.4,.18,210),Vector3.new(x,.05,-5),C.dark,Enum.Material.Metal) end
 for z=-108,92,5 do part(arena,"Sleeper",Vector3.new(22,.22,1.2),Vector3.new(0,.02,z),Color3.fromRGB(110,119,122),Enum.Material.WoodPlanks) end
 part(arena,"PlatformEdge",Vector3.new(230,.22,1.4),Vector3.new(0,.18,-103),C.yellow)
 part(arena,"MetroTrainBody",Vector3.new(68,12,18),Vector3.new(0,7,-82),C.white,Enum.Material.Metal);part(arena,"TrainBlueBand",Vector3.new(68.2,2,18.2),Vector3.new(0,3,-82),C.blue)
 for x=-27,27,9 do local w=part(arena,"TrainWindow",Vector3.new(7,4,.3),Vector3.new(x,8,-72.7),C.glass,Enum.Material.Glass);w.Transparency=.35 end
 for x=-96,-48,24 do for z=-36,84,40 do if x==-72 and z==44 then fragile(arena,"LightStationPillar",Vector3.new(3,15,3),Vector3.new(x,7.5,z),C.white,Enum.Material.Concrete,55) else part(arena,"StationPillar",Vector3.new(5,23,5),Vector3.new(x,11.5,z),C.white,Enum.Material.Concrete) end;part(arena,"PillarStripe",Vector3.new(5.1,1.1,5.1),Vector3.new(x,18,z),(x+z)%3==0 and C.cyan or C.blue);part(arena,"PillarBase",Vector3.new(6,.8,6),Vector3.new(x,.4,z),Color3.fromRGB(185,194,198),Enum.Material.Concrete) end end
 for x=48,96,24 do for z=-36,84,40 do if x==72 and z==44 then fragile(arena,"LightStationPillar",Vector3.new(3,15,3),Vector3.new(x,7.5,z),C.white,Enum.Material.Concrete,55) else part(arena,"StationPillar",Vector3.new(5,23,5),Vector3.new(x,11.5,z),C.white,Enum.Material.Concrete) end;part(arena,"PillarStripe",Vector3.new(5.1,1.1,5.1),Vector3.new(x,18,z),C.blue);part(arena,"PillarBase",Vector3.new(6,.8,6),Vector3.new(x,.4,z),Color3.fromRGB(185,194,198),Enum.Material.Concrete) end end
 shop(-72,"ECLIPSE STORE",C.blue);shop(0,"CAFÉ LUNAR",C.cyan);shop(72,"ARENA SHOP",C.green)
 poster(Vector3.new(-119,8,-30),"ESTAÇÃO ECLIPSE","Conecte-se. Treine. Supere seus limites.",C.blue);poster(Vector3.new(119,8,-30),"DESAFIO DIÁRIO","Entre na arena e conquiste seu lugar.",C.cyan)
 for _,z in ipairs({-28,30,90}) do for _,x in ipairs({-96,96}) do fragile(arena,"BenchSeat",Vector3.new(12,.7,2.2),Vector3.new(x,2.2,z),C.blue,Enum.Material.WoodPlanks,28);fragile(arena,"BenchBack",Vector3.new(12,2.4,.6),Vector3.new(x,3.6,z+.8),C.blue,Enum.Material.Metal,28);for side=-1,1,2 do fragile(arena,"BenchLeg",Vector3.new(.65,2,1.5),Vector3.new(x+side*4.5,1.1,z),C.dark,Enum.Material.Metal,22) end end end
 for i=1,8 do local x=(i%2==0 and 1 or -1)*(42+(i%3)*8);local z=-12+math.floor(i/2)*22;fragile(arena,"SupplyCrate",Vector3.new(4,4,4),Vector3.new(x,2,z),Color3.fromRGB(177,145,105),Enum.Material.WoodPlanks,30) end
 for _,x in ipairs({-112,112}) do local w=fragile(arena,"GlassPartition",Vector3.new(.4,10,26),Vector3.new(x,5,40),C.glass,Enum.Material.Glass,22);w.Transparency=.42 end
 local zone=part(arena,"KingZoneOutline",Vector3.new(.18,48,48),Vector3.new(420,.11,0),C.blue);zone.Shape=Enum.PartType.Cylinder;zone.CFrame*=CFrame.Angles(0,0,math.pi/2);zone.Transparency=.62;zone.CanCollide=false;zone.CanQuery=false
 for _,ang in ipairs({0,90,180,270}) do local r=math.rad(ang);local m=part(arena,"ZoneMarker",Vector3.new(1.5,.08,7),Vector3.new(420+math.cos(r)*25,.17,math.sin(r)*25),C.blue);m.CFrame=CFrame.new(m.Position)*CFrame.Angles(0,r,0) end
 sign(arena,"Wayfinding","ECLIPSE ARENA  •  PLATAFORMA CENTRAL",Vector3.new(0,19,-122),Vector3.new(46,5,1),C.white)
 part(arena,"TrainingWalkway",Vector3.new(24,3,34),Vector3.new(0,-1.5,143),C.white,Enum.Material.Concrete);part(arena,"TrainingFloor",Vector3.new(90,4,72),Vector3.new(0,-2,188),C.floor,Enum.Material.Concrete)
 sign(arena,"TrainingSign","ÁREA DE TREINO  •  ALVOS REGENERATIVOS",Vector3.new(0,13,151),Vector3.new(44,7,1),C.white)
 for i=1,4 do dummy(Vector3.new(-27+(i-1)*18,0,188),i) end
 for side=-1,1,2 do for step=1,7 do part(arena,"StationStair",Vector3.new(18,1,3),Vector3.new(side*105,step*.65,70+step*2.5),C.white,Enum.Material.Concrete) end end
 buildCity()
 local parts=0;for _,item in ipairs(arena:GetDescendants()) do if item:IsA("BasePart") then parts+=1 end end
 arena:SetAttribute("GeneratedPartCount",parts);print(string.format("[EclipseArena] City generated: %d BaseParts",parts))
end
function A.DamageAt(pos,power)
 if not arena or typeof(pos)~="Vector3" or typeof(power)~="number" then return 0 end
 local now=os.clock();if now-windowStart>=1 then windowStart,brokenCount=now,0 end
 local total=0
 for _,p in ipairs(CollectionService:GetTagged("EclipseBreakable")) do
  if brokenCount>=6 then break end
  if p:IsA("BasePart") and p:IsDescendantOf(arena) and not p:GetAttribute("Broken") and (p.Position-pos).Magnitude<=10 and power>=15 then
   local hp=(p:GetAttribute("BreakHP") or 30)-math.clamp(power,15,60);p:SetAttribute("BreakHP",hp)
   if hp<=0 then
    p:SetAttribute("Broken",true);brokenCount+=1;total+=1;local parent=p.Parent;local template=p:Clone();template.Anchored=true;template:SetAttribute("Broken",false);template:SetAttribute("BreakHP",template:GetAttribute("BreakMaxHP") or 30);CollectionService:RemoveTag(p,"EclipseBreakable")
    p.Anchored=false;p.CanCollide=true;p.AssemblyLinearVelocity=Vector3.new(math.random(-24,24),math.random(12,28),math.random(-24,24));p.AssemblyAngularVelocity=Vector3.new(math.random(-8,8),math.random(-8,8),math.random(-8,8))
    local sound=Instance.new("Sound");sound.SoundId="rbxasset://sounds/switch.wav";sound.Volume=.35;sound.Parent=p;sound:Play();Debris:AddItem(p,7)
    task.delay(30,function() if parent and parent.Parent and arena and arena.Parent then local replacement=template:Clone();replacement.CFrame=template.CFrame;replacement.Parent=parent;CollectionService:AddTag(replacement,"EclipseBreakable") end;template:Destroy() end)
   end
  end
 end
 return total
end
return A
