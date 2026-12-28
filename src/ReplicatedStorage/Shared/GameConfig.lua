local Config = {}

Config.DataStoreName = "EclipseArena_PlayerData_v1"
Config.DataVersion = 2
Config.StartCoins = 250
Config.MaxCoins = 2000000
Config.MaxCombo = 4
Config.ComboReset = 1.05
Config.M1Cooldown = 0.29
Config.DashCooldown = 2.4
Config.EvasionMax = 100
Config.EvasionRegenPerHit = 12
Config.EvasionRegenPerSecond = 7
Config.EvasionCancelCost = 35
Config.FrontDashDamage = 10
Config.FrontDashCooldown = 5
Config.BlockDamageMultiplier = 0.18
Config.ParryWindow = 0.28
Config.BlockMaxDuration = 3
Config.BlockBreakCooldown = 2
Config.CharacterSwitchCooldown = 10
Config.CharacterCombatLockout = 5
Config.SpawnSafeRadius = 14
Config.AwakeningThreshold = 100
Config.UltimateCooldown = 90
Config.UltimateDuration = 6
Config.SpecialCooldown = 18
Config.HealthRegenDelay = 7
Config.HealthRegenPerSecond = 3
Config.SprintSpeed = 24
Config.WalkSpeed = 16
Config.RemoteRate = 16
Config.RemoteWindow = 2
Config.RoundDuration = 180
Config.IntermissionDuration = 12
Config.KingZoneRadius = 24
Config.KingPointReward = 200
Config.DailyRewardBase = 100
Config.DailyRewardStep = 50
Config.DailyRewardMaxStreak = 7
Config.MissionKOGoal = 10
Config.MissionReward = 300
Config.GlobalRankingRefresh = 60
Config.Gamepasses = {
    DoubleCoins = { Id = 2134604792, Price = 149, DisplayName = "2x Moedas por KO" },
    VIP = { Id = 2134255878, Price = 299, DisplayName = "VIP • Aura, título e bônus" },
    FastAwakening = { Id = 2134273675, Price = 199, DisplayName = "Despertar Rápido" },
}

Config.Characters = {
    Kael = {
        DisplayName = "Kael Vórtice",
        Role = "Mobilidade • pressão",
        Accent = Color3.fromRGB(65, 220, 225),
        M1Damage = 5,
        Special = { Name = "Ruptura do Vendaval", Damage = 24, Radius = 17 },
        Ultimate = { Name = "Olho do Eclipse", Damage = 38, Radius = 32, Color = Color3.fromRGB(65, 220, 225) },
        Skills = {
            { Name = "Corte de Brisa", Damage = 15, Range = 13, Cooldown = 6, Shape = "Box", Size = Vector3.new(9, 6, 12), Knockback = 42 },
            { Name = "Passo Ciclone", Damage = 12, Range = 15, Cooldown = 9, Shape = "Radius", Radius = 11, Knockback = 54 },
            { Name = "Lança de Ar", Damage = 20, Range = 58, Cooldown = 11, Shape = "Projectile", Knockback = 38 },
            { Name = "Vórtice Ascendente", Damage = 24, Range = 14, Cooldown = 16, Shape = "Radius", Radius = 13, Knockback = 65 },
        },
        Awakening = { Name = "Olho da Tempestade", Duration = 18, DamageMultiplier = 1.3 },
    },
    Mira = {
        DisplayName = "Mira Solaris",
        Role = "Equilíbrio • suporte",
        Accent = Color3.fromRGB(255, 195, 75),
        M1Damage = 4,
        Special = { Name = "Nova Radiante", Damage = 22, Radius = 19 },
        Ultimate = { Name = "Coroa do Eclipse", Damage = 34, Radius = 30, Color = Color3.fromRGB(255, 195, 75) },
        Skills = {
            { Name = "Raio Âmbar", Damage = 18, Range = 62, Cooldown = 7, Shape = "Projectile", Knockback = 28 },
            { Name = "Halo Solar", Damage = 13, Range = 13, Cooldown = 10, Shape = "Radius", Radius = 12, Knockback = 34 },
            { Name = "Pulso Restaurador", Damage = 0, Range = 0, Cooldown = 14, Shape = "Heal", Heal = 26 },
            { Name = "Chuva de Centelhas", Damage = 23, Range = 18, Cooldown = 17, Shape = "Radius", Radius = 15, Knockback = 48 },
        },
        Awakening = { Name = "Aurora Viva", Duration = 18, DamageMultiplier = 1.28 },
    },
    Rook = {
        DisplayName = "Rook Gravital",
        Role = "Força • controle",
        Accent = Color3.fromRGB(185, 115, 255),
        M1Damage = 7,
        Special = { Name = "Impacto Gravitacional", Damage = 30, Radius = 15 },
        Ultimate = { Name = "Singularidade Final", Damage = 42, Radius = 27, Color = Color3.fromRGB(185, 115, 255) },
        Skills = {
            { Name = "Punho de Basalto", Damage = 21, Range = 12, Cooldown = 7, Shape = "Box", Size = Vector3.new(10, 7, 11), Knockback = 55 },
            { Name = "Poço de Massa", Damage = 16, Range = 18, Cooldown = 11, Shape = "Radius", Radius = 13, Knockback = 28 },
            { Name = "Salto Sísmico", Damage = 19, Range = 16, Cooldown = 13, Shape = "Radius", Radius = 12, Knockback = 62 },
            { Name = "Colapso", Damage = 28, Range = 14, Cooldown = 18, Shape = "Box", Size = Vector3.new(16, 9, 15), Knockback = 76 },
        },
        Awakening = { Name = "Núcleo Absoluto", Duration = 18, DamageMultiplier = 1.35 },
    },
    Sable = {
        DisplayName = "Sable Umbra",
        Role = "Sombras • teleporte",
        Accent = Color3.fromRGB(105, 88, 225),
        M1Damage = 5,
        Special = { Name = "Véu da Meia-Noite", Damage = 23, Radius = 16 },
        Ultimate = { Name = "Eclipse das Mil Sombras", Damage = 36, Radius = 29, Color = Color3.fromRGB(78, 57, 190) },
        Skills = {
            { Name = "Agulha Umbral", Damage = 16, Range = 48, Cooldown = 7, Shape = "Projectile", Knockback = 30 },
            { Name = "Passo das Sombras", Damage = 18, Range = 18, Cooldown = 10, Shape = "TeleportStrike", Knockback = 42 },
            { Name = "Manto Noturno", Damage = 17, Range = 16, Cooldown = 13, Shape = "Radius", Radius = 13, Knockback = 38 },
            { Name = "Prisão Penumbral", Damage = 22, Range = 15, Cooldown = 17, Shape = "Box", Size = Vector3.new(13, 8, 14), Knockback = 52 },
        },
        Awakening = { Name = "Soberania Umbral", Duration = 18, DamageMultiplier = 1.3 },
    },
}

Config.Cosmetics = {
    Titles = {
        { Id = "Rookie", Name = "Novato", Cost = 0, Color = Color3.fromRGB(210, 210, 210) },
        { Id = "Tempest", Name = "Tempestade", Cost = 500, Color = Color3.fromRGB(80, 190, 255) },
        { Id = "Solar", Name = "Radiante", Cost = 900, Color = Color3.fromRGB(255, 190, 70) },
        { Id = "Singularity", Name = "Singularidade", Cost = 1400, Color = Color3.fromRGB(180, 110, 255) },
    },
}

return Config
