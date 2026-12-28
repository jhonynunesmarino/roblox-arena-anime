local ArenaBuilder = {}
local function part(parent, name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name=name; p.Size=size; p.Position=position; p.Anchored=true; p.Color=color
    p.Material=material or Enum.Material.Slate
    p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=parent
    return p
end
function ArenaBuilder.Build()
    if workspace:FindFirstChild("EclipseArena") then return end
    local model=Instance.new("Model"); model.Name="EclipseArena"; model.Parent=workspace
    part(model,"ArenaFloor",Vector3.new(180,4,180),Vector3.new(0,-2,0),Color3.fromRGB(27,30,48),Enum.Material.Basalt)
    part(model,"NorthWall",Vector3.new(180,30,4),Vector3.new(0,13,-90),Color3.fromRGB(45,48,72))
    part(model,"SouthWall",Vector3.new(180,30,4),Vector3.new(0,13,90),Color3.fromRGB(45,48,72))
    part(model,"EastWall",Vector3.new(4,30,180),Vector3.new(90,13,0),Color3.fromRGB(45,48,72))
    part(model,"WestWall",Vector3.new(4,30,180),Vector3.new(-90,13,0),Color3.fromRGB(45,48,72))
    for i=1,4 do
        local angle=math.rad((i-1)*90)
        part(model,"Obelisk"..i,Vector3.new(8,24,8),Vector3.new(math.cos(angle)*54,10,math.sin(angle)*54),Color3.fromRGB(68,74,112),Enum.Material.Neon)
    end
    for i=1,8 do
        local angle=math.rad((i-1)*45)
        local spawn=Instance.new("SpawnLocation")
        spawn.Name="ArenaSpawn"..i; spawn.Size=Vector3.new(8,1,8)
        spawn.Position=Vector3.new(math.cos(angle)*62,1,math.sin(angle)*62)
        spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0
        spawn.Transparency=0.25; spawn.Color=Color3.fromRGB(90,160,255); spawn.Parent=model
    end
end
return ArenaBuilder
