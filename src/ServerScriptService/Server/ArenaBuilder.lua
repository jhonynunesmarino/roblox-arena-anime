-- Builds the original Eclipse Arena map once per server.
local ArenaBuilder = {}

-- Creates a smooth anchored map part with consistent defaults.
local function createPart(parent, name, size, position, color, material, transparency)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Transparency = transparency or 0
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

-- Adds boundaries, platforms, cover, spawn points, and arena atmosphere.
function ArenaBuilder.Build()
    if workspace:FindFirstChild("EclipseArena") then
        return
    end

    local arena = Instance.new("Model")
    arena.Name = "EclipseArena"
    arena.Parent = workspace

    createPart(arena, "MainPlatform", Vector3.new(240, 5, 240), Vector3.new(0, -2.5, 0),
        Color3.fromRGB(23, 26, 43), Enum.Material.Basalt)

    local boundaryColor = Color3.fromRGB(65, 80, 125)
    local boundaries = {
        { Vector3.new(240, 34, 5), Vector3.new(0, 15, -120) },
        { Vector3.new(240, 34, 5), Vector3.new(0, 15, 120) },
        { Vector3.new(5, 34, 240), Vector3.new(-120, 15, 0) },
        { Vector3.new(5, 34, 240), Vector3.new(120, 15, 0) },
    }

    for _, boundary in ipairs(boundaries) do
        createPart(arena, "ArenaBoundary", boundary[1], boundary[2],
            boundaryColor, Enum.Material.ForceField, 0.35)
    end

    for index = 1, 8 do
        local angle = math.rad((index - 1) * 45)
        local x = math.cos(angle) * 72
        local z = math.sin(angle) * 72

        createPart(arena, "RaisedPlatform" .. index, Vector3.new(25, 3, 19),
            Vector3.new(x, 5, z), Color3.fromRGB(42, 48, 76), Enum.Material.Metal)
        createPart(arena, "Pillar" .. index, Vector3.new(7, 20, 7),
            Vector3.new(x, -7, z), Color3.fromRGB(55, 67, 105), Enum.Material.Neon, 0.12)
    end

    for index = 1, 4 do
        local angle = math.rad((index - 1) * 90 + 45)
        local x = math.cos(angle) * 34
        local z = math.sin(angle) * 34
        createPart(arena, "Cover" .. index, Vector3.new(12, 13, 12),
            Vector3.new(x, 4, z), Color3.fromRGB(38, 44, 68), Enum.Material.Slate)
    end

    createPart(arena, "CenterSigil", Vector3.new(44, 0.35, 44), Vector3.new(0, 0.2, 0),
        Color3.fromRGB(70, 100, 160), Enum.Material.Neon, 0.45)

    for index = 1, 8 do
        local angle = math.rad((index - 1) * 45)
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "ArenaSpawn" .. index
        spawn.Size = Vector3.new(9, 1, 9)
        spawn.Position = Vector3.new(math.cos(angle) * 94, 1, math.sin(angle) * 94)
        spawn.Anchored = true
        spawn.Neutral = true
        spawn.Duration = 3
        spawn.Transparency = 0.18
        spawn.Color = Color3.fromRGB(85, 165, 255)
        spawn.Parent = arena
    end

    local lighting = game:GetService("Lighting")
    lighting.ClockTime = 0.4
    lighting.Brightness = 1.8
    lighting.Ambient = Color3.fromRGB(75, 82, 120)
    lighting.OutdoorAmbient = Color3.fromRGB(35, 40, 70)

    local atmosphere = lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Density = 0.28
    atmosphere.Offset = 0.15
    atmosphere.Color = Color3.fromRGB(145, 155, 205)
    atmosphere.Decay = Color3.fromRGB(45, 50, 90)
    atmosphere.Haze = 1.4
    atmosphere.Parent = lighting
end

return ArenaBuilder
