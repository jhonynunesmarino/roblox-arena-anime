local UserInputService=game:GetService("UserInputService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local remotes=ReplicatedStorage:WaitForChild("EclipseRemotes")
local action=remotes:WaitForChild("Action")
local notify=remotes:WaitForChild("Notify")
local blocking=false
local function send(name,data) action:FireServer(name,data or {}) end
UserInputService.InputBegan:Connect(function(input,processed)
    if processed then return end
    if input.UserInputType==Enum.UserInputType.MouseButton1 then send("M1")
    elseif input.KeyCode==Enum.KeyCode.Q then send("Dash")
    elseif input.KeyCode==Enum.KeyCode.F then blocking=true; send("Block",{enabled=true})
    elseif input.KeyCode==Enum.KeyCode.One then send("Skill",{slot=1})
    elseif input.KeyCode==Enum.KeyCode.Two then send("Skill",{slot=2})
    elseif input.KeyCode==Enum.KeyCode.Three then send("Skill",{slot=3})
    elseif input.KeyCode==Enum.KeyCode.Four then send("Skill",{slot=4})
    elseif input.KeyCode==Enum.KeyCode.G then send("Awaken")
    elseif input.KeyCode==Enum.KeyCode.B then
        local gui=player.PlayerGui:FindFirstChild("EclipseShop")
        if gui then gui.Enabled=not gui.Enabled end
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode==Enum.KeyCode.F and blocking then blocking=false; send("Block",{enabled=false}) end
end)
notify.OnClientEvent:Connect(function(kind,value)
    if kind=="Awakened" then print("DESPERTAR:",value)
    elseif typeof(kind)=="string" then print(kind) end
end)
