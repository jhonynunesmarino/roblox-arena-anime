-- Persistent player profile with defensive migration and server-owned progression fields.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.GameConfig)
local Store = DataStoreService:GetDataStore(Config.DataStoreName)

local DataService = {}
local cache = {}
local loadSucceeded = {}
local saving = {}

local MAX_ATTEMPTS = 3
local function retry(operation, label, userId)
    local lastError
    for attempt = 1, MAX_ATTEMPTS do
        local ok, result = pcall(operation)
        if ok then return true, result end
        lastError = result
        if attempt < MAX_ATTEMPTS then task.wait(0.35 * (2 ^ (attempt - 1))) end
    end
    warn("[DataService] " .. label .. " failed after retries:", userId, lastError)
    return false, lastError
end

local DEFAULT = {
    Version = Config.DataVersion,
    Coins = Config.StartCoins,
    KOs = 0,
    Deaths = 0,
    Character = "Kaito",
    OwnedTitles = { "Rookie" },
    OwnedEmotes = {}, OwnedSkins = {}, OwnedFlashes = {},
    EquippedEmote = "", EquippedSkin = "", EquippedFlash = "",
    EquippedTitle = "Rookie",
    DailyLastClaimDay = -1,
    DailyLastClaimAt = 0,
    DailyStreak = 0,
    MissionKOs = 0,
    RedeemedCodes = {},
    TutorialSeen = false,
    Settings = {
        damage=true, shake=true, auto=false, scale=1,
        sfx=0.7, music=0.7, combat=0.8, shadows=true, smoke=true,
        stats=false, invert=false, gravity=false, sunset=false, dark=false, rain=false,
    },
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
    data.OwnedEmotes = {}
    data.OwnedSkins = {}
    data.OwnedFlashes = {}
    data.EquippedEmote = ""
    data.EquippedSkin = ""
    data.EquippedFlash = ""
    data.Settings = table.clone(DEFAULT.Settings)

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
    if typeof(raw.Settings) == "table" then
        for _, key in ipairs({"damage","shake","auto","shadows","smoke","stats","invert","gravity","sunset","dark","rain"}) do
            if typeof(raw.Settings[key]) == "boolean" then data.Settings[key] = raw.Settings[key] end
        end
        for _, key in ipairs({"scale","sfx","music","combat"}) do
            if typeof(raw.Settings[key]) == "number" and raw.Settings[key] == raw.Settings[key] then
                data.Settings[key] = math.clamp(raw.Settings[key], key == "scale" and 0.75 or 0, key == "scale" and 1.35 or 1)
            end
        end
    end
    for _, field in ipairs({"OwnedEmotes","OwnedSkins","OwnedFlashes"}) do
        local source = typeof(raw[field]) == "table" and raw[field] or {}
        local target = {}
        for _, id in ipairs(source) do if typeof(id) == "string" and #id <= 24 and #target < 100 and not table.find(target,id) then table.insert(target,id) end end
        data[field] = target
    end
    for _, field in ipairs({"EquippedEmote","EquippedSkin","EquippedFlash"}) do if typeof(raw[field]) == "string" and #raw[field] <= 24 then data[field] = raw[field] end end
    if not table.find(data.OwnedEmotes, data.EquippedEmote) then data.EquippedEmote = "" end
    if not table.find(data.OwnedSkins, data.EquippedSkin) then data.EquippedSkin = "" end
    if not table.find(data.OwnedFlashes, data.EquippedFlash) then data.EquippedFlash = "" end

    if typeof(raw.Character) == "string" then
        local legacyCharacter = raw.Character == "Kael" and "Kaito" or raw.Character == "Sable" and "Kurogane" or raw.Character
        if Config.Characters[legacyCharacter] then data.Character = legacyCharacter end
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
    local success, result = retry(function()
        return Store:UpdateAsync("u_" .. player.UserId, function(oldData)
            return sanitize(oldData)
        end)
    end, "Load", player.UserId)
    loaded = result

    if not success then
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
    while saving[player] do task.wait(0.05) end
    local data = cache[player]
    if not data or not loadSucceeded[player] then
        warn("[DataService] Save skipped; profile is not writable for", player.UserId)
        return
    end

    saving[player] = true
    local snapshot = sanitize(data)
    local success = retry(function()
        return Store:UpdateAsync("u_" .. player.UserId, function()
            return snapshot
        end)
    end, "Save", player.UserId)
    saving[player] = nil
    return success
end

-- Saves and releases profile memory when the player leaves.
function DataService.Remove(player)
    DataService.Save(player)
    cache[player] = nil
    loadSucceeded[player] = nil
end

Players.PlayerRemoving:Connect(DataService.Remove)

-- Periodic snapshots protect purchases and settings if a server closes unexpectedly.
task.spawn(function()
    while true do
        task.wait(90)
        for _, player in ipairs(Players:GetPlayers()) do
            task.spawn(DataService.Save, player)
        end
    end
end)

game:BindToClose(function()
    local pending = 0
    for _, player in ipairs(Players:GetPlayers()) do
        pending += 1
        task.spawn(function()
            DataService.Save(player)
            pending -= 1
        end)
    end
    local deadline = os.clock() + 25
    while pending > 0 and os.clock() < deadline do task.wait(0.1) end
end)

return DataService
