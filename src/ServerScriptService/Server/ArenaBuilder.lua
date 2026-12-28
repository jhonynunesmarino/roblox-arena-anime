local ArenaBuilder={}
local function part(parent,name,size,position,color,material,transparency)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.Position=position;p.Anchored=true;p.Color=color;p.Material=material or Enum.Material.Slate;p.Transparency=transparency or 0
 p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent;return p
end
function ArenaBuilder.Build()
 if workspace:FindFirstChild("EclipseArena") then return end
 local model=Instance.new("Model");model.Name="EclipseArena";model.Parent=workspace
 part(model,"MainPlatform",Vector3.new(240,5,240),Vector3.new(0,-2.5,0),Color3.fromRGB(23,26,43),Enum.Material.Basalt)
 local edge=Color3.fromRGB(65,80,125)
 for _,v in ipairs({{Vector3.new(240,34,5),Vector3.new(0,15,-120)},{Vector3.new(240,34,5),Vector3.new(0,15,120)},{Vector3.new(5,34,240),Vector3.new(-120,15,0)},{Vector3.new(5,34,240),Vector3.new(120,15,0)}}) do part(model,"ArenaBoundary",v[1],v[2],edge,Enum.Material.ForceField,0.35) end
 for i=1,8 do local a=math.rad((i-1)*45);local x,z=math.cos(a)*72,math.sin(a)*72
  part(model,"RaisedPlatform"..i,Vector3.new(25,3,19),Vector3.new(x,5,z),Color3.fromRGB(42,48,76),Enum.Material.Metal)
  part(model,"Pillar"..i,Vector3.new(7,20,7),Vector3.new(x,-7,z),Color3.fromRGB(55,67,105),Enum.Material.Neon,0.12)
 end
 for i=1,4 do local a=math.rad((i-1)*90+45);local x,z=math.cos(a)*34,math.sin(a)*34
  part(model,"Cover"..i,Vector3.new(12,13,12),Vector3.new(x,4,z),Color3.fromRGB(38,44,68),Enum.Material.Slate)
 end
 part(model,"CenterSigil",Vector3.new(44,0.35,44),Vector3.new(0,0.2,0),Color3.fromRGB(70,100,160),Enum.Material.Neon,0.45)
 for i=1,8 do local a=math.rad((i-1)*45);local spawn=Instance.new("SpawnLocation");spawn.Name="ArenaSpawn"..i;spawn.Size=Vector3.new(9,1,9);spawn.Position=Vector3.new(math.cos(a)*94,1,math.sin(a)*94);spawn.Anchored=true;spawn.Neutral=true;spawn.Duration=3;spawn.Transparency=0.18;spawn.Color=Color3.fromRGB(85,165,255);spawn.Parent=model end
 local lighting=game:GetService("Lighting");lighting.ClockTime=0.4;lighting.Brightness=1.8;lighting.Ambient=Color3.fromRGB(75,82,120);lighting.OutdoorAmbient=Color3.fromRGB(35,40,70)
 local atmosphere=lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere");atmosphere.Density=0.28;atmosphere.Offset=0.15;atmosphere.Color=Color3.fromRGB(145,155,205);atmosphere.Decay=Color3.fromRGB(45,50,90);atmosphere.Haze=1.4;atmosphere.Parent=lighting
end
return ArenaBuilder