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
 Renjiro={DisplayName="Renjiro, o Olho do Eclipse",Title="Olho do Eclipse",Description="Manipula atração azul e repulsão vermelha; domina o espaço próximo.",Role="Controle • barreira",Costume="Regente",Accent=Color3.fromRGB(72,155,255),M1Damage=5,Special={Name="Órbita Dupla",Damage=19,Radius=17},Ultimate={Name="Olho do Eclipse Eterno",Damage=36,Radius=27,Color=Color3.fromRGB(85,145,255)},Skills={
 {Name="Ímã Azul",Damage=13,Range=18,Cooldown=7,Shape="Pull",Radius=18,Knockback=22},{Name="Pulso Rubro",Damage=18,Range=16,Cooldown=9,Shape="Repel",Color=Color3.fromRGB(240,70,82),Radius=16,Knockback=66},{Name="Barreira Breve",Damage=0,Range=0,Cooldown=15,Shape="Barrier",Duration=2.5},{Name="Órbita Convergente",Damage=24,Range=17,Cooldown=17,Shape="DelayedRadius",Radius=17,Delay=.8,Knockback=48}},Awakening={Name="Visão do Horizonte Partido",Duration=18,DamageMultiplier=1.28}},
 Kurogane={DisplayName="Kurogane, Rei das Mil Sombras",Title="Rei das Mil Sombras",Description="Cortes umbrais silenciosos e deslocamentos entre sombras.",Role="Precisão • sombras",Costume="Umbral",Accent=Color3.fromRGB(112,91,205),M1Damage=5,Special={Name="Lâmina Sem Lua",Damage=23,Radius=16},Ultimate={Name="Eclipse das Mil Sombras",Damage=36,Radius=29,Color=Color3.fromRGB(78,57,190)},Skills={
 {Name="Corte Invisível",Damage=17,Range=19,Cooldown=6,Shape="Box",Size=Vector3.new(8,7,20),Knockback=30},{Name="Passo da Penumbra",Damage=18,Range=18,Cooldown=10,Shape="TeleportStrike",Knockback=42},{Name="Lâminas em Leque",Damage=19,Range=48,Cooldown=12,Shape="Projectile",Knockback=34},{Name="Círculo de Silêncio",Damage=25,Range=16,Cooldown=17,Shape="Radius",Radius=15,Knockback=45}},Awakening={Name="Soberania das Sombras",Duration=18,DamageMultiplier=1.3}},
 Takeshi={DisplayName="Takeshi, Punho Negro",Title="Punho Negro",Description="Lutador de curta distância que acumula impactos e os detona em sequência.",Role="Corpo a corpo • impacto",Costume="Punho",Accent=Color3.fromRGB(48,54,68),M1Damage=8,Special={Name="Contagem de Impactos",Damage=25,Radius=13},Ultimate={Name="Ringue do Eclipse Partido",Damage=40,Radius=24,Color=Color3.fromRGB(65,75,95)},Skills={
 {Name="Gancho de Ônix",Damage=22,Range=12,Cooldown=6,Shape="Box",Size=Vector3.new(9,7,12),Knockback=44},{Name="Passo Demolidor",Damage=17,Range=13,Cooldown=9,Shape="Box",Size=Vector3.new(11,7,13),Knockback=58},{Name="Marca de Impacto",Damage=12,Range=14,Cooldown=12,Shape="DelayedRadius",Radius=14,Delay=1.15,Knockback=54},{Name="Sequência Ruptora",Damage=28,Range=15,Cooldown=17,Shape="Radius",Radius=13,Knockback=68}},Awakening={Name="Pulso do Punho Negro",Duration=18,DamageMultiplier=1.32}},
 Shikuro={DisplayName="Shikuro, o Invocador",Title="Invocador",Description="Convoca lobo e corvo de sombra que perseguem e pressionam inimigos.",Role="Invocação • pressão",Costume="Invocador",Accent=Color3.fromRGB(85,130,115),M1Damage=5,Special={Name="Matilha do Breu",Damage=21,Radius=18},Ultimate={Name="Jardim das Sombras Vivas",Damage=34,Radius=27,Color=Color3.fromRGB(65,125,110)},Skills={
 {Name="Lobo de Fuligem",Damage=15,Range=18,Cooldown=10,Shape="Summon",Creature="Wolf",Knockback=35},{Name="Corvo Noturno",Damage=13,Range=25,Cooldown=11,Shape="Summon",Creature="Crow",Knockback=30},{Name="Garras Emergentes",Damage=18,Range=14,Cooldown=12,Shape="Radius",Radius=13,Knockback=40},{Name="Enxame de Sombras",Damage=25,Range=18,Cooldown=18,Shape="DelayedRadius",Radius=16,Delay=.65,Knockback=48}},Awakening={Name="Cortejo das Criaturas",Duration=18,DamageMultiplier=1.27}},
 Aiko={DisplayName="Aiko, Martelo Lunar",Title="Martelo Lunar",Description="Arremessa pregos de energia e detona marcas à distância.",Role="Projétil • armadilha",Costume="Forjadora",Accent=Color3.fromRGB(225,125,180),M1Damage=5,Special={Name="Chuva de Pregos Lunares",Damage=22,Radius=19},Ultimate={Name="Forja da Lua Quebrada",Damage=37,Radius=26,Color=Color3.fromRGB(230,125,185)},Skills={
 {Name="Prego Lunar",Damage=17,Range=58,Cooldown=7,Shape="Projectile",Knockback=30},{Name="Martelo Crescente",Damage=21,Range=13,Cooldown=9,Shape="Box",Size=Vector3.new(10,8,13),Knockback=55},{Name="Marca Explosiva",Damage=13,Range=52,Cooldown=12,Shape="DelayedProjectile",Delay=.9,Knockback=42},{Name="Constelação de Estilhaços",Damage=25,Range=18,Cooldown=17,Shape="DelayedRadius",Radius=17,Delay=.7,Knockback=48}},Awakening={Name="Lua em Brasa",Duration=18,DamageMultiplier=1.29}},
 Kaito={DisplayName="Kaito Vórtice",Title="Vórtice",Description="Especialista em vento, aceleração e deslocamentos explosivos.",Role="Mobilidade • vento",Costume="Vento",Accent=Color3.fromRGB(65,220,225),M1Damage=5,Special={Name="Ruptura do Vendaval",Damage=24,Radius=17},Ultimate={Name="Olho do Furacão Eclipse",Damage=38,Radius=32,Color=Color3.fromRGB(65,220,225)},Skills={
 {Name="Corte de Brisa",Damage=15,Range=13,Cooldown=6,Shape="Box",Size=Vector3.new(9,6,12),Knockback=42},{Name="Passo Ciclone",Damage=12,Range=15,Cooldown=9,Shape="Radius",Radius=11,Knockback=54},{Name="Lança de Ar",Damage=20,Range=58,Cooldown=11,Shape="Projectile",Knockback=38},{Name="Vórtice Ascendente",Damage=24,Range=14,Cooldown=16,Shape="Radius",Radius=13,Knockback=65}},Awakening={Name="Olho da Tempestade",Duration=18,DamageMultiplier=1.3}},
 Mira={DisplayName="Mira Solaris",Title="Solaris",Description="Canaliza luz solar para pressionar inimigos e restaurar a própria energia vital.",Role="Luz • suporte",Costume="Solar",Accent=Color3.fromRGB(255,195,75),M1Damage=4,Special={Name="Nova Radiante",Damage=19,Radius=18,Heal=12},Ultimate={Name="Aurora do Eclipse",Damage=34,Radius=30,Color=Color3.fromRGB(255,195,75)},Skills={
 {Name="Raio Âmbar",Damage=18,Range=62,Cooldown=7,Shape="Projectile",Knockback=28},{Name="Halo Solar",Damage=13,Range=13,Cooldown=10,Shape="Radius",Radius=12,Knockback=34},{Name="Pulso Restaurador",Damage=0,Range=0,Cooldown=14,Shape="Heal",Heal=26},{Name="Chuva de Centelhas",Damage=23,Range=18,Cooldown=17,Shape="Radius",Radius=15,Knockback=48}},Awakening={Name="Aurora Viva",Duration=18,DamageMultiplier=1.28}},
 Rook={DisplayName="Rook Gravital",Title="Gravital",Description="Manipula massa e gravidade para prender, erguer e esmagar oponentes.",Role="Força • gravidade",Costume="Gravital",Accent=Color3.fromRGB(185,115,255),M1Damage=7,Special={Name="Impacto Gravitacional",Damage=30,Radius=15},Ultimate={Name="Núcleo do Eclipse Colapsado",Damage=42,Radius=27,Color=Color3.fromRGB(185,115,255)},Skills={
 {Name="Punho de Basalto",Damage=21,Range=12,Cooldown=7,Shape="Box",Size=Vector3.new(10,7,11),Knockback=55},{Name="Poço de Massa",Damage=16,Range=18,Cooldown=11,Shape="Pull",Radius=13,Knockback=24},{Name="Salto Sísmico",Damage=19,Range=16,Cooldown=13,Shape="Radius",Radius=12,Knockback=62},{Name="Colapso",Damage=28,Range=14,Cooldown=18,Shape="Box",Size=Vector3.new(16,9,15),Knockback=76}},Awakening={Name="Núcleo Absoluto",Duration=18,DamageMultiplier=1.35}},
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
