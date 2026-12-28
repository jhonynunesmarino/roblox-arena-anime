-- Server-side daily rewards, KO mission, redeem codes, and global KO ranking.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local Config = require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local DataService = require(script.Parent.DataService)

local Progression = {}
local rankingStore = DataStoreService:GetOrderedDataStore("EclipseArena_GlobalKOs_v1")
local nameCache = {}

local REDEEM_CODES = {
    ECLIPSE100 = 100,
}

local function utcDay(timestamp)
    return math.floor(timestamp / 86400)
end

local function syncCoins(player, data)
    local stats = player:FindFirstChild("leaderstats")
    local coins = stats and stats:FindFirstChild("Coins")
    if coins then
        coins.Value = data.Coins
    end
end

-- Grants a once-per-UTC-day reward with a capped consecutive-day streak.
function Progression.ClaimDaily(player)
    local data = DataService.Get(player)
    if not data then
        return false, "Dados ainda carregando."
    end

    local now = os.time()
    local today = utcDay(now)
    if data.DailyLastClaimAt > 0 and now - data.DailyLastClaimAt < 86400 then
        return false, "Recompensa diária disponível após 24 horas."
    end

    if data.DailyLastClaimAt > 0 and now - data.DailyLastClaimAt < 172800 then
        data.DailyStreak = math.min(Config.DailyRewardMaxStreak, data.DailyStreak + 1)
    else
        data.DailyStreak = 1
    end

    data.DailyLastClaimDay = today
    data.DailyLastClaimAt = now
    local reward = Config.DailyRewardBase + (data.DailyStreak - 1) * Config.DailyRewardStep
    data.Coins = math.min(Config.MaxCoins, data.Coins + reward)
    syncCoins(player, data)
    DataService.Save(player)
    return true, string.format("Dia %d: +%d moedas.", data.DailyStreak, reward)
end

-- Redeems a configured code once per player and persists its usage.
function Progression.RedeemCode(player, code)
    local data = DataService.Get(player)
    if not data or typeof(code) ~= "string" then
        return false, "Código inválido."
    end

    code = string.upper(string.gsub(code, "%s+", ""))
    local reward = REDEEM_CODES[code]
    if not reward then
        return false, "Código inválido ou expirado."
    end

    if table.find(data.RedeemedCodes, code) then
        return false, "Este código já foi utilizado."
    end

    table.insert(data.RedeemedCodes, code)
    data.Coins = math.min(Config.MaxCoins, data.Coins + reward)
    syncCoins(player, data)
    DataService.Save(player)
    return true, string.format("Código resgatado: +%d moedas.", reward)
end

-- Advances the KO mission and pays it once each time the goal is reached.
function Progression.RecordKO(player)
    local data = DataService.Get(player)
    if not data then
        return
    end

    data.MissionKOs += 1
    if data.MissionKOs >= Config.MissionKOGoal then
        data.MissionKOs -= Config.MissionKOGoal
        data.Coins = math.min(Config.MaxCoins, data.Coins + Config.MissionReward)
        syncCoins(player, data)
        task.spawn(DataService.Save, player)
        return Config.MissionReward, data.MissionKOs
    end
    return 0, data.MissionKOs
end

-- Updates the global OrderedDataStore using the server-owned KO total.
function Progression.UpdateGlobalKOs(player, totalKOs)
    local success, err = pcall(function()
        rankingStore:SetAsync(tostring(player.UserId), math.max(0, math.floor(totalKOs)))
    end)
    if not success then
        warn("[ProgressionService] Global KO update failed:", player.UserId, err)
    end
end

-- Fetches the global top ten and returns display-ready rows.
function Progression.GetGlobalTop()
    local success, pages = pcall(function()
        return rankingStore:GetSortedAsync(false, 10)
    end)
    if not success then
        warn("[ProgressionService] Global ranking read failed:", pages)
        return {}
    end

    local rows = {}
    for _, entry in ipairs(pages:GetCurrentPage()) do
        local userId = tonumber(entry.key)
        local name = "Jogador"
        if userId then
            if not nameCache[userId] then
                local nameSuccess, username = pcall(Players.GetNameFromUserIdAsync, Players, userId)
                if nameSuccess then
                    nameCache[userId] = username
                end
            end
            name = nameCache[userId] or name
        end
        table.insert(rows, { Name = name, KOs = entry.value })
    end
    return rows
end

-- Creates and refreshes the world leaderboard without blocking combat.
function Progression.StartWorldBoard()
    local board = workspace:FindFirstChild("EclipseGlobalLeaderboard")
    if not board then
        board = Instance.new("Part")
        board.Name = "EclipseGlobalLeaderboard"
        board.Anchored = true
        board.Size = Vector3.new(18, 12, 1)
        board.Position = Vector3.new(0, 11, -108)
        board.Color = Color3.fromRGB(18, 24, 44)
        board.Material = Enum.Material.Slate
        board.Parent = workspace

        local surface = Instance.new("SurfaceGui")
        surface.Name = "RankingSurface"
        surface.Face = Enum.NormalId.Front
        surface.CanvasSize = Vector2.new(900, 600)
        surface.Parent = board

        local label = Instance.new("TextLabel")
        label.Name = "Entries"
        label.Size = UDim2.fromScale(1, 1)
        label.BackgroundTransparency = 1
        label.TextColor3 = Color3.fromRGB(225, 235, 255)
        label.TextStrokeTransparency = 0.6
        label.Font = Enum.Font.GothamBold
        label.TextSize = 34
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.TextYAlignment = Enum.TextYAlignment.Top
        label.Parent = surface
    end

    task.spawn(function()
        while board.Parent do
            local rows = Progression.GetGlobalTop()
            local lines = { "ECLIPSE • TOP 10 GLOBAL" }
            for index, row in ipairs(rows) do
                table.insert(lines, string.format("%d. %s — %d KOs", index, row.Name, row.KOs))
            end
            local surface = board:FindFirstChild("RankingSurface")
            local label = surface and surface:FindFirstChild("Entries")
            if label then
                label.Text = table.concat(lines, "\n")
            end
            task.wait(Config.GlobalRankingRefresh)
        end
    end)
end

return Progression
