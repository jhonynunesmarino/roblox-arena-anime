-- Rebind Roblox's default third-person camera after every character load.
local Players=game:GetService("Players")
local player=Players.LocalPlayer
player.CameraMode=Enum.CameraMode.Classic
player.CameraMinZoomDistance=8
player.CameraMaxZoomDistance=24

local function bindCamera(character)
    local humanoid=character:WaitForChild("Humanoid",15)
    local root=character:WaitForChild("HumanoidRootPart",15)
    if not humanoid or not root then return end
    local camera=workspace.CurrentCamera
    if not camera then
        workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
        camera=workspace.CurrentCamera
    end
    if not camera then return end
    camera.CameraType=Enum.CameraType.Custom
    camera.CameraSubject=humanoid
    camera.FieldOfView=70
    humanoid.AutoRotate=true
    task.defer(function()
        if character.Parent and camera==workspace.CurrentCamera then
            camera.CameraType=Enum.CameraType.Custom
            camera.CameraSubject=humanoid
        end
    end)
end

if player.Character then task.spawn(bindCamera,player.Character) end
player.CharacterAdded:Connect(bindCamera)
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    local character=player.Character
    if character then task.defer(bindCamera,character) end
end)
