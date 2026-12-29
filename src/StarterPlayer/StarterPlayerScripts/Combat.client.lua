-- Client input and cosmetic combat effects. The server owns every combat outcome.

-- Client-side combat input and local-only cinematic presentation.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local function waitForRemote(name)
    for attempt = 1, 3 do
        local folder = ReplicatedStorage:WaitForChild("EclipseRemotes", 5)
        local remote = folder and folder:WaitForChild(name, 5)
        if remote then
            return remote
        end
        task.wait(0.25)
    end
    warn("[EclipseCombat] Remote " .. name .. " indisponível após tentativas.")
end

local actionRemote = waitForRemote("Action")
local fallbackNotify = Instance.new("BindableEvent")
local notifyRemote = waitForRemote("Notify") or { OnClientEvent = fallbackNotify.Event }
actionRemote = actionRemote or {
    FireServer = function()
        warn("[EclipseCombat] Ação ignorada: canal do servidor indisponível.")
    end,
}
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
    if typeof(position) ~= "Vector3" or typeof(size) ~= "number" or activeVisuals >= MAX_LOCAL_VISUALS then
        return
    end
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
        if effectPart.Parent then
            effectPart:Destroy()
        end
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
    if oldLight then
        oldLight:Destroy()
    end
    if oldEmitter then
        oldEmitter:Destroy()
    end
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

-- Plays a locally-rendered punch on every client from the server-approved combo index.
local punchTokens = {}
local function playM1Animation(userId, combo, finisherType, color)
    local targetPlayer = Players:GetPlayerByUserId(tonumber(userId) or 0)
    local character = targetPlayer and targetPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not character or not humanoid then return end
    local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
    local shoulder
    for _, item in ipairs(character:GetDescendants()) do
        if item:IsA("Motor6D") and (item.Name == "RightShoulder" or item.Name == "Right Shoulder") then
            shoulder = item
            break
        end
    end
    if not shoulder then return end
    local key = "EclipseM1_" .. tostring(userId)
    punchTokens[userId] = (punchTokens[userId] or 0) + 1
    local token = punchTokens[userId]
    pcall(function() RunService:UnbindFromRenderStep(key) end)
    local duration = combo == 4 and 0.34 or 0.23
    local side = combo == 2 and -1 or 1
    local startedAt = os.clock()
    RunService:BindToRenderStep(key, Enum.RenderPriority.Last.Value, function()
        if punchTokens[userId] ~= token or not shoulder.Parent then
            RunService:UnbindFromRenderStep(key)
            return
        end
        local alpha = math.clamp((os.clock() - startedAt) / duration, 0, 1)
        local swing = math.sin(alpha * math.pi)
        local pitch = combo == 4 and -2.05 or -1.55
        shoulder.Transform = CFrame.Angles(pitch * swing, side * 0.18 * swing, side * 0.22 * swing)
        if alpha >= 1 then
            shoulder.Transform = CFrame.identity
            RunService:UnbindFromRenderStep(key)
        end
    end)
    if rightHand then
        local flash = Instance.new("Part")
        flash.Name = "EclipseM1Flash"
        flash.Shape = Enum.PartType.Ball
        flash.Size = Vector3.new(combo == 4 and 1.25 or 0.8, combo == 4 and 1.25 or 0.8, combo == 4 and 1.25 or 0.8)
        flash.Material = Enum.Material.Neon
        flash.Color = typeof(color) == "Color3" and color or Color3.fromRGB(230, 245, 255)
        flash.Transparency = 0.18
        flash.Anchored = true
        flash.CanCollide = false
        flash.CanTouch = false
        flash.CanQuery = false
        flash.CFrame = rightHand.CFrame * CFrame.new(0, -0.35, -0.65)
        flash.Parent = workspace
        TweenService:Create(flash, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Size = flash.Size * 2.1, Transparency = 1
        }):Play()
        Debris:AddItem(flash, 0.2)
    end
end

-- Shows server-confirmed damage as a local floating number.

