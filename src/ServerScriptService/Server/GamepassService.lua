-- Server-authoritative gamepass ownership cache and benefit helpers.
local MarketplaceService = game:GetService("MarketplaceService")
local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)

local GamepassService = {}
local ownershipCache = {}

local function configuredId(passName)
    local pass = Config.Gamepasses[passName]
    return pass and tonumber(pass.Id) or 0
end

-- Checks ownership safely; disabled IDs never call MarketplaceService.
function GamepassService.HasPass(player, passName)
    local passId = configuredId(passName)
    if passId <= 0 then
        return false
    end

    local userCache = ownershipCache[player]
    if userCache and userCache[passName] ~= nil then
        return userCache[passName]
    end

    local success, ownsPass = pcall(
        MarketplaceService.UserOwnsGamePassAsync,
        MarketplaceService,
        player.UserId,
        passId
    )

    if not success then
        warn("[GamepassService] Ownership check failed:", player.UserId, passName, ownsPass)
        return false
    end

    ownershipCache[player] = ownershipCache[player] or {}
    ownershipCache[player][passName] = ownsPass == true
    return ownsPass == true
end

-- Refreshes ownership after a purchase completes on Roblox's purchase flow.
function GamepassService.Refresh(player, passId)
    ownershipCache[player] = ownershipCache[player] or {}
    for passName in pairs(Config.Gamepasses) do
        if configuredId(passName) == passId and passId > 0 then
            ownershipCache[player][passName] = true
        end
    end
end

-- Server-only awakening multiplier. The client never supplies or selects this value.
function GamepassService.AwakeningMultiplier(player)
    return GamepassService.HasPass(player, "FastAwakening") and 1.5 or 1
end

-- Returns the combined server-calculated KO coin multiplier.
function GamepassService.CoinMultiplier(player)
    local multiplier = 1
    if GamepassService.HasPass(player, "DoubleCoins") then
        multiplier *= 2
    end
    if GamepassService.HasPass(player, "VIP") then
        multiplier *= 1.5
    end
    return multiplier
end

-- Releases cached ownership when the player leaves.
function GamepassService.Remove(player)
    ownershipCache[player] = nil
end

return GamepassService
