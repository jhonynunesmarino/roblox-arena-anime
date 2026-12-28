-- Builds the original Eclipse Arena battleground and its training district.
local Lighting = game:GetService("Lighting")

local ArenaBuilder = {}

local COLORS = {
    Deep = Color3.fromRGB(18, 25, 43),
    Stone = Color3.fromRGB(40, 55, 77),
    Teal = Color3.fromRGB(55, 225, 210),
    Gold = Color3.fromRGB(255, 195, 75),
    Violet = Color3.fromRGB(185, 115, 255),
    White = Color3.fromRGB(225, 240, 255),
}

-- Creates an anchored decorative or structural part.
local function makePart(parent, name, size, position, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Shape = shape or Enum.PartType.Block
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

-- Adds a glowing crystal cluster to a colored combat zone.
local function addCrystal(parent, position, color, index)
    local base = makePart(parent, "CrystalPedestal" .. index, Vector3.new(5, 2, 5),
        position, COLORS.Stone, Enum.Material.Metal)
    base.CFrame *= CFrame.Angles(0, math.rad(index * 27), 0)

    local crystal = makePart(parent, "EclipseCrystal" .. index, Vector3.new(2.2, 8, 2.2),
        position + Vector3.new(0, 5, 0), color, Enum.Material.Neon)
    crystal.CFrame *= CFrame.Angles(math.rad(8), math.rad(index * 19), math.rad(12))

    local light = Instance.new("PointLight")
    light.Color = color
    light.Range = 22
    light.Brightness = 2.4
    light.Parent = crystal
end

-- Creates a floating arena sign with original game branding.
local function addSign(parent, position, rotation)
    local board = makePart(parent, "EclipseArenaSign", Vector3.new(34, 8, 1),
        position, Color3.fromRGB(12, 19, 35), Enum.Material.Metal)
    board.CFrame *= CFrame.Angles(0, rotation, 0)

    local gui = Instance.new("SurfaceGui")
    gui.Face = Enum.NormalId.Front
    gui.LightInfluence = 0
    gui.Parent = board

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "E C L I P S E   A R E N A"
    label.TextColor3 = COLORS.White
    label.TextStrokeTransparency = 0.35
    label.Font = Enum.Font.GothamBlack
    label.TextScaled = true
    label.Parent = gui
end

-- Creates a simple server-owned training dummy with regenerating health.
local function addTrainingDummy(parent, position, index)
    local model = Instance.new("Model")
    model.Name = "TrainingDummy" .. index
    model:SetAttribute("TrainingDummy", true)
    model.Parent = parent

    local root = makePart(model, "HumanoidRootPart", Vector3.new(2, 2, 1),
        position + Vector3.new(0, 3, 0), Color3.fromRGB(80, 90, 110), Enum.Material.Metal)
    root.Transparency = 1
    root.CanCollide = false

    local torso = makePart(model, "Torso", Vector3.new(2.5, 3, 1.3),
        position + Vector3.new(0, 3, 0), Color3.fromRGB(90, 125, 145), Enum.Material.Metal)
    local head = makePart(model, "Head", Vector3.new(1.7, 1.7, 1.7),
        position + Vector3.new(0, 5.4, 0), Color3.fromRGB(215, 205, 180), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    local humanoid = Instance.new("Humanoid")
    humanoid.MaxHealth = 250
    humanoid.Health = 250
    humanoid.DisplayName = "Alvo de treino"
    humanoid.Parent = model

    local rootWeld = Instance.new("WeldConstraint")
    rootWeld.Part0 = root
    rootWeld.Part1 = torso
    rootWeld.Parent = root

    local headWeld = Instance.new("WeldConstraint")
    headWeld.Part0 = torso
    headWeld.Part1 = head
    headWeld.Parent = torso

    model.PrimaryPart = root
    task.spawn(function()
        while model.Parent and humanoid.Health > 0 do
            task.wait(1)
            if humanoid.Health < humanoid.MaxHealth then
                humanoid.Health = math.min(humanoid.MaxHealth, humanoid.Health + 12)
            end
        end
        while model.Parent and humanoid.Health <= 0 do
            task.wait(3)
            if model.Parent then
                humanoid.Health = humanoid.MaxHealth
            end
        end
    end)
end

-- Adds the atmospheric eclipse lighting stack without darkening gameplay visibility.
local function configureLighting()
    Lighting.ClockTime = 17.4
    Lighting.Brightness = 3
    Lighting.ExposureCompensation = 0.25
    Lighting.Ambient = Color3.fromRGB(115, 125, 165)
    Lighting.OutdoorAmbient = Color3.fromRGB(100, 110, 150)
    Lighting.EnvironmentDiffuseScale = 0.45
    Lighting.EnvironmentSpecularScale = 0.65

    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
    atmosphere.Density = 0.22
    atmosphere.Offset = 0.1
    atmosphere.Color = Color3.fromRGB(185, 195, 235)
    atmosphere.Decay = Color3.fromRGB(80, 95, 145)
    atmosphere.Glare = 0.18
    atmosphere.Haze = 0.8
    atmosphere.Parent = Lighting

    local bloom = Lighting:FindFirstChildOfClass("BloomEffect") or Instance.new("BloomEffect")
    bloom.Intensity = 0.55
    bloom.Size = 28
    bloom.Threshold = 1.15
    bloom.Parent = Lighting

    local correction = Lighting:FindFirstChildOfClass("ColorCorrectionEffect") or Instance.new("ColorCorrectionEffect")
    correction.Brightness = 0.08
    correction.Contrast = 0.12
    correction.Saturation = 0.12
    correction.TintColor = Color3.fromRGB(220, 225, 255)
    correction.Parent = Lighting

    local sky = Lighting:FindFirstChildOfClass("Sky") or Instance.new("Sky")
    sky.CelestialBodiesShown = true
    sky.StarCount = 3500
    sky.SunAngularSize = 8
    sky.MoonAngularSize = 18
    sky.Parent = Lighting
end

-- Builds the central arena, spectator structure, and separate training zone.
function ArenaBuilder.Build()
    if workspace:FindFirstChild("EclipseArena") then
        configureLighting()
        return
    end

    configureLighting()

    local arena = Instance.new("Model")
    arena.Name = "EclipseArena"
    arena.Parent = workspace

    makePart(arena, "MainPlatform", Vector3.new(260, 6, 260),
        Vector3.new(0, -3, 0), COLORS.Deep, Enum.Material.Slate)

    -- Alternating radial floor inlays make the combat space readable.
    for index = 1, 16 do
        local angle = math.rad(index * 22.5)
        local tile = makePart(arena, "FloorInlay" .. index, Vector3.new(5, 0.18, 112),
            Vector3.new(0, 0.12, 0), index % 2 == 0 and Color3.fromRGB(38, 70, 90) or Color3.fromRGB(65, 52, 92),
            Enum.Material.Neon)
        tile.CFrame = CFrame.new(0, 0.12, 0) * CFrame.Angles(0, angle, 0)
        tile.Transparency = 0.5
        tile.CanCollide = false
    end

    -- A layered eclipse sigil glows beneath the center of the arena.
    local outerRing = makePart(arena, "EclipseOuterRing", Vector3.new(0.3, 52, 52),
        Vector3.new(0, 0.25, 0), COLORS.Gold, Enum.Material.Neon, Enum.PartType.Cylinder)
    outerRing.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
    outerRing.Transparency = 0.25

    local coreDisk = makePart(arena, "EclipseCore", Vector3.new(0.34, 30, 30),
        Vector3.new(0, 0.42, 0), Color3.fromRGB(30, 40, 72), Enum.Material.Neon, Enum.PartType.Cylinder)
    coreDisk.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
    coreDisk.Transparency = 0.12

    local innerRing = makePart(arena, "EclipseInner", Vector3.new(0.38, 17, 17),
        Vector3.new(0, 0.62, 0), COLORS.Teal, Enum.Material.Neon, Enum.PartType.Cylinder)
    innerRing.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
    innerRing.Transparency = 0.3

    local boundary = Color3.fromRGB(80, 115, 155)
    local walls = {
        { Vector3.new(260, 28, 5), Vector3.new(0, 12, -130) },
        { Vector3.new(90, 28, 5), Vector3.new(-85, 12, 130) },
        { Vector3.new(90, 28, 5), Vector3.new(85, 12, 130) },
        { Vector3.new(5, 28, 260), Vector3.new(-130, 12, 0) },
        { Vector3.new(5, 28, 260), Vector3.new(130, 12, 0) },
    }
    for index, wall in ipairs(walls) do
        local part = makePart(arena, "ArenaBoundary" .. index, wall[1], wall[2],
            boundary, Enum.Material.ForceField)
        part.Transparency = 0.55
    end

    -- Raised combat platforms, crystals, and cover create distinct fight lanes.
    local zoneColors = { COLORS.Teal, COLORS.Gold, COLORS.Violet }
    for index = 1, 12 do
        local angle = math.rad((index - 1) * 30)
        local position = Vector3.new(math.cos(angle) * 83, 0, math.sin(angle) * 83)
        makePart(arena, "RaisedPlatform" .. index, Vector3.new(25, 3, 22),
            position + Vector3.new(0, 5, 0), COLORS.Stone, Enum.Material.Metal)
        makePart(arena, "Pillar" .. index, Vector3.new(7, 20, 7),
            position + Vector3.new(0, -7, 0), COLORS.Stone, Enum.Material.Slate)
        addCrystal(arena, position + Vector3.new(0, 7, 0), zoneColors[(index - 1) % 3 + 1], index)
    end

    for index = 1, 8 do
        local angle = math.rad((index - 1) * 45 + 22.5)
        local position = Vector3.new(math.cos(angle) * 42, 0, math.sin(angle) * 42)
        makePart(arena, "Cover" .. index, Vector3.new(12, 12, 12),
            position + Vector3.new(0, 5, 0), Color3.fromRGB(45, 57, 82), Enum.Material.Slate)
    end

    -- Perimeter stands give the arena a visible battleground silhouette.
    for tier = 1, 3 do
        local radius = 142 + tier * 7
        for segment = 1, 24 do
            local angle = math.rad((segment - 1) * 15)
            local seat = makePart(arena, "SpectatorStand", Vector3.new(13, 3, 7),
                Vector3.new(math.cos(angle) * radius, tier * 4, math.sin(angle) * radius),
                tier == 2 and COLORS.Gold or COLORS.Stone, Enum.Material.Metal)
            seat.CFrame = CFrame.lookAt(seat.Position, Vector3.new(0, seat.Position.Y, 0))
        end
    end

    -- A suspended eclipse sculpture provides a recognizable skyline landmark.
    local eclipseMoon = makePart(arena, "SkyEclipseMoon", Vector3.new(34, 34, 34),
        Vector3.new(0, 142, -176), Color3.fromRGB(12, 18, 35), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
    eclipseMoon.CanCollide = false
    local moonLight = Instance.new("PointLight")
    moonLight.Color = COLORS.Teal
    moonLight.Range = 45
    moonLight.Brightness = 1.8
    moonLight.Parent = eclipseMoon

    local eclipseHalo = makePart(arena, "SkyEclipseHalo", Vector3.new(2, 46, 46),
        Vector3.new(0, 142, -176), COLORS.Gold, Enum.Material.Neon, Enum.PartType.Cylinder)
    eclipseHalo.CFrame *= CFrame.Angles(0, 0, math.pi / 2)
    eclipseHalo.Transparency = 0.2
    eclipseHalo.CanCollide = false

    addSign(arena, Vector3.new(0, 23, -118), 0)
    addSign(arena, Vector3.new(0, 23, 118), math.pi)

    -- Spawn pads sit around the outside of the main fighting circle.
    for index = 1, 8 do
        local angle = math.rad((index - 1) * 45)
        local spawn = Instance.new("SpawnLocation")
        spawn.Name = "ArenaSpawn" .. index
        spawn.Size = Vector3.new(10, 1, 10)
        spawn.Position = Vector3.new(math.cos(angle) * 108, 1, math.sin(angle) * 108)
        spawn.Anchored = true
        spawn.Neutral = true
        spawn.Duration = 2
        spawn.Color = zoneColors[(index - 1) % 3 + 1]
        spawn.Material = Enum.Material.Neon
        spawn.Parent = arena
    end

    -- Training yard is isolated from the FFA combat ring.
    local trainingCenter = Vector3.new(0, 0, 188)
    makePart(arena, "TrainingWalkway", Vector3.new(24, 3, 34),
        Vector3.new(0, -1.5, 143), Color3.fromRGB(34, 66, 76), Enum.Material.Metal)
    makePart(arena, "TrainingFloor", Vector3.new(90, 4, 72),
        trainingCenter + Vector3.new(0, -2, 0), Color3.fromRGB(29, 53, 66), Enum.Material.Slate)

    local trainingSign = makePart(arena, "TrainingSign", Vector3.new(46, 9, 1),
        trainingCenter + Vector3.new(0, 14, -31), Color3.fromRGB(12, 22, 38), Enum.Material.Metal)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Front
    surface.Parent = trainingSign
    local signText = Instance.new("TextLabel")
    signText.Size = UDim2.fromScale(1, 1)
    signText.BackgroundTransparency = 1
    signText.Text = "ÁREA DE TREINO • ALVOS REGENERATIVOS"
    signText.TextColor3 = COLORS.Teal
    signText.TextScaled = true
    signText.Font = Enum.Font.GothamBold
    signText.Parent = surface

    for index = 1, 4 do
        addTrainingDummy(arena, trainingCenter + Vector3.new(-27 + (index - 1) * 18, 0, 3), index)
    end
end

return ArenaBuilder
