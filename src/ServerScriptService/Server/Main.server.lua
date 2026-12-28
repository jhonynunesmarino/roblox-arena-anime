local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local DataService=require(script.Parent.DataService)
local ArenaBuilder=require(script.Parent.ArenaBuilder)
local Combat=require(script.Parent.CombatService)
ArenaBuilder.Build()

local remotes=Instance.new("Folder"); remotes.Name="EclipseRemotes"; remotes.Parent=ReplicatedStorage
local actionRemote=Instance.new("RemoteEvent"); actionRemote.Name="Action"; actionRemote.Parent=remotes
local notifyRemote=Instance.new("RemoteEvent"); notifyRemote.Name="Notify"; notifyRemote.Parent=remotes
local function makeStats(player,data)
    local folder=Instance.new("Folder"); folder.Name="leaderstats"; folder.Parent=player
    for _,name in ipairs({"KOs","Deaths","Coins"}) do
        local value=Instance.new("IntValue"); value.Name=name; value.Value=data[name]; value.Parent=folder
    end
end
local function applyTitle(player,character,data)
    local head=character:FindFirstChild("Head"); if not head then return end
    local old=head:FindFirstChild("EclipseTitle"); if old then old:Destroy() end
    local info
    for _,item in ipairs(Config.Cosmetics.Titles) do if item.Id==data.EquippedTitle then info=item end end
    if not info then return end
    local gui=Instance.new("BillboardGui"); gui.Name="EclipseTitle"; gui.Size=UDim2.fromOffset(180,30)
    gui.StudsOffset=Vector3.new(0,2.8,0); gui.AlwaysOnTop=true; gui.Parent=head
    local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundTransparency=1
    label.Text=info.Name; label.TextColor3=info.Color; label.TextStrokeTransparency=0.3
    label.Font=Enum.Font.GothamBold; label.TextScaled=true; label.Parent=gui
end
Players.PlayerAdded:Connect(function(player)
    local data=DataService.Load(player)
    player:SetAttribute("SelectedCharacter",data.Character)
    player:SetAttribute("DataReady",true)
    makeStats(player,data)
    player.CharacterAdded:Connect(function(character)
        character:SetAttribute("Awakening",0)
        task.wait(0.25); applyTitle(player,character,data)
        local hum=character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.Died:Connect(function()
                data.Deaths+=1
                local stats=player:FindFirstChild("leaderstats")
                if stats then stats.Deaths.Value=data.Deaths end
            end)
        end
    end)
end)
actionRemote.OnServerEvent:Connect(function(player,action,payload)
    if action=="BuyCosmetic" or action=="EquipTitle" or action=="SelectCharacter" then
        local data=DataService.Get(player)
        if not data or typeof(payload)~="table" then return end
        if action=="SelectCharacter" then
            if typeof(payload.id)=="string" and Config.Characters[payload.id] then
                data.Character=payload.id; player:SetAttribute("SelectedCharacter",payload.id)
            end
        elseif action=="BuyCosmetic" then
            if typeof(payload.id)~="string" then return end
            for _,item in ipairs(Config.Cosmetics.Titles) do
                if item.Id==payload.id and not table.find(data.OwnedTitles,item.Id) and data.Coins>=item.Cost then
                    data.Coins-=item.Cost; table.insert(data.OwnedTitles,item.Id)
                    local stats=player:FindFirstChild("leaderstats")
                    if stats then stats.Coins.Value=data.Coins end
                    notifyRemote:FireClient(player,"Comprado: "..item.Name)
                    break
                end
            end
        elseif action=="EquipTitle" then
            if typeof(payload.id)=="string" and table.find(data.OwnedTitles,payload.id) then
                data.EquippedTitle=payload.id
                if player.Character then applyTitle(player,player.Character,data) end
            end
        end
        return
    end
    Combat.Handle(player,action,typeof(payload)=="table" and payload or {},notifyRemote)
end)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do DataService.Save(player) end end)