local function showDamageNumber(position, amount)
    if player:GetAttribute("EclipseSetting_damage") == false then
        return
    end
    if typeof(position) ~= "Vector3" or activeDamageNumbers >= MAX_DAMAGE_NUMBERS then
        return
    end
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
    task.delay(0.8, function() activeDamageNumbers = math.max(0, activeDamageNumbers - 1)
    end)
end

-- A small local camera offset avoids fighting Roblox's camera controller.

local function shakeCamera(intensity)
    if player:GetAttribute("EclipseSetting_shake") == false then
        return
    end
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
        if thisShake == cameraShakeToken and humanoid.Parent then
            humanoid.CameraOffset = Vector3.zero
        end
    end)
end

-- Adds a readable hit flash, colored particles, and temporary ground fracture marks.

local function createHitImpact(position,color,amount,targetUserId)
    if typeof(position)~="Vector3" then
        return
    end
    color=typeof(color)=="Color3" and color or Color3.fromRGB(255,220,150)
    local target=Players:GetPlayerByUserId(tonumber(targetUserId) or 0)
    local targetCharacter=target and target.Character
    if targetCharacter then
        local highlight=Instance.new("Highlight")
        highlight.Name="EclipseHitFlash"
        highlight.Adornee=targetCharacter
        highlight.FillColor=color
        highlight.OutlineColor=Color3.new(1,1,1)
        highlight.FillTransparency=.18
        highlight.OutlineTransparency=.05
        highlight.DepthMode=Enum.HighlightDepthMode.Occluded
        highlight.Parent=targetCharacter
        Debris:AddItem(highlight,.18)
    end
    if activeVisuals>=MAX_LOCAL_VISUALS then
        return
    end
    activeVisuals+=1
    local anchor=Instance.new("Part")
    anchor.Name="EclipseImpactParticles"
    anchor.Size=Vector3.new(.2,.2,.2)
    anchor.Position=position+Vector3.new(0,-2.4,0)
    anchor.Anchored=true
    anchor.CanCollide=false
    anchor.CanQuery=false
    anchor.Transparency=1
    anchor.Parent=workspace
    local attachment=Instance.new("Attachment")
    attachment.Parent=anchor
    local emitter=Instance.new("ParticleEmitter")
    emitter.Color=ColorSequence.new(color)
    emitter.Lifetime=NumberRange.new(.18,.42)
    emitter.Speed=NumberRange.new(8,17)
    emitter.SpreadAngle=Vector2.new(180,180)
    emitter.Rate=0
    emitter.LightEmission=.25
    emitter.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.34),NumberSequenceKeypoint.new(1,0)})
    emitter.Parent=attachment
    emitter:Emit(math.clamp(math.floor((tonumber(amount) or 10)*.7),8,24))
    for i=1,3 do
        local crack=Instance.new("Part")
        crack.Name="EclipseGroundFracture"
        crack.Size=Vector3.new(2+(tonumber(amount) or 10)*.12,.08,.22)
        crack.CFrame=CFrame.new(anchor.Position+Vector3.new(0,.08,0))*CFrame.Angles(0,math.rad((i-1)*60),math.rad((i-2)*8))
        crack.Anchored=true
        crack.CanCollide=false
        crack.CanQuery=false
        crack.Material=Enum.Material.Slate
        crack.Color=Color3.fromRGB(37,39,45)
        crack.Parent=workspace
        Debris:AddItem(crack,.65)
    end
    Debris:AddItem(anchor,.55)
    task.delay(.6,function() activeVisuals=math.max(0,activeVisuals-1)
    end)
end
local activeDomainGui
local activeDomainFov
local domainBarTween

