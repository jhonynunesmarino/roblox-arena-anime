local Config = {}

Config.DataStoreName = "EclipseArena_PlayerData_v1"
Config.DataVersion = 1
Config.StartCoins = 250
Config.MaxCoins = 2000000
Config.MaxCombo = 4
Config.ComboReset = 1.15
Config.M1Cooldown = 0.32
Config.DashCooldown = 2.0
Config.BlockDamageMultiplier = 0.22
Config.AwakeningThreshold = 100
Config.RemoteRate = 12
Config.RemoteWindow = 2

Config.Characters = {
    Kael = {
        DisplayName = "Kael Vórtice", M1Damage = 5,
        Skills = {
            {Name="Corte de Brisa", Damage=16, Range=13, Cooldown=6, Shape="Box", Size=Vector3.new(8,6,12), Knockback=42},
            {Name="Passo Ciclone", Damage=12, Range=15, Cooldown=9, Shape="Radius", Radius=10, Knockback=55},
            {Name="Lança de Ar", Damage=22, Range=55, Cooldown=12, Shape="Projectile", Knockback=38},
            {Name="Vórtice Ascendente", Damage=25, Range=14, Cooldown=16, Shape="Radius", Radius=12, Knockback=68},
        },
        Awakening = {Name="Olho da Tempestade", Duration=18, DamageMultiplier=1.35}
    },
    Mira = {
        DisplayName = "Mira Solaris", M1Damage = 4,
        Skills = {
            {Name="Raio Âmbar", Damage=18, Range=60, Cooldown=7, Shape="Projectile", Knockback=28},
            {Name="Halo Solar", Damage=14, Range=13, Cooldown=10, Shape="Radius", Radius=11, Knockback=35},
            {Name="Pulso Restaurador", Damage=0, Range=0, Cooldown=14, Shape="Heal", Heal=28},
            {Name="Chuva de Centelhas", Damage=24, Range=18, Cooldown=17, Shape="Radius", Radius=15, Knockback=48},
        },
        Awakening = {Name="Aurora Viva", Duration=18, DamageMultiplier=1.3}
    },
    Rook = {
        DisplayName = "Rook Gravital", M1Damage = 7,
        Skills = {
            {Name="Punho de Basalto", Damage=22, Range=12, Cooldown=7, Shape="Box", Size=Vector3.new(9,7,10), Knockback=58},
            {Name="Poço de Massa", Damage=17, Range=18, Cooldown=11, Shape="Radius", Radius=13, Knockback=25},
            {Name="Salto Sísmico", Damage=20, Range=16, Cooldown=13, Shape="Radius", Radius=12, Knockback=64},
            {Name="Colapso", Damage=30, Range=14, Cooldown=18, Shape="Box", Size=Vector3.new(15,9,14), Knockback=78},
        },
        Awakening = {Name="Núcleo Absoluto", Duration=18, DamageMultiplier=1.4}
    }
}

Config.Cosmetics = {Titles = {
    {Id="Rookie", Name="Novato", Cost=0, Color=Color3.fromRGB(210,210,210)},
    {Id="Tempest", Name="Tempestade", Cost=500, Color=Color3.fromRGB(80,190,255)},
    {Id="Solar", Name="Radiante", Cost=900, Color=Color3.fromRGB(255,190,70)},
    {Id="Singularity", Name="Singularidade", Cost=1400, Color=Color3.fromRGB(180,110,255)}
}}
return Config
