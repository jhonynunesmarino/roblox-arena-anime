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
 Lighting.ClockTime=13.2;Lighting.Brightness=3;Lighting.ExposureCompensation=.1;Lighting.Ambient=Color3.fromRGB(155,165,172);Lighting.OutdoorAmbient=Color3.fromRGB(175,185,190);Lighting.EnvironmentDiffuseScale=.8;Lighting.EnvironmentSpecularScale=.35
 local a=Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere");a.Density=.12;a.Offset=.15;a.Color=Color3.fromRGB(215,232,241);a.Decay=Color3.fromRGB(175,196,208);a.Glare=.05;a.Haze=.25;a.Parent=Lighting
 local b=Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect");b.Intensity=.12;b.Size=18;b.Threshold=1.6;b.Parent=Lighting
 local cc=Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect");cc.Brightness=.02;cc.Contrast=.04;cc.Saturation=-.02;cc.TintColor=Color3.fromRGB(245,249,250);cc.Parent=Lighting
 local sky=Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky");sky.CelestialBodiesShown=true;sky.StarCount=0;sky.SunAngularSize=12;sky.MoonAngularSize=0;sky.Parent=Lighting
 local clouds=workspace.Terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds");clouds.Cover=.28;clouds.Density=.32;clouds.Color=Color3.fromRGB(245,249,250);clouds.Parent=workspace.Terrain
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
 local zone=part(arena,"KingZoneOutline",Vector3.new(.18,48,48),Vector3.new(0,.11,0),C.blue);zone.Shape=Enum.PartType.Cylinder;zone.CFrame*=CFrame.Angles(0,0,math.pi/2);zone.Transparency=.62;zone.CanCollide=false;zone.CanQuery=false
 for _,ang in ipairs({0,90,180,270}) do local r=math.rad(ang);local m=part(arena,"ZoneMarker",Vector3.new(1.5,.08,7),Vector3.new(math.cos(r)*25,.17,math.sin(r)*25),C.blue);m.CFrame=CFrame.new(m.Position)*CFrame.Angles(0,r,0) end
 sign(arena,"Wayfinding","ECLIPSE ARENA  •  PLATAFORMA CENTRAL",Vector3.new(0,19,-122),Vector3.new(46,5,1),C.white)
 part(arena,"TrainingWalkway",Vector3.new(24,3,34),Vector3.new(0,-1.5,143),C.white,Enum.Material.Concrete);part(arena,"TrainingFloor",Vector3.new(90,4,72),Vector3.new(0,-2,188),C.floor,Enum.Material.Concrete)
 sign(arena,"TrainingSign","ÁREA DE TREINO  •  ALVOS REGENERATIVOS",Vector3.new(0,13,151),Vector3.new(44,7,1),C.white)
 for i=1,4 do dummy(Vector3.new(-27+(i-1)*18,0,188),i) end
 for side=-1,1,2 do for step=1,7 do part(arena,"StationStair",Vector3.new(18,1,3),Vector3.new(side*105,step*.65,70+step*2.5),C.white,Enum.Material.Concrete) end end
 for i=1,8 do local a=math.rad((i-1)*45);local s=Instance.new("SpawnLocation");s.Name="ArenaSpawn"..i;s.Size=Vector3.new(8,.6,8);s.Position=Vector3.new(math.cos(a)*106,.3,math.sin(a)*106);s.Anchored=true;s.Neutral=true;s.Duration=2;s.Color=C.blue;s.Material=Enum.Material.SmoothPlastic;s.Parent=arena end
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
