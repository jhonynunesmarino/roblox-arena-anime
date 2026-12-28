-- Client input and cosmetic combat effects. The server owns every combat outcome.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("EclipseRemotes")
local actionRemote = remotes:WaitForChild("Action")
local notifyRemote = remotes:WaitForChild("Notify")

local blocking = false
local sprinting = false
local shiftHeld = false
local lastWPress = 0
local connections = {}
local activeVisuals = 0
local activeDamageNumbers = 0
local cameraShakeToken = 0
local MAX_LOCAL_VISUALS = 12
local MAX_DAMAGE_NUMBERS = 12

-- Sends an action request without sending damage, currency, or cooldown values.
local function sendAction(action, payload)
    actionRemote:FireServer(action, payload or {})
end

-- Creates a short-lived local visual effect from server-replicated parameters.
local function createVisual(kind, position, color, size, duration)
    if typeof(position) ~= "Vector3" or typeof(size) ~= "number" or activeVisuals >= MAX_LOCAL_VISUALS then return end
    activeVisuals += 1
    size = math.clamp(size, 1, 40)
    duration = math.clamp(typeof(duration) == "number" and duration or 0.25, 0.1, 0.75)

    local effectPart = Instance.new("Part")
    effectPart.Anchored = true
    effectPart.CanCollide = false
    effectPart.CastShadow = false
    effectPart.Material = Enum.Material.Neon
    effectPart.Color = typeof(color) == "Color3" and color or Color3.new(1, 1, 1)
    effectPart.Transparency = 0.25
    effectPart.Shape = kind == "Burst" and Enum.PartType.Ball or Enum.PartType.Cylinder

    if kind == "Beam" then
        effectPart.Size = Vector3.new(0.8, math.max(2, size), 0.8)
        effectPart.CFrame = CFrame.new(position) * CFrame.Angles(0, 0, math.pi / 2)
    elseif kind == "Wave" then
        effectPart.Size = Vector3.new(1, 0.4, 1)
        effectPart.CFrame = CFrame.new(position)
    else
        local diameter = math.max(1, size)
        effectPart.Size = Vector3.new(diameter, diameter, diameter)
        effectPart.CFrame = CFrame.new(position)
    end

    effectPart.Parent = workspace

    if kind == "Wave" then
        local mesh = Instance.new("SpecialMesh")
        mesh.MeshType = Enum.MeshType.Sphere
        mesh.Parent = effectPart
    end

    local light = Instance.new("PointLight")
    light.Color = effectPart.Color
    light.Range = math.clamp(size * 2, 8, 30)
    light.Brightness = 2
    light.Parent = effectPart

    local effectDuration = duration
    task.spawn(function()
        local startedAt = os.clock()
        while effectPart.Parent and os.clock() - startedAt < effectDuration do
            local progress = (os.clock() - startedAt) / effectDuration
            effectPart.Transparency = 0.25 + progress * 0.75
            if kind == "Wave" then
                effectPart.Size = Vector3.new(size * 2 * progress, 0.35, size * 2 * progress)
            end
            task.wait()
        end
        if effectPart.Parent then effectPart:Destroy() end
        activeVisuals = math.max(0, activeVisuals - 1)
    end)

    Debris:AddItem(effectPart, effectDuration + 0.2)
end

-- Adds a temporary local aura to the character identified by the server.
local function createAwakeningAura(userId, color, duration)
    local targetPlayer = Players:GetPlayerByUserId(userId)
    local character = targetPlayer and targetPlayer.Character
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then
        return
    end

    local oldLight = root:FindFirstChild("EclipseAwakeningLight")
    local oldEmitter = root:FindFirstChild("EclipseAwakeningParticles")
    if oldLight then oldLight:Destroy() end
    if oldEmitter then oldEmitter:Destroy() end
    local light = Instance.new("PointLight")
    light.Name = "EclipseAwakeningLight"
    light.Color = color
    light.Range = 14
    light.Brightness = 2
    light.Parent = root

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "EclipseAwakeningParticles"
    emitter.Rate = 12
    emitter.Lifetime = NumberRange.new(0.45, 0.9)
    emitter.Speed = NumberRange.new(2, 5)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Color = ColorSequence.new(color)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.3),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Parent = root

    Debris:AddItem(light, duration)
    Debris:AddItem(emitter, duration)
