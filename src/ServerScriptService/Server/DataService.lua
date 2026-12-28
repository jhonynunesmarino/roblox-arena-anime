local DataStoreService=game:GetService("DataStoreService")
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local Store=DataStoreService:GetDataStore(Config.DataStoreName)
local DataService={}
local cache={}
local loadSucceeded={}
local DEFAULT={Version=Config.DataVersion,Coins=Config.StartCoins,KOs=0,Deaths=0,Character="Kael",OwnedTitles={"Rookie"},EquippedTitle="Rookie"}

local function integer(value,minValue,maxValue,fallback)
    if typeof(value)~="number" or value~=value then return fallback end
    return math.clamp(math.floor(value),minValue,maxValue)
end
local function sanitize(raw)
    local data=table.clone(DEFAULT)
    if typeof(raw)~="table" then return data end
    data.Version=Config.DataVersion
    data.Coins=integer(raw.Coins,0,Config.MaxCoins,DEFAULT.Coins)
    data.KOs=integer(raw.KOs,0,10000000,0)
    data.Deaths=integer(raw.Deaths,0,10000000,0)
    if typeof(raw.Character)=="string" and Config.Characters[raw.Character] then data.Character=raw.Character end
    local owned={"Rookie"}
    if typeof(raw.OwnedTitles)=="table" then
        for _,id in ipairs(raw.OwnedTitles) do
            if typeof(id)=="string" then
                for _,item in ipairs(Config.Cosmetics.Titles) do
                    if item.Id==id and not table.find(owned,id) then table.insert(owned,id) end
                end
            end
        end
    end
    data.OwnedTitles=owned
    if typeof(raw.EquippedTitle)=="string" and table.find(owned,raw.EquippedTitle) then data.EquippedTitle=raw.EquippedTitle end
    return data
end
function DataService.Get(player) return cache[player] end
function DataService.Load(player)
    local loaded
    local ok,err=pcall(function()
        loaded=Store:UpdateAsync("u_"..player.UserId,function(old) return sanitize(old) end)
    end)
    if not ok then
        warn("[DataService] Load failed for",player.UserId,err)
        loaded=table.clone(DEFAULT)
        loadSucceeded[player]=false
    else
        loadSucceeded[player]=true
    end
    cache[player]=sanitize(loaded)
    return cache[player]
end
function DataService.Save(player)
    local data=cache[player]
    if not data or not loadSucceeded[player] then
        warn("[DataService] Save skipped; load did not succeed for",player.UserId)
        return
    end
    local snapshot=sanitize(data)
    local ok,err=pcall(function()
        Store:UpdateAsync("u_"..player.UserId,function() return snapshot end)
    end)
    if not ok then warn("[DataService] Save failed for",player.UserId,err) end
end
function DataService.Remove(player)
    DataService.Save(player); cache[player]=nil; loadSucceeded[player]=nil
end
Players.PlayerRemoving:Connect(DataService.Remove)
game:BindToClose(function() for _,player in ipairs(Players:GetPlayers()) do DataService.Save(player) end end)
return DataService