local function showDomainCinematic(ownerName,domainName,accent,duration)
    if activeDomainGui then
        activeDomainGui:Destroy()
        activeDomainGui=nil
    end
    if domainBarTween then
        domainBarTween:Cancel()
        domainBarTween=nil
    end
    local camera=workspace.CurrentCamera
    if camera then
        activeDomainFov=camera.FieldOfView
        TweenService:Create(camera,TweenInfo.new(.25,Enum.EasingStyle.Quad),{FieldOfView=56}):Play()
    end
    local gui=Instance.new("ScreenGui")
    gui.Name="EclipseDomainCinematic"
    gui.IgnoreGuiInset=true
    gui.ResetOnSpawn=false
    gui.DisplayOrder=1000
    gui.Parent=player:WaitForChild("PlayerGui")
    activeDomainGui=gui
    local cut=Instance.new("Frame")
    cut.Size=UDim2.fromScale(1,1)
    cut.BackgroundColor3=Color3.fromRGB(10,12,20)
    cut.BackgroundTransparency=.16
    cut.BorderSizePixel=0
    cut.Parent=gui
    local panel=Instance.new("Frame")
    panel.AnchorPoint=Vector2.new(.5,.5)
    panel.Position=UDim2.fromScale(.5,.5)
    panel.Size=UDim2.fromScale(.88,.48)
    panel.Rotation=-2
    panel.BackgroundColor3=Color3.fromRGB(25,28,42)
    panel.BorderSizePixel=0
    panel.Parent=cut
    local stroke=Instance.new("UIStroke")
    stroke.Color=accent
    stroke.Thickness=4
    stroke.Parent=panel
    local stripe=Instance.new("Frame")
    stripe.Size=UDim2.new(1,0,0,8)
    stripe.Position=UDim2.new(0,0,1,-8)
    stripe.BackgroundColor3=accent
    stripe.BorderSizePixel=0
    stripe.Parent=panel
    local title=Instance.new("TextLabel")
    title.BackgroundTransparency=1
    title.Size=UDim2.new(1,-30,.42,0)
    title.Position=UDim2.fromOffset(15,12)
    title.Text="ECLIPSE TOTAL"
    title.TextColor3=Color3.new(1,1,1)
    title.TextStrokeTransparency=.35
    title.Font=Enum.Font.GothamBlack
    title.TextScaled=true
    title.Parent=panel
    local domain=Instance.new("TextLabel")
    domain.BackgroundTransparency=1
    domain.Size=UDim2.new(1,-36,.3,0)
    domain.Position=UDim2.new(0,18,.48,0)
    domain.Text=string.upper(tostring(domainName))
    domain.TextColor3=accent
    domain.TextStrokeTransparency=.3
    domain.Font=Enum.Font.GothamBold
    domain.TextScaled=true
    domain.TextWrapped=true
    domain.Parent=panel
    local owner=Instance.new("TextLabel")
    owner.BackgroundTransparency=1
    owner.Size=UDim2.new(1,-30,.14,0)
    owner.Position=UDim2.new(0,15,.82,0)
    owner.Text=tostring(ownerName).." • DOMÍNIO MANIFESTADO"
    owner.TextColor3=Color3.fromRGB(226,232,244)
    owner.Font=Enum.Font.Gotham
    owner.TextScaled=true
    owner.Parent=panel
    local top=Instance.new("Frame")
    top.Size=UDim2.new(.72,0,0,8)
    top.Position=UDim2.new(.14,0,0,14)
    top.BackgroundColor3=Color3.fromRGB(39,48,55)
    top.BorderSizePixel=0
    top.Parent=gui
    local fill=Instance.new("Frame")
    fill.Size=UDim2.fromScale(1,1)
    fill.BackgroundColor3=Color3.fromRGB(76,218,130)
    fill.BorderSizePixel=0
    fill.Parent=top
    local caption=Instance.new("TextLabel")
    caption.BackgroundTransparency=1
    caption.Size=UDim2.new(.9,0,0,24)
    caption.Position=UDim2.new(.05,0,0,26)
    caption.Text="ECLIPSE TOTAL  •  "..tostring(domainName)
    caption.TextColor3=Color3.new(1,1,1)
    caption.TextStrokeTransparency=.25
    caption.Font=Enum.Font.GothamBold
    caption.TextScaled=true
    caption.Parent=gui
    local total=math.max(1,tonumber(duration) or 10)
    domainBarTween=TweenService:Create(fill,TweenInfo.new(total,Enum.EasingStyle.Linear),{Size=UDim2.new(0,0,1,0)})
    domainBarTween:Play()
    shakeCamera(.5)
    task.delay(1.55,function()
        if activeDomainGui~=gui then
            return
        end
        TweenService:Create(cut,TweenInfo.new(.35),{BackgroundTransparency=1}):Play()
        TweenService:Create(panel,TweenInfo.new(.35),{BackgroundTransparency=1}):Play()
        for _,descendant in ipairs(panel:GetDescendants()) do
            if descendant:IsA("TextLabel") then
                TweenService:Create(descendant,TweenInfo.new(.3),{TextTransparency=1,TextStrokeTransparency=1}):Play()
            elseif descendant:IsA("UIStroke") then
                TweenService:Create(descendant,TweenInfo.new(.3),{Transparency=1}):Play()
            elseif descendant:IsA("Frame") then
                TweenService:Create(descendant,TweenInfo.new(.3),{BackgroundTransparency=1}):Play()
            end
        end
        task.delay(.4,function() if cut.Parent then
                cut:Destroy()
            end
        end)
    end)