end


-- Shows server-confirmed damage as a local floating number.
local function showDamageNumber(position, amount)
    if typeof(position) ~= "Vector3" or activeDamageNumbers >= MAX_DAMAGE_NUMBERS then return end
    activeDamageNumbers += 1
    local anchor = Instance.new("Part")
    anchor.Name = "LocalDamageNumberAnchor"
    anchor.Anchored = true
    anchor.CanCollide = false
    anchor.CanQuery = false
    anchor.CanTouch = false
    anchor.Transparency = 1
    anchor.Size = Vector3.new(0.1, 0.1, 0.1)
    anchor.Position = position + Vector3.new(0, 2.5, 0)
    anchor.Parent = workspace
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.fromOffset(110, 44)
    billboard.AlwaysOnTop = true
    billboard.Adornee = anchor
    billboard.Parent = anchor
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "-" .. tostring(amount)
    label.TextColor3 = Color3.fromRGB(255, 225, 155)
    label.TextStrokeColor3 = Color3.fromRGB(30, 18, 45)
    label.TextStrokeTransparency = 0.15
    label.Font = Enum.Font.GothamBlack
    label.TextScaled = true
    label.Parent = billboard
    TweenService:Create(anchor, TweenInfo.new(0.65, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = anchor.Position + Vector3.new(0, 2.2, 0) }):Play()
    TweenService:Create(label, TweenInfo.new(0.65), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
    Debris:AddItem(anchor, 0.75)
    task.delay(0.8, function() activeDamageNumbers = math.max(0, activeDamageNumbers - 1) end)
end

-- A small local camera offset avoids fighting Roblox's camera controller.
local function shakeCamera(intensity)
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid then
        return
    end
    cameraShakeToken += 1
    local thisShake = cameraShakeToken
    task.spawn(function()
        local started = os.clock()
        while thisShake == cameraShakeToken and os.clock() - started < 0.16 and humanoid.Parent do
            local fade = 1 - (os.clock() - started) / 0.16
            humanoid.CameraOffset = Vector3.new(
                (math.random() - 0.5) * intensity * fade,
                (math.random() - 0.5) * intensity * fade,
                0
            )
            task.wait(0.025)
        end
        if thisShake == cameraShakeToken and humanoid.Parent then humanoid.CameraOffset = Vector3.zero end
    end)
end

-- Uses built-in Roblox sound assets at deliberately low volume.
local function playImpactSound(strong)
    local sound = Instance.new("Sound")
    sound.SoundId = strong and "rbxasset://sounds/swordslash.wav"
        or "rbxasset://sounds/electronicpingshort.wav"
    sound.Volume = strong and 0.28 or 0.18
    sound.PlaybackSpeed = strong and 0.92 or 1.12
    sound.Parent = SoundService
    SoundService:PlayLocalSound(sound)
    Debris:AddItem(sound, 2)
end

-- Ends block input and notifies the server that the key was released.
local function stopBlocking()
    if not blocking then
        return
    end
    blocking = false
    sendAction("Block", { enabled = false })
end

-- Maps keyboard, mouse, and gamepad input to supported server actions.
local function onInputBegan(input, processed)
    if processed then
        return
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.KeyCode == Enum.KeyCode.ButtonR2 then
        sendAction("M1")
    elseif input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.ButtonX then
        sendAction("Dash")
    elseif input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then
        blocking = true
        sendAction("Block", { enabled = true })
    elseif input.KeyCode == Enum.KeyCode.One or input.KeyCode == Enum.KeyCode.ButtonA then
        sendAction("Skill", { slot = 1 })
    elseif input.KeyCode == Enum.KeyCode.Two or input.KeyCode == Enum.KeyCode.ButtonB then
        sendAction("Skill", { slot = 2 })
    elseif input.KeyCode == Enum.KeyCode.Three or input.KeyCode == Enum.KeyCode.DPadUp then
        sendAction("Skill", { slot = 3 })
    elseif input.KeyCode == Enum.KeyCode.Four or input.KeyCode == Enum.KeyCode.DPadDown then
        sendAction("Skill", { slot = 4 })
    elseif input.KeyCode == Enum.KeyCode.G or input.KeyCode == Enum.KeyCode.ButtonY then
        sendAction("Awaken")
    elseif input.KeyCode == Enum.KeyCode.R or input.KeyCode == Enum.KeyCode.ButtonR1 then
        sendAction("Special")
    elseif input.KeyCode == Enum.KeyCode.T or input.KeyCode == Enum.KeyCode.DPadLeft then
        sendAction("Ultimate")
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        shiftHeld = true
        sprinting = true
        sendAction("Sprint", { enabled = true })
    elseif input.KeyCode == Enum.KeyCode.LeftAlt then
        UserInputService.MouseBehavior = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
            and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
    elseif input.KeyCode == Enum.KeyCode.W then
        local now = os.clock()
        if now - lastWPress <= 0.32 then
            sprinting = not sprinting
            if not shiftHeld then
                sendAction("Sprint", { enabled = sprinting })
            end
        end
        lastWPress = now
    elseif input.KeyCode == Enum.KeyCode.B then
        local shop = player.PlayerGui:FindFirstChild("EclipseShop")
        if shop then
            shop.Enabled = not shop.Enabled
        end
    end
end

-- Releases block when the keyboard key or gamepad trigger is released.
local function onInputEnded(input)
    if input.KeyCode == Enum.KeyCode.F or input.KeyCode == Enum.KeyCode.ButtonL2 then
        stopBlocking()
    elseif input.KeyCode == Enum.KeyCode.LeftShift then
        shiftHeld = false
        sprinting = false
        sendAction("Sprint", { enabled = false })
    end
end

table.insert(connections, UserInputService.InputBegan:Connect(onInputBegan))
table.insert(connections, UserInputService.InputEnded:Connect(onInputEnded))

table.insert(connections, notifyRemote.OnClientEvent:Connect(function(kind, a, b, c, d, e)
    if kind == "HitConfirmed" then
        showDamageNumber(a, b)
        local wasTarget = c == player.UserId
        local wasAttacker = d == player.UserId
        if wasTarget or wasAttacker then
            local strong = (tonumber(b) or 0) >= 18
            shakeCamera(wasTarget and (strong and 0.55 or 0.25) or 0.14)
            playImpactSound(strong)
        end
    elseif kind == "FX" then
        createVisual(a, b, c, d, e)
    elseif kind == "AwakeningAura" then
        createAwakeningAura(a, b, c)
    elseif kind == "Awakened" then
        print("DESPERTAR:", a)
    elseif kind == "Killstreak" then
        createAwakeningAura(c, Color3.fromRGB(255, 205, 95), 2.5)
    elseif kind == "VictoryFX" then
        createAwakeningAura(a, Color3.fromRGB(255, 235, 145), 5)
    elseif kind == "Parry" then
        print("PARRY PERFEITO!")
    elseif kind == "Parried" then
        print("ATAQUE DEFENDIDO")
    elseif kind == "Message" then
        print(a)
    end
end))

-- Releases held block and disconnects local input events when this script is removed.
script.Destroying:Connect(function()
    stopBlocking()
    cameraShakeToken += 1
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.CameraOffset = Vector3.zero end
    for _, connection in ipairs(connections) do connection:Disconnect() end
end)
