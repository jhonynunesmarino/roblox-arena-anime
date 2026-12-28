local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local action=ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("Action")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="EclipseSelect"; gui.ResetOnSpawn=false; gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame"); frame.Size=UDim2.fromOffset(220,160); frame.Position=UDim2.new(0,14,0.5,-80)
frame.BackgroundColor3=Color3.fromRGB(20,22,36); frame.BackgroundTransparency=0.15; frame.Parent=gui
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,10)
local heading=Instance.new("TextLabel"); heading.Size=UDim2.new(1,0,0,30); heading.BackgroundTransparency=1
heading.Text="LUTADOR"; heading.TextColor3=Color3.new(1,1,1); heading.Font=Enum.Font.GothamBold; heading.Parent=frame
local y=34
for id,info in pairs(Config.Characters) do
    local button=Instance.new("TextButton"); button.Size=UDim2.new(1,-16,0,34); button.Position=UDim2.fromOffset(8,y)
    button.Text=info.DisplayName; button.TextColor3=Color3.new(1,1,1); button.BackgroundColor3=Color3.fromRGB(48,55,85)
    button.Parent=frame
    button.MouseButton1Click:Connect(function() action:FireServer("SelectCharacter",{id=id}) end)
    y+=38
end
