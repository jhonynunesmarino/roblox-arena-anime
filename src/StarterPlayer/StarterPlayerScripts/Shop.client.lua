local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local action=ReplicatedStorage:WaitForChild("EclipseRemotes"):WaitForChild("Action")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui"); gui.Name="EclipseShop"; gui.ResetOnSpawn=false; gui.Enabled=false
gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame"); panel.Size=UDim2.fromOffset(330,280); panel.Position=UDim2.new(0.5,-165,0.5,-140)
panel.BackgroundColor3=Color3.fromRGB(20,22,36); panel.BorderSizePixel=0; panel.Parent=gui
Instance.new("UICorner",panel).CornerRadius=UDim.new(0,12)
local title=Instance.new("TextLabel"); title.Size=UDim2.new(1,-20,0,42); title.Position=UDim2.fromOffset(10,4)
title.BackgroundTransparency=1; title.Text="LOJA COSMÉTICA  •  B"; title.TextColor3=Color3.fromRGB(240,240,255)
title.Font=Enum.Font.GothamBold; title.TextSize=18; title.Parent=panel
local y=54
for _,item in ipairs(Config.Cosmetics.Titles) do
    local button=Instance.new("TextButton"); button.Size=UDim2.new(1,-24,0,42); button.Position=UDim2.fromOffset(12,y)
    button.BackgroundColor3=Color3.fromRGB(45,50,78); button.TextColor3=item.Color
    button.Font=Enum.Font.GothamSemibold; button.TextSize=14
    button.Text=item.Name.."  •  "..item.Cost.." Coins"; button.Parent=panel
    Instance.new("UICorner",button).CornerRadius=UDim.new(0,8)
    button.MouseButton1Click:Connect(function()
        action:FireServer("BuyCosmetic",{id=item.Id})
        action:FireServer("EquipTitle",{id=item.Id})
    end)
    y+=49
end
local close=Instance.new("TextButton"); close.Size=UDim2.fromOffset(28,28); close.Position=UDim2.new(1,-34,0,8)
close.BackgroundColor3=Color3.fromRGB(130,55,65); close.Text="X"; close.TextColor3=Color3.new(1,1,1); close.Parent=panel
close.MouseButton1Click:Connect(function() gui.Enabled=false end)
