-- Persistent player profile with defensive migration and server-owned progression fields.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local Store = DataStoreService:GetDataStore(Config.DataStoreName)

local DataService = {}
local cache = {}
local loadSucceeded = {}

local DEFAULT = {
    Version = Config.DataVersion,
    Coins = Config.StartCoins,
    KOs = 0,
    Deaths = 0,
    Character = "Kael",
    OwnedTitles = { "Rookie" },
    EquippedTitle = "Rookie",
    DailyLastClaimDay = -1,
    DailyLastClaimAt = 0,
    DailyStreak = 0,
    MissionKOs = 0,
    RedeemedCodes = {},
    TutorialSeen = false,
}

-- Converts persisted numbers to bounded integers.
local function sanitizeInteger(value, minimum, maximum, fallback)
    if typeof(value) ~= "number" or value ~= value then
        return fallback
    end
    return math.clamp(math.floor(value), minimum, maximum)
end

-- Migrates older profiles while preserving valid owned data.
local function sanitize(raw)
    local data = table.clone(DEFAULT)
    data.OwnedTitles = { "Rookie" }
    data.RedeemedCodes = {}

    if typeof(raw) ~= "table" then
        return data
    end

    data.Version = Config.DataVersion
    data.Coins = sanitizeInteger(raw.Coins, 0, Config.MaxCoins, DEFAULT.Coins)
    data.KOs = sanitizeInteger(raw.KOs, 0, 10000000, 0)
    data.Deaths = sanitizeInteger(raw.Deaths, 0, 10000000, 0)
    data.DailyLastClaimDay = sanitizeInteger(raw.DailyLastClaimDay, -1, 100000000, -1)
    data.DailyLastClaimAt = sanitizeInteger(raw.DailyLastClaimAt, 0, 5000000000, 0)
    data.DailyStreak = sanitizeInteger(raw.DailyStreak, 0, Config.DailyRewardMaxStreak, 0)
    data.MissionKOs = sanitizeInteger(raw.MissionKOs, 0, Config.MissionKOGoal - 1, 0)
    data.TutorialSeen = raw.TutorialSeen == true

    if typeof(raw.Character) == "string" and Config.Characters[raw.Character] then
        data.Character = raw.Character
    end

    if typeof(raw.OwnedTitles) == "table" then
        for _, id in ipairs(raw.OwnedTitles) do
            if typeof(id) == "string" then
                for _, item in ipairs(Config.Cosmetics.Titles) do
                    if item.Id == id and not table.find(data.OwnedTitles, id) then
                        table.insert(data.OwnedTitles, id)
                    end
                end
            end
        end
    end

    if typeof(raw.EquippedTitle) == "string" and table.find(data.OwnedTitles, raw.EquippedTitle) then
        data.EquippedTitle = raw.EquippedTitle
    end

    if typeof(raw.RedeemedCodes) == "table" then
        for _, code in ipairs(raw.RedeemedCodes) do
            if typeof(code) == "string" and #code <= 32 and not table.find(data.RedeemedCodes, code) then
                table.insert(data.RedeemedCodes, code)
            end
        end
    end

    return data
end

-- Returns the in-memory profile for a loaded player.
function DataService.Get(player)
    return cache[player]
end

-- Loads and migrates the profile; failed loads are marked read-only for safety.
function DataService.Load(player)
    local loaded
    local success, err = pcall(function()
        loaded = Store:UpdateAsync("u_" .. player.UserId, function(oldData)
            return sanitize(oldData)
        end)
    end)

    if not success then
        warn("[DataService] Load failed for", player.UserId, err)
        loaded = table.clone(DEFAULT)
        loaded.OwnedTitles = { "Rookie" }
        loaded.RedeemedCodes = {}
        loadSucceeded[player] = false
    else
        loadSucceeded[player] = true
    end

    cache[player] = sanitize(loaded)
    return cache[player]
end

-- Saves a sanitized snapshot only after a successful load.
function DataService.Save(player)
    local data = cache[player]
    if not data or not loadSucceeded[player] then
        warn("[DataService] Save skipped; profile is not writable for", player.UserId)
        return
    end

    local snapshot = sanitize(data)
    local success, err = pcall(function()
        Store:UpdateAsync("u_" .. player.UserId, function()
            return snapshot
        end)
    end)

    if not success then
        warn("[DataService] Save failed for", player.UserId, err)
    end
end

-- Saves and releases profile memory when the player leaves.
function DataService.Remove(player)
    DataService.Save(player)
    cache[player] = nil
    loadSucceeded[player] = nil
end

Players.PlayerRemoving:Connect(DataService.Remove)

return DataService
