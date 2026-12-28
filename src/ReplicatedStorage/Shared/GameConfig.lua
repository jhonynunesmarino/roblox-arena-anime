-- Shared gameplay, roster, cosmetic, and monetization configuration.
local Config = {
}
Config.DataStoreName = "EclipseArena_PlayerData_v1"
Config.DataVersion = 3
Config.StartCoins = 250
Config.VendingSodaCost = 35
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
Config.UltimateCooldown = 120
Config.UltimateDuration = 10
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
    DoubleCoins = {
        Id = 2134604792,
        Price = 149,
        DisplayName = "2x Moedas por KO"
    },
    VIP = {
        Id = 2134255878,
        Price = 299,
        DisplayName = "VIP • Aura, título e bônus"
    },
    FastAwakening = {
        Id = 2134273675,
        Price = 199,
        DisplayName = "Despertar Rápido"
    },
}
Config.Characters = {
    -- Arquétipo: controle espacial.
    Renjiro= {
        DisplayName="Renjiro, o Olho do Eclipse",
        Title="Olho do Eclipse",
        Description="Manipula atração azul e repulsão vermelha; domina o espaço próximo.",
        Role="Controle •     barreira",
        Costume="Regente",
        Accent=Color3.fromRGB(72,155,255),
        M1Damage=5,
        Special= {
            Name="Órbita     Dupla",
            Damage=19,
            Radius=17
        },
        Ultimate= {
            Name="Olho do Eclipse Eterno",
            Damage=36,
            Radius=27,
            Color=Color3.fromRGB(85,145,255)
        },
        Skills= {
            {
                Name="Ímã Azul",
                Damage=13,
                Range=18,
                Cooldown=7,
                Shape="Pull",
                Radius=18,
                Knockback=22
            },
            {
                Name="Pulso Rubro",
                Damage=18,
                Range=16,
                Cooldown=9,
                Shape="Repel",
                Color=Color3.fromRGB(240,70,82),
                Radius=16,
                Knockback=66
            },
            {
                Name="Barreira Breve",
                Damage=0,
                Range=0,
                Cooldown=15,
                Shape="Barrier",
                Duration=2.5
            },
            {
                Name="Órbita Convergente",
                Damage=24,
                Range=17,
                Cooldown=17,
                Shape="DelayedRadius",
                Radius=17,
                Delay=.8,
                Knockback=48
            }
        },
        Awakening= {
            Name="Visão do Horizonte Partido",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: sombras e precisão.
    Kurogane= {
        DisplayName="Kurogane, Rei das Mil Sombras",
        Title="Rei das Mil Sombras",
        Description="Cortes umbrais silenciosos e deslocamentos entre sombras.",
        Role="Precisão • sombras",
        Costume="Umbral",
        Accent=Color3.fromRGB(112,91,205),
        M1Damage=5,
        Special= {
            Name="Lâmina Sem Lua",
            Damage=23,
            Radius=16
        },
        Ultimate= {
            Name="Eclipse das Mil Sombras",
            Damage=36,
            Radius=29,
            Color=Color3.fromRGB(78,57,190)
        },
        Skills= {
            {
                Name="Corte Invisível",
                Damage=17,
                Range=19,
                Cooldown=6,
                Shape="Box",
                Size=Vector3.new(8,7,20),
                Knockback=30
            },
            {
                Name="Passo da Penumbra",
                Damage=18,
                Range=18,
                Cooldown=10,
                Shape="TeleportStrike",
                Knockback=42
            },
            {
                Name="Lâminas em Leque",
                Damage=19,
                Range=48,
                Cooldown=12,
                Shape="Projectile",
                Knockback=34
            },
            {
                Name="Círculo de Silêncio",
                Damage=25,
                Range=16,
                Cooldown=17,
                Shape="Radius",
                Radius=15,
                Knockback=45
            }
        },
        Awakening= {
            Name="Soberania das Sombras",
            Duration=18,
            DamageMultiplier=1.3
        }
    },
    -- Arquétipo: combate corpo a corpo.
    Takeshi= {
        DisplayName="Takeshi, Punho Negro",
        Title="Punho Negro",
        Description="Lutador de curta distância que acumula impactos e os detona em sequência.",
        Role="Corpo a corpo • impacto",
        Costume="Punho",
        Accent=Color3.fromRGB(48,54,68),
        M1Damage=8,
        Special= {
            Name="Contagem de Impactos",
            Damage=25,
            Radius=13
        },
        Ultimate= {
            Name="Ringue do Eclipse Partido",
            Damage=40,
            Radius=24,
            Color=Color3.fromRGB(65,75,95)
        },
        Skills= {
            {
                Name="Gancho de Ônix",
                Damage=22,
                Range=12,
                Cooldown=6,
                Shape="Box",
                Size=Vector3.new(9,7,12),
                Knockback=44
            },
            {
                Name="Passo Demolidor",
                Damage=17,
                Range=13,
                Cooldown=9,
                Shape="Box",
                Size=Vector3.new(11,7,13),
                Knockback=58
            },
            {
                Name="Marca de Impacto",
                Damage=12,
                Range=14,
                Cooldown=12,
                Shape="DelayedRadius",
                Radius=14,
                Delay=1.15,
                Knockback=54
            },
            {
                Name="Sequência Ruptora",
                Damage=28,
                Range=15,
                Cooldown=17,
                Shape="Radius",
                Radius=13,
                Knockback=68
            }
        },
        Awakening= {
            Name="Pulso do Punho Negro",
            Duration=18,
            DamageMultiplier=1.32
        }
    },
    -- Arquétipo: invocação.
    Shikuro= {
        DisplayName="Shikuro, o Invocador",
        Title="Invocador",
        Description="Convoca lobo e corvo de sombra que perseguem e pressionam inimigos.",
        Role="Invocação • pressão",
        Costume="Invocador",
        Accent=Color3.fromRGB(85,130,115),
        M1Damage=5,
        Special= {
            Name="Matilha do Breu",
            Damage=21,
            Radius=18
        },
        Ultimate= {
            Name="Jardim das Sombras     Vivas",
            Damage=34,
            Radius=27,
            Color=Color3.fromRGB(65,125,110)
        },
        Skills= {
            {
                Name="Lobo de Fuligem",
                Damage=15,
                Range=18,
                Cooldown=10,
                Shape="Summon",
                Creature="Wolf",
                Knockback=35
            },
            {
                Name="Corvo Noturno",
                Damage=13,
                Range=25,
                Cooldown=11,
                Shape="Summon",
                Creature="Crow",
                Knockback=30
            },
            {
                Name="Garras Emergentes",
                Damage=18,
                Range=14,
                Cooldown=12,
                Shape="Radius",
                Radius=13,
                Knockback=40
            },
            {
                Name="Enxame de Sombras",
                Damage=25,
                Range=18,
                Cooldown=18,
                Shape="DelayedRadius",
                Radius=16,
                Delay=.65,
                Knockback=48
            }
        },
        Awakening= {
            Name="Cortejo das Criaturas",
            Duration=18,
            DamageMultiplier=1.27
        }
    },
    -- Arquétipo: projéteis e armadilhas.
    Aiko= {
        DisplayName="Aiko, Martelo Lunar",
        Title="Martelo Lunar",
        Description="Arremessa pregos de energia e detona marcas à distância.",
        Role="Projétil • armadilha",
        Costume="Forjadora",
        Accent=Color3.fromRGB(225,125,180),
        M1Damage=5,
        Special= {
            Name="Chuva de Pregos Lunares",
            Damage=22,
            Radius=19
        },
        Ultimate= {
            Name="Forja da Lua Quebrada",
            Damage=37,
            Radius=26,
            Color=Color3.fromRGB(230,125,
            185)
        },
        Skills= {
            {
                Name="Prego Lunar",
                Damage=17,
                Range=58,
                Cooldown=7,
                Shape="Projectile",
                Knockback=30
            },
            {
                Name="Martelo Crescente",
                Damage=21,
                Range=13,
                Cooldown=9,
                Shape="Box",
                Size=Vector3.new(10,8,13),
                Knockback=55
            },
            {
                Name="Marca Explosiva",
                Damage=13,
                Range=52,
                Cooldown=12,
                Shape="DelayedProjectile",
                Delay=.9,
                Knockback=42
            },
            {
                Name="Constelação de Estilhaços",
                Damage=25,
                Range=18,
                Cooldown=17,
                Shape="DelayedRadius",
                Radius=17,
                Delay=.7,
                Knockback=48
            }
        },
        Awakening= {
            Name="Lua em Brasa",
            Duration=18,
            DamageMultiplier=1.29
        }
    },
    -- Arquétipo: mobilidade e vento.
    Kaito= {
        DisplayName="Kaito Vórtice",
        Title="Vórtice",
        Description="Especialista em vento, aceleração e deslocamentos explosivos.",
        Role="Mobilidade • vento",
        Costume="Vento",
        Accent=Color3.fromRGB(65,220,225),
        M1Damage=5,
        Special= {
            Name="Ruptura do Vendaval",
            Damage=24,
            Radius=17
        },
        Ultimate= {
            Name="Olho do Furacão Eclipse",
            Damage=38,
            Radius=32,
            Color=Color3.fromRGB(65,220,225)
        },
        Skills= {
            {
                Name="Corte de Brisa",
                Damage=15,
                Range=13,
                Cooldown=6,
                Shape="Box",
                Size=Vector3.new(9,6,12),
                Knockback=42
            },
            {
                Name="Passo Ciclone",
                Damage=12,
                Range=15,
                Cooldown=9,
                Shape="Radius",
                Radius=11,
                Knockback=54
            },
            {
                Name="Lança de Ar",
                Damage=20,
                Range=58,
                Cooldown=11,
                Shape="Projectile",
                Knockback=38
            },
            {
                Name="Vórtice Ascendente",
                Damage=24,
                Range=14,
                Cooldown=16,
                Shape="Radius",
                Radius=13,
                Knockback=65
            }
        },
        Awakening= {
            Name="Olho da Tempestade",
            Duration=18,
            DamageMultiplier=1.3
        }
    },
    -- Arquétipo: luz e suporte.
    Mira= {
        DisplayName="Mira Solaris",
        Title="Solaris",
        Description="Canaliza luz solar para pressionar inimigos e restaurar a própria energia vital.",
        Role="Luz • suporte",
        Costume="Solar",
        Accent=Color3.fromRGB(255,195,75),
        M1Damage=4,
        Special= {
            Name="Nova Radiante",
            Damage=19,
            Radius=18,
            Heal=12
        },
        Ultimate= {
            Name="Aurora do Eclipse",
            Damage=34,
            Radius=30,
            Color=Color3.fromRGB(255,195,
            75)
        },
        Skills= {
            {
                Name="Raio Âmbar",
                Damage=18,
                Range=62,
                Cooldown=7,
                Shape="Projectile",
                Knockback=28
            },
            {
                Name="Halo Solar",
                Damage=13,
                Range=13,
                Cooldown=10,
                Shape="Radius",
                Radius=12,
                Knockback=34
            },
            {
                Name="Pulso Restaurador",
                Damage=0,
                Range=0,
                Cooldown=14,
                Shape="Heal",
                Heal=26
            },
            {
                Name="Chuva de Centelhas",
                Damage=23,
                Range=18,
                Cooldown=17,
                Shape="Radius",
                Radius=15,
                Knockback=48
            }
        },
        Awakening= {
            Name="Aurora Viva",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: gravidade e força.
    Rook= {
        DisplayName="Rook Gravital",
        Title="Gravital",
        Description="Manipula massa e gravidade para prender, erguer e esmagar oponentes.",
        Role="Força • gravidade",
        Costume="Gravital",
        Accent=Color3.fromRGB(185,115,255),
        M1Damage=7,
        Special= {
            Name="Impacto Gravitacional",
            Damage=30,
            Radius=15
        },
        Ultimate= {
            Name="Núcleo do Eclipse Colapsado",
            Damage=42,
            Radius=27,
            Color=Color3.fromRGB(185,115,255)
        },
        Skills= {
            {
                Name="Punho de Basalto",
                Damage=21,
                Range=12,
                Cooldown=7,
                Shape="Box",
                Size=Vector3.new(10,7,11),
                Knockback=55
            },
            {
                Name="Poço de Massa",
                Damage=16,
                Range=18,
                Cooldown=11,
                Shape="Pull",
                Radius=13,
                Knockback=24
            },
            {
                Name="Salto Sísmico",
                Damage=19,
                Range=16,
                Cooldown=13,
                Shape="Radius",
                Radius=12,
                Knockback=62
            },
            {
                Name="Colapso",
                Damage=28,
                Range=14,
                Cooldown=18,
                Shape="Box",
                Size=Vector3.new(16,9,15),
                Knockback=76
            }
        },
        Awakening= {
            Name="Núcleo Absoluto",
            Duration=18,
            DamageMultiplier=1.35
        }
    },
    -- Arquétipo: comandos vocais.
    Renzo= {
        DisplayName="Renzo, a Voz do Eclipse",
        Title="Voz do Eclipse",
        Description="Comandos sonoros empurram,     interrompem e paralisam; forçar a voz cobra um preço.",
        Role="Controle •     voz",
        Costume="Voz",
        Accent=Color3.fromRGB(90,205,220),
        M1Damage=5,
        Special= {
            Name="Ordem:     Recuar",
            Damage=18,
            Radius=17
        },
        Ultimate= {
            Name="Cântico do Eclipse Silente",
            Damage=35,
            Radius=26,
            Color=Color3.fromRGB(90,205,220)
        },
        Skills= {
            {
                Name="Eco: Afastar",
                Damage=15,
                Range=18,
                Cooldown=7,
                Shape="VoiceCommand",
                Command="Push",
                Radius=17,
                Knockback=58
            },
            {
                Name="Eco: Silêncio",
                Damage=9,
                Range=15,
                Cooldown=12,
                Shape="VoiceCommand",
                Command="Freeze",
                Radius=14,
                Knockback=0
            },
            {
                Name="Vibração Cortante",
                Damage=18,
                Range=48,
                Cooldown=10,
                Shape="Projectile",
                Knockback=35
            },
            {
                Name="Última Palavra",
                Damage=24,
                Range=17,
                Cooldown=17,
                Shape="DelayedRadius",
                Radius=16,
                Delay=.75,
                Knockback=48
            }
        },
        Awakening= {
            Name="Voz do Vazio",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: tanque e resistência.
    Goro= {
        DisplayName="Goro, o Golem Gentil",
        Title="Golem Gentil",
        Description="Colosso de pedra macia e pelúcia; golpes lentos, fortes e resistentes.",
        Role="Tanque • impacto",
        Costume="Golem",
        Accent=Color3.fromRGB(190,165,130),
        M1Damage=8,
        Special= {
            Name="Abraço Sísmico",
            Damage=27,
            Radius=14
        },
        Ultimate= {
            Name="Coração de Pedra Estelar",
            Damage=39,
            Radius=27,
            Color=Color3.fromRGB(190,165,130)
        },
        Skills= {
            {
                Name="Punho de Granito",
                Damage=22,
                Range=13,
                Cooldown=7,
                Shape="Box",
                Size=Vector3.new(11,9,13),
                Knockback=50
            },
            {
                Name="Passo do Colosso",
                Damage=19,
                Range=16,
                Cooldown=11,
                Shape="Radius",
                Radius=13,
                Knockback=58
            },
            {
                Name="Muralha Acolhedora",
                Damage=0,
                Range=0,
                Cooldown=16,
                Shape="Barrier",
                Duration=3.2
            },
            {
                Name="Núcleo em Fúria",
                Damage=28,
                Range=15,
                Cooldown=18,
                Shape="DelayedRadius",
                Radius=15,
                Delay=1,
                Knockback=62
            }
        },
        Awakening= {
            Name="Núcleo Furioso",
            Duration=18,
            DamageMultiplier=1.34
        }
    },
    -- Arquétipo: arsenal versátil.
    Yuna= {
        DisplayName="Yuna Lâminas",
        Title="Mestra das Três Armas",
        Description="Alterna lança, katana e bastão para mudar alcance, ritmo e impacto.",
        Role="Armas • versátil",
        Costume="Arsenal",
        Accent=Color3.fromRGB(235,110,125),
        M1Damage=6,
        Special= {
            Name="Dança das Três Armas",
            Damage=24,
            Radius=16
        },
        Ultimate= {
            Name="Arsenal do Eclipse Carmesim",
            Damage=38,
            Radius=27,
            Color=Color3.fromRGB(235,110,125)
        },
        Skills= {
            {
                Name="Lança: Linha Longa",
                Damage=18,
                Range=17,
                Cooldown=7,
                Shape="WeaponStyle",
                Weapon="Lança",
                Knockback=42
            },
            {
                Name="Katana: Corte Rápido",
                Damage=19,
                Range=12,
                Cooldown=8,
                Shape="WeaponStyle",
                Weapon="Katana",
                Knockback=48
            },
            {
                Name="Bastão: Varredura",
                Damage=17,
                Range=14,
                Cooldown=10,
                Shape="WeaponStyle",
                Weapon="Bastão",
                Knockback=56
            },
            {
                Name="Troca de Arsenal",
                Damage=24,
                Range=15,
                Cooldown=17,
                Shape="WeaponStyle",
                Weapon="Arsenal",
                Knockback=54
            }
        },
        Awakening= {
            Name="Mestra do Arsenal",
            Duration=18,
            DamageMultiplier=1.29
        }
    },
    -- Arquétipo: sustento e projéteis.
    Daichi= {
        DisplayName="Daichi Sangue Eclipse",
        Title="Sangue Eclipse",
        Description="Projéteis e lâminas rubras; desperta uma regeneração lenta e constante.",
        Role="Projétil • sustento",
        Costume="Sanguíneo",
        Accent=Color3.fromRGB(205,55,80),
        M1Damage=5,
        Special= {
            Name="Maré Rubra",
            Damage=23,
            Radius=18
        },
        Ultimate= {
            Name="Mar Vermelho do Eclipse",
            Damage=37,
            Radius=28,
            Color=Color3.fromRGB(205,55,80)
        },
        Skills= {
            {
                Name="Agulhas Carmesins",
                Damage=17,
                Range=58,
                Cooldown=7,
                Shape="Projectile",
                Knockback=30
            },
            {
                Name="Lâmina Hemática",
                Damage=20,
                Range=13,
                Cooldown=9,
                Shape="Box",
                Size=Vector3.new(9,7,14),
                Knockback=44
            },
            {
                Name="Estilhaço Rubro",
                Damage=19,
                Range=52,
                Cooldown=12,
                Shape="DelayedProjectile",
                Delay=.6,
                Knockback=38
            },
            {
                Name="Crescente de Sangue",
                Damage=25,
                Range=16,
                Cooldown=17,
                Shape="Radius",
                Radius=14,
                Knockback=48
            }
        },
        Awakening= {
            Name="Pulso Hemático",
            Duration=18,
            DamageMultiplier=1.27,
            HealPerSecond=2
        }
    },
    -- Arquétipo: caos e mobilidade.
    Sora= {
        DisplayName="Sora Comediante",
        Title="Caos Cômico",
        Description="Truques imprevisíveis e controlados: salto curto, balão explosivo ou troca de lugar.",
        Role="Caos • mobilidade",
        Costume="Comediante",
        Accent=Color3.fromRGB(255,190,80),
        M1Damage=5,
        Special= {
            Name="Piada de Impacto",
            Damage=20,
            Radius=17
        },
        Ultimate= {
            Name="Festival do Eclipse Absurdo",
            Damage=36,
            Radius=28,
            Color=Color3.fromRGB(255,190,80)
        },
        Skills= {
            {
                Name="Pegadinha Relâmpago",
                Damage=17,
                Range=16,
                Cooldown=9,
                Shape="Chaos",
                Mode="Random",
                Knockback=44
            },
            {
                Name="Balão Surpresa",
                Damage=19,
                Range=42,
                Cooldown=11,
                Shape="DelayedProjectile",
                Delay=.8,
                Knockback=36
            },
            {
                Name="Troca de Cena",
                Damage=14,
                Range=18,
                Cooldown=13,
                Shape="Chaos",
                Mode="Swap",
                Knockback=32
            },
            {
                Name="Final de Comédia",
                Damage=24,
                Range=17,
                Cooldown=18,
                Shape="Chaos",
                Mode="Burst",
                Knockback=52
            }
        },
        Awakening= {
            Name="Riso Fora do Roteiro",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: crítico e sorte.
    Kenta= {
        DisplayName="Kenta Apostador",
        Title="Mão da Sorte",
        Description="Aposta em críticos dourados; seu Eclipse Total transforma a rodada em jackpot.",
        Role="Sorte • crítico",
        Costume="Apostador",
        Accent=Color3.fromRGB(245,195,65),
        M1Damage=5,
        Special= {
            Name="Roleta Dourada",
            Damage=22,
            Radius=16,
            CriticalChance=.45
        },
        Ultimate= {
            Name="Jackpot do Eclipse Dourado",
            Damage=40,
            Radius=27,
            Color=Color3.fromRGB(245,195,65),
            Jackpot=true
        },
        Skills= {
            {
                Name="Ficha da Sorte",
                Damage=17,
                Range=50,
                Cooldown=7,
                Shape="Gamble",
                CriticalChance=.28,
                Knockback=32
            },
            {
                Name="Cartas Marcadas",
                Damage=18,
                Range=13,
                Cooldown=9,
                Shape="Gamble",
                CriticalChance=.32,
                Knockback=42
            },
            {
                Name="Dado de Ouro",
                Damage=12,
                Range=16,
                Cooldown=12,
                Shape="Gamble",
                CriticalChance=.5,
                Knockback=54
            },
            {
                Name="Tudo ou Nada",
                Damage=25,
                Range=16,
                Cooldown=18,
                Shape="Gamble",
                CriticalChance=.35,
                Knockback=58
            }
        },
        Awakening= {
            Name="Sorte Impossível",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: zonas e estratégia.
    Hina= {
        DisplayName="Hina Regras",
        Title="Árbitra do Eclipse",
        Description="Cria zonas de julgamento: quem inicia ataques dentro delas paga uma penalidade.",
        Role="Zona •     estratégia",
        Costume="Árbitra",
        Accent=Color3.fromRGB(120,185,245),
        M1Damage=4,
        Special= {
            Name="Advertência     Formal",
            Damage=15,
            Radius=16
        },
        Ultimate= {
            Name="Tribunal da Última     Regra",
            Damage=32,
            Radius=27,
            Color=Color3.fromRGB(120,185,245),
            RuleDomain=true
        },
        Skills= {
            {
                Name="Círculo de Conduta",
                Damage=0,
                Range=0,
                Cooldown=13,
                Shape="RuleZone",
                Radius=18,
                Duration=7,
                Knockback=0
            },
            {
                Name="Cláusula de Recuo",
                Damage=16,
                Range=14,
                Cooldown=8,
                Shape="Box",
                Size=Vector3.new(9,7,13),
                Knockback=42
            },
            {
                Name="Ordem de Paralisação",
                Damage=11,
                Range=16,
                Cooldown=12,
                Shape="VoiceCommand",
                Command="Freeze",
                Radius=13,
                Knockback=0
            },
            {
                Name="Sentença",
                Damage=24,
                Range=17,
                Cooldown=18,
                Shape="DelayedRadius",
                Radius=15,
                Delay=.9,
                Knockback=46
            }
        },
        Awakening= {
            Name="Autoridade Absoluta",
            Duration=18,
            DamageMultiplier=1.26
        }
    },
    -- Arquétipo: fogo e área.
    Ryuji= {
        DisplayName="Magoro Vulcão",
        Title="Coração Vulcânico",
        Description="Fogo e lava em erupções crescentes; encerra o combate com um meteoro ígneo.",
        Role="Fogo • área",
        Costume="Vulcão",
        Accent=Color3.fromRGB(245,105,55),
        M1Damage=6,
        Special= {
            Name="Coluna Magmática",
            Damage=25,
            Radius=17
        },
        Ultimate= {
            Name="Meteoro do Eclipse Ígneo",
            Damage=40,
            Radius=30,
            Color=Color3.fromRGB(245,105,55)
        },
        Skills= {
            {
                Name="Jato de Brasa",
                Damage=17,
                Range=48,
                Cooldown=7,
                Shape="Projectile",
                Knockback=34
            },
            {
                Name="Fissura de Lava",
                Damage=19,
                Range=16,
                Cooldown=10,
                Shape="LavaPool",
                Radius=13,
                Duration=3,
                TickDamage=4,
                Knockback=38
            },
            {
                Name="Erupção",
                Damage=22,
                Range=16,
                Cooldown=13,
                Shape="DelayedRadius",
                Radius=16,
                Delay=.8,
                Knockback=54
            },
            {
                Name="Chuva de Magma",
                Damage=26,
                Range=18,
                Cooldown=18,
                Shape="LavaPool",
                Radius=16,
                Duration=3.5,
                TickDamage=5,
                Knockback=48
            }
        },
        Awakening= {
            Name="Manto do Vulcão",
            Duration=18,
            DamageMultiplier=1.3
        }
    },
    -- Arquétipo: controle de gelo.
    Yuki= {
        DisplayName="Yuki Gelo Eterno",
        Title="Guardião da Geada",
        Description="Controla gelo, congela áreas e ergue paredes defensivas de curta duração.",
        Role="Controle • gelo",
        Costume="Geada",
        Accent=Color3.fromRGB(125,220,255),
        M1Damage=5,
        Special= {
            Name="Coroa de Neve",
            Damage=20,
            Radius=18
        },
        Ultimate= {
            Name="Glaciar do Eclipse Imóvel",
            Damage=36,
            Radius=28,
            Color=Color3.fromRGB(125,220,255)
        },
        Skills= {
            {
                Name="Lança de Geada",
                Damage=17,
                Range=48,
                Cooldown=7,
                Shape="Projectile",
                Knockback=32
            },
            {
                Name="Parede Boreal",
                Damage=8,
                Range=12,
                Cooldown=13,
                Shape="IceWall",
                Duration=4.5,
                Radius=12,
                Knockback=18
            },
            {
                Name="Congelamento de Área",
                Damage=15,
                Range=16,
                Cooldown=14,
                Shape="FreezeField",
                Radius=14,
                Duration=1.15,
                Knockback=0
            },
            {
                Name="Estilhaço Glacial",
                Damage=24,
                Range=16,
                Cooldown=18,
                Shape="DelayedRadius",
                Radius=15,
                Delay=.8,
                Knockback=46
            }
        },
        Awakening= {
            Name="Inverno Sem Fim",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: raízes e drenagem.
    Flora= {
        DisplayName="Flora Eclipse Verde",
        Title="Jardineira do Vazio",
        Description="Raízes prendem adversários e flores drenam energia em pulsos controlados.",
        Role="Armadilha •     drenagem",
        Costume="Botânica",
        Accent=Color3.fromRGB(95,210,125),
        M1Damage=5,
        Special= {
            Name="Flor do Crepúsculo",
            Damage=22,
            Radius=17
        },
        Ultimate= {
            Name="Jardim Verde do Eclipse",
            Damage=38,
            Radius=28,
            Color=Color3.fromRGB(95,210,125)
        },
        Skills= {
            {
                Name="Raízes Rasteiras",
                Damage=16,
                Range=17,
                Cooldown=9,
                Shape="RootSnare",
                Radius=15,
                Duration=1.25,
                Knockback=0
            },
            {
                Name="Espinho Veloz",
                Damage=18,
                Range=48,
                Cooldown=7,
                Shape="Projectile",
                Knockback=34
            },
            {
                Name="Flor Drenante",
                Damage=14,
                Range=16,
                Cooldown=13,
                Shape="DrainBloom",
                Radius=14,
                Duration=3,
                Heal=7,
                Knockback=0
            },
            {
                Name="Cipó Ascendente",
                Damage=24,
                Range=16,
                Cooldown=18,
                Shape="Radius",
                Radius=15,
                Knockback=50
            }
        },
        Awakening= {
            Name="Floração Sombria",
            Duration=18,
            DamageMultiplier=1.27
        }
    },
    -- Arquétipo: velocidade elétrica.
    Raiden= {
        DisplayName="Raiden Relâmpago",
        Title="Condutor da Tempestade",
        Description="Dashes elétricos em zigue-zague e descargas que atingem uma área marcada.",
        Role="Velocidade • elétrico",
        Costume="Condutor",
        Accent=Color3.fromRGB(255,225,85),
        M1Damage=5,
        Special= {
            Name="Pulso de Trovão",
            Damage=22,
            Radius=17
        },
        Ultimate= {
            Name="Céu Partido do Eclipse",
            Damage=39,
            Radius=29,
            Color=Color3.fromRGB(255,225,85)
        },
        Skills= {
            {
                Name="Zigue-Zague Voltaico",
                Damage=17,
                Range=19,
                Cooldown=8,
                Shape="ElectricDash",
                Knockback=42
            },
            {
                Name="Arco Condutor",
                Damage=18,
                Range=45,
                Cooldown=9,
                Shape="Projectile",
                Knockback=35
            },
            {
                Name="Queda do Raio",
                Damage=23,
                Range=17,
                Cooldown=13,
                Shape="LightningStrike",
                Radius=13,
                Delay=.65,
                Knockback=52
            },
            {
                Name="Passo de Centelha",
                Damage=21,
                Range=15,
                Cooldown=17,
                Shape="ElectricDash",
                Knockback=55
            }
        },
        Awakening= {
            Name="Circuito Celeste",
            Duration=18,
            DamageMultiplier=1.29
        }
    },
    -- Arquétipo: ritmo e interrupção.
    Kenji= {
        DisplayName="Kenji Quadros",
        Title="Ritmo em Quadros",
        Description="Ataques ritmados encadeiam instantes de congelamento sem travar o combate indefinidamente.",
        Role="Ritmo • interrupção",
        Costume="Quadros",
        Accent=Color3.fromRGB(185,160,255),
        M1Damage=5,
        Special= {
            Name="Sequência de 24 Quadros",
            Damage=22,
            Radius=16
        },
        Ultimate= {
            Name="Animação do Eclipse Infinito",
            Damage=37,
            Radius=27,
            Color=Color3.fromRGB(185,160,255)
        },
        Skills= {
            {
                Name="Corte em Quatro Quadros",
                Damage=17,
                Range=13,
                Cooldown=7,
                Shape="FrameStrike",
                Frames=4,
                Knockback=34
            },
            {
                Name="Ritmo Suspenso",
                Damage=18,
                Range=15,
                Cooldown=10,
                Shape="FrameStrike",
                Frames=3,
                Knockback=38
            },
            {
                Name="Passo Intercalado",
                Damage=15,
                Range=16,
                Cooldown=12,
                Shape="ElectricDash",
                Knockback=36
            },
            {
                Name="Fecho de Sequência",
                Damage=25,
                Range=15,
                Cooldown=18,
                Shape="FrameStrike",
                Frames=5,
                Knockback=48
            }
        },
        Awakening= {
            Name="Cadência Perfeita",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: precisão e quebra de defesa.
    Nara= {
        DisplayName="Nara Ponto Fraco",
        Title="Leitora de Fissuras",
        Description="Marca a abertura de um alvo; o próximo golpe quebra a defesa e causa dano extra.",
        Role="Precisão • quebra-defesa",
        Costume="Fissura",
        Accent=Color3.fromRGB(255,135,105),
        M1Damage=5,
        Special= {
            Name="Ruptura Cirúrgica",
            Damage=24,
            Radius=15
        },
        Ultimate= {
            Name="Anatomia do Eclipse",
            Damage=38,
            Radius=27,
            Color=Color3.fromRGB(255,135,105)
        },
        Skills= {
            {
                Name="Leitura de Abertura",
                Damage=5,
                Range=42,
                Cooldown=9,
                Shape="WeakPointMark",
                Duration=6,
                Knockback=0
            },
            {
                Name="Estocada na Fissura",
                Damage=23,
                Range=15,
                Cooldown=9,
                Shape="WeakPointStrike",
                Knockback=45
            },
            {
                Name="Quebra de Guarda",
                Damage=18,
                Range=13,
                Cooldown=12,
                Shape="GuardBreak",
                Knockback=40
            },
            {
                Name="Ponto de Ruptura",
                Damage=27,
                Range=16,
                Cooldown=18,
                Shape="WeakPointStrike",
                Knockback=52
            }
        },
        Awakening= {
            Name="Visão da Falha",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: invocação mecânica.
    Momo= {
        DisplayName="Momo Marionete",
        Title="Mecânica de Combate",
        Description="Comanda uma marionete-robô que acompanha a piloto e pressiona o alvo por tempo limitado.",
        Role="Dupla • pressão",
        Costume="Engenheira",
        Accent=Color3.fromRGB(245,145,205),
        M1Damage=5,
        Special= {
            Name="Sincronia de Aço",
            Damage=22,
            Radius=17
        },
        Ultimate= {
            Name="Parada Mecânica do Eclipse",
            Damage=38,
            Radius=28,
            Color=Color3.fromRGB(245,145,205)
        },
        Skills= {
            {
                Name="Marionete: Investida",
                Damage=18,
                Range=18,
                Cooldown=12,
                Shape="Puppet",
                Duration=8,
                Knockback=36
            },
            {
                Name="Comando: Rajada",
                Damage=17,
                Range=42,
                Cooldown=9,
                Shape="PuppetShot",
                Knockback=32
            },
            {
                Name="Braço Articulado",
                Damage=19,
                Range=14,
                Cooldown=10,
                Shape="Box",
                Size=Vector3.new(10,7,14),
                Knockback=44
            },
            {
                Name="Protocolo de Dupla",
                Damage=24,
                Range=18,
                Cooldown=18,
                Shape="Puppet",
                Duration=9,
                Knockback=48
            }
        },
        Awakening= {
            Name="Sincronia Autônoma",
            Duration=18,
            DamageMultiplier=1.27
        }
    },
    -- Arquétipo: precisão de longo alcance.
    Saki= {
        DisplayName="Saki Olho de Águia",
        Title="Atiradora do Horizonte",
        Description="Dispara energia a longa distância; o tiro carregado atravessa alvos     alinhados.",
        Role="Atiradora •     alcance",
        Costume="Águia",
        Accent=Color3.fromRGB(120,205,235),
        M1Damage=4,
        Special= {
            Name="Rajada do Horizonte",
            Damage=23,
            Radius=17
        },
        Ultimate= {
            Name="Linha Longa do Eclipse",
            Damage=40,
            Radius=30,
            Color=Color3.fromRGB(120,205,235)
        },
        Skills= {
            {
                Name="Disparo de Precisão",
                Damage=17,
                Range=95,
                Cooldown=7,
                Shape="PiercingShot",
                Knockback=28
            },
            {
                Name="Marca de Mira",
                Damage=8,
                Range=90,
                Cooldown=10,
                Shape="WeakPointMark",
                Duration=5,
                Knockback=0
            },
            {
                Name="Tiro Carregado",
                Damage=25,
                Range=110,
                Cooldown=15,
                Shape="PiercingShot",
                Charged=true,
                Knockback=42
            },
            {
                Name="Chuva de Vetores",
                Damage=22,
                Range=85,
                Cooldown=18,
                Shape="Projectile",
                Knockback=45
            }
        },
        Awakening= {
            Name="Foco do Horizonte",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
    -- Arquétipo: água e controle.
    KaitoMare= {
        DisplayName="Umito, Condutor das Marés",
        Title="Condutor das Marés",
        Description="Ondas de água empurram adversários e redemoinhos os mantêm presos por instantes.",
        Role="Água • controle",
        Costume="Maré",
        Accent=Color3.fromRGB(65,175,225),
        M1Damage=5,
        Special= {
            Name="Maré de Retorno",
            Damage=22,
            Radius=18
        },
        Ultimate= {
            Name="Oceano Noturno do Eclipse",
            Damage=39,
            Radius=29,
            Color=Color3.fromRGB(65,175,225)
        },
        Skills= {
            {
                Name="Onda de Recuo",
                Damage=17,
                Range=18,
                Cooldown=8,
                Shape="WaterWave",
                Radius=16,
                Knockback=62
            },
            {
                Name="Jato de Maré",
                Damage=18,
                Range=55,
                Cooldown=9,
                Shape="Projectile",
                Knockback=34
            },
            {
                Name="Redemoinho Cativo",
                Damage=14,
                Range=18,
                Cooldown=14,
                Shape="Whirlpool",
                Radius=15,
                Duration=2.5,
                Knockback=0
            },
            {
                Name="Ruptura Oceânica",
                Damage=25,
                Range=17,
                Cooldown=18,
                Shape="WaterWave",
                Radius=17,
                Knockback=58
            }
        },
        Awakening= {
            Name="Maré Absoluta",
            Duration=18,
            DamageMultiplier=1.28
        }
    },
}
Config.Cosmetics = {
    Titles = {
        {
            Id = "Rookie",
            Name = "Novato",
            Cost = 0,
            Color = Color3.fromRGB(210, 210, 210)
        },
        {
            Id = "Tempest",
            Name = "Tempestade",
            Cost = 500,
            Color = Color3.fromRGB(80, 190, 255)
        },
        {
            Id = "Solar",
            Name = "Radiante",
            Cost = 900,
            Color = Color3.fromRGB(255, 190, 70)
        },
        {
            Id = "Singularity",
            Name = "Singularidade",
            Cost = 1400,
            Color = Color3.fromRGB(180, 110, 255)
        },
        {
            Id = "ShadowKing",
            Name = "Rei das Sombras",
            Cost = 0,
            RequiredKOs = 25,
            Color = Color3.fromRGB(125, 105, 185)
        },
        {
            Id = "EclipseEye",
            Name = "Olho do Eclipse",
            Cost = 0,
            RequiredKOs = 75,
            Color = Color3.fromRGB(90, 205, 220)
        },
        {
            Id = "NightSovereign",
            Name = "Soberano Noturno",
            Cost = 0,
            RequiredKOs = 150,
            Color = Color3.fromRGB(225, 125,
            90)
        },
        {
            Id = "Starfall",
            Name = "Queda Estelar",
            Cost = 0,
            RequiredKOs = 300,
            Color = Color3.fromRGB(255, 215, 110)
        },
    },
}
return Config