end

local function hideDomainCinematic()
    if domainBarTween then
        domainBarTween:Cancel()
        domainBarTween=nil
    end
    if activeDomainGui then
        activeDomainGui:Destroy()
        activeDomainGui=nil
    end
    local camera=workspace.CurrentCamera
    if camera and activeDomainFov then
        TweenService:Create(camera,TweenInfo.new(.35,Enum.EasingStyle.Quad),{FieldOfView=activeDomainFov}):Play()
    end
    activeDomainFov=nil
end

-- Uses built-in Roblox sound assets at deliberately low volume.

local function playImpactSound(strong)
    local sound = Instance.new("Sound")
    sound.SoundId = strong and "rbxasset://sounds/swordslash.wav"
    or "rbxasset://sounds/electronicpingshort.wav"
    sound.Volume = strong and 0.28 or 0.18
    local combatGroup = SoundService:FindFirstChild("EclipseCombat")
    if not combatGroup then
        combatGroup = Instance.new("SoundGroup")
        combatGroup.Name = "EclipseCombat"
        combatGroup.Parent = SoundService
    end
    sound.SoundGroup = combatGroup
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
local lastTouchSprintTap=0
table.insert(connections,UserInputService.TouchTap:Connect(function(positions,processed)
    if processed or not UserInputService.TouchEnabled or not positions or not positions[1] then return end
    local camera=workspace.CurrentCamera
    local width=camera and camera.ViewportSize.X or 720
    if positions[1].X>width*.46 then return end
    local now=os.clock()
    if now-lastTouchSprintTap<=.32 then
        sprinting=not sprinting
        if not shiftHeld then sendAction("Sprint",{enabled=sprinting}) end
        lastTouchSprintTap=0
    else
        lastTouchSprintTap=now
    end
end))
table.insert(connections, UserInputService.InputBegan:Connect(onInputBegan))
table.insert(connections, UserInputService.InputEnded:Connect(onInputEnded))
table.insert(connections, notifyRemote.OnClientEvent:Connect(function(kind, a, b, c, d, e)
    if kind == "M1Swing" then
        playM1Animation(a, b, c, d)
    elseif kind == "HitConfirmed" then
        showDamageNumber(a, b)
        createHitImpact(a, e, b, c)
        local wasTarget = c == player.UserId
        local wasAttacker = d == player.UserId
        if wasTarget or wasAttacker then
            local strong = (tonumber(b) or 0) >= 18
            shakeCamera(wasTarget and (strong and 0.55 or 0.25) or 0.14)
            playImpactSound(strong)
        end
    elseif kind == "FX" then
        createVisual(a, b, c, d, e)
    elseif kind == "DomainStart" then
        showDomainCinematic(a,b,c,d)
    elseif kind == "DomainEnd" then
        hideDomainCinematic()
    elseif kind == "AwakeningAura" then
        createAwakeningAura(a, b, c)
    elseif kind == "Killstreak" then
        createAwakeningAura(c, Color3.fromRGB(255, 205, 95), 2.5)
    elseif kind == "VictoryFX" then
        createAwakeningAura(a, Color3.fromRGB(255, 235, 145), 5)
    end
end))

-- Releases held block and disconnects local input events when this script is removed.
script.Destroying:Connect(function()
    stopBlocking()
    cameraShakeToken += 1
    hideDomainCinematic()
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.CameraOffset = Vector3.zero
    end
    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end
end)
