# Eclipse Arena — Roblox (Rojo)

Arena PvP original com oito lutadores do universo Eclipse. Personagens, habilidades, domínios, mapa e efeitos são originais.

## Importar e publicar
1. Instale Roblox Studio e Rojo.
2. Na pasta do projeto, execute `rojo serve` e conecte o plugin Rojo em `localhost:34872`.
3. Sincronize `default.project.json`; o servidor gera a arena e a placa global.
4. Teste em **Test → Start** com vários jogadores, celular e gamepad.
5. Publique pelo Studio. Para DataStore no Studio, habilite API Services somente em universo de teste.

## Controles
- PC: clique esquerdo M1; Q dash; F block/parry; 1–4 skills; R especial; G despertar; T Ultimate; Shift ou duplo W corre; Alt alterna shift-lock; B abre a loja.\n- Mobile: toque nos botões de M1, dash, block, skills, especial, despertar e Ultimate; use LOJA para abrir a loja.\n- Gamepad: R2 M1; X dash; L2 block; A/B e D-pad cima/baixo skills; Y despertar; RB especial; D-pad esquerdo Ultimate.
- Touch: skills em coluna à esquerda; M1, dash, block, especial, despertar e Ultimate em duas colunas à direita, acima da área padrão do pulo; loja no topo direito.
- Gamepad: R2 M1; X dash; L2 block; A/B e D-pad cima/baixo skills; Y despertar; RB especial; D-pad esquerdo Ultimate.

## Sistemas
- Modos alternados por rodada: FFA e Rei do Eclipse. Na zona central, permanecer dentro soma pontos por segundo; o líder aparece na HUD e o vencedor recebe 200 moedas validadas no servidor.\n- Impactos usam sons padrão Roblox em volume moderado, números flutuantes de dano e screen shake local; o número visual vem do evento de dano calculado no servidor.\n- Combate FFA com combo M1 de quatro golpes e finalizadores knockback/uppercut/downslam conforme o estado aéreo, block/parry, dash direcional, cancelamento de ragdoll com barra de evasão, quatro skills por personagem, especial e Ultimate.
- Despertar reforça as quatro skills durante sua duração; o Ultimate exige barra cheia novamente e tem cooldown longo.
- Arena original expandida com piso radial, símbolo central do eclipse, cristais por zona, plataformas, arquibancadas, placas, iluminação de entardecer cósmico e área de treino com bonecos regenerativos.
- Kael, Mira, Rook e Sable recebem aura, highlight e ornamento original colorido aplicado no servidor; Sable usa teleporte curto e técnicas umbrais. Regeneração de HP começa após sair do combate.
- DataStore sanitizado com migração defensiva, até três tentativas com espera progressiva, moedas, KOs, mortes, títulos, missão, códigos, recompensa diária e tutorial; salva ao sair, periodicamente e no BindToClose. OrderedDataStore usa retry e throttle por jogador.
- Recompensa diária crescente, resgatável a cada 24 horas; sequência cresce até sete dias.
- Missão repetível de 10 KOs, com recompensa em moedas calculada no servidor.
- Código de resgate inicial `ECLIPSE100`, uma utilização por jogador.
- Ranking global Top 10 via OrderedDataStore, exibido na placa do mapa e na HUD.
- Gamepasses ativos: DoubleCoins (149 Robux, ID 2134604792), VIP (299 Robux, ID 2134255878) e FastAwakening (199 Robux, ID 2134273675). A loja abre `PromptGamePassPurchase`; propriedade é confirmada no servidor com `UserOwnsGamePassAsync`, `pcall` e cache.
- DoubleCoins concede 2x moedas por KO; VIP concede título/aura e 1.5x moedas; FastAwakening concede 1.5x carga por dano. Bônus de moedas acumulam quando o jogador possui mais de um passe.
- HUD com safe insets, skills nomeadas e barras de cooldown, painel de lutador que fecha após a escolha, botões touch e suporte básico a gamepad.
- Tutorial inicial curto, marcado como visto no perfil.

## Configuração de gamepasses
Os IDs e preços informados foram preenchidos em `src/ReplicatedStorage/Shared/GameConfig.lua`. A loja exibe os preços e abre o prompt oficial do Roblox. O servidor confirma a propriedade com `UserOwnsGamePassAsync`, `pcall` e cache; nunca aceita posse enviada pelo cliente.

## Segurança e validação
O cliente envia somente intenção de ação, slot, ID de personagem ou código. O servidor aplica rate limit global, valida tipos/campos antes do roteamento e usa rate limit adicional no combate. Dano, cooldowns, moeda, missão, resgate e posse de passes são calculados/confirmados no servidor. O servidor monitora deslocamentos impossíveis; dash e teleporte verificam linha de visão, limites e piso da arena. Pontuação do Rei exige jogador vivo dentro do volume da zona; empate não concede prêmio. O anti-exploit é uma camada de validação, não um anti-cheat completo.

Antes da abertura pública, teste DataStore/OrderedDataStore com API Services habilitado, permissões de publicação, Game Passes reais, multiplayer com latência, rigs R6/R15 e interfaces em vários tamanhos de tela. Nenhum teste Roblox Studio foi executado pelo pipeline GitHub.


## Lote 5 — Estação Eclipse
- Arena reconstruída como praça/estação urbana diurna com concreto claro, faixas táteis, trilhos, trem, pilares brancos, vitrines, lojas originais, bancos, pôsteres e área de treino integrada.
- Props destrutíveis são controlados pelo servidor, com limite global de seis peças por segundo, física limitada, limpeza e regeneração após 30 segundos.
- HUD em pill superior, missão separada, placar recolhível, HP/Eclipse central inferior, quatro skills e controles circulares touch. O layout pode ser arrastado, bloqueado e redefinido durante a sessão.
- Título sobre o personagem foi reduzido; ornamento preso ao rosto removido e substituído por paleta corporal por lutador.
- Limitação: Roblox LocalScripts não têm acesso a armazenamento local persistente arbitrário; posições personalizadas dos botões permanecem durante a sessão, mas não são garantidas entre sessões.


## Lote 6 — Eclipse City
- Mapa expandido em distritos conectados: Estação Eclipse, Avenida Neon, Cruzamento Central (zona do Rei do Eclipse), Becos/Ruelas, Telhados de parkour e Parque/Praça.
- Cidade original montada por código; prédios próximos usam fachadas SurfaceGui com grade de janelas e skyline distante usa caixas LOD simples.
- StreamingEnabled configurado no projeto Rojo (raio mínimo 128 / alvo 512 studs).
- Praça segura de spawn com NPCs decorativos e placas de tutorial, missão e ranking; pontos de treino no parque além da estação.
- Energia Eclipse aparece em fendas decorativas com partículas de baixa taxa; iluminação muda para clima azul/entardecer.
- HUD mantém o layout do Lote 5 e exibe uma bússola de distrito.
- Zona do Rei movida para o Cruzamento Central; empate não concede prêmio. O servidor aceita deslocamento dentro do novo retângulo da cidade.
- Props destrutíveis adicionais usam o mesmo limite de seis peças por segundo e regeneração de 30 segundos.
- A contagem exata de BaseParts é calculada no servidor no boot e registrada em Output e no atributo GeneratedPartCount do modelo EclipseArena. O número depende da versão executada no Roblox Studio.
- O Humanoid padrão do Roblox não aplica dano de queda por si só; não foi adicionado dano de queda customizado.
- Áudio ambiente urbano dedicado não foi adicionado, pois não há asset padrão garantido para um loop urbano; sons de impacto existentes permanecem.


## Lote 7 — Elenco original de oito lutadores
- **Renjiro, o Olho do Eclipse:** atração azul, repulsão rubra, barreira defensiva e domínio Olho do Eclipse Eterno.
- **Kurogane, Rei das Mil Sombras:** cortes umbrais e teleporte; evolução do antigo Sable; domínio Eclipse das Mil Sombras.
- **Takeshi, Punho Negro:** combate corpo a corpo e detonação de impacto atrasado; domínio Ringue do Eclipse Partido.
- **Shikuro, o Invocador:** invoca lobo e corvo de sombra que perseguem e atacam inimigos; domínio Jardim das Sombras Vivas.
- **Aiko, Martelo Lunar:** projéteis de pregos de energia e explosões temporizadas; domínio Forja da Lua Quebrada.
- **Kaito Vórtice:** evolução do antigo Kael, com vento e mobilidade; domínio Olho do Furacão Eclipse.
- **Mira Solaris:** luz solar e cura; domínio Aurora do Eclipse.
- **Rook Gravital:** controle de gravidade e massa; domínio Núcleo do Eclipse Colapsado.
- Cada kit tem quatro skills, especial, despertar, Eclipse Total, cor, aura e traje gerado por código. A tela de seleção apresenta cards em grade com título, função, descrição e nome do domínio.
- Migração de dados: seleções antigas Kael são convertidas para Kaito; Sable para Kurogane. Moedas, KOs, títulos e progresso permanecem no perfil.
- Novos tipos de skill processados no servidor: atração, repulsão, barreira com mitigação temporária, explosão atrasada, projétil temporizado e invocações temporárias. A troca de personagem continua validada no servidor e bloqueada durante combate.
- O elenco não utiliza personagens, nomes, técnicas, domínios ou assets de franquias existentes.
- Pendência: balanceamento definitivo requer testes PvP com jogadores reais, incluindo dano, cooldowns, alcance e comportamento das invocações em latência.


## Elenco completo — 16 lutadores originais (Lote 8)
- **Renjiro, a Voz do Eclipse:** comandos sonoros de empurrão e silêncio; uso repetido cobra dano de garganta. Eclipse Total: Cântico do Eclipse Silente.
- **Goro, o Golem Gentil:** tanque de pedra macia, punhos pesados e núcleo furioso. Eclipse Total: Coração de Pedra Estelar.
- **Yuna Lâminas:** alterna lança, katana e bastão em ataques de alcance e impacto diferentes. Eclipse Total: Arsenal do Eclipse Carmesim.
- **Daichi Sangue Eclipse:** projéteis e lâminas rubras, com cura gradual durante o despertar. Eclipse Total: Mar Vermelho do Eclipse.
- **Sora Comediante:** efeitos caóticos controlados, teleporte curto, explosão e troca de posição. Eclipse Total: Festival do Eclipse Absurdo.
- **Kenta Apostador:** críticos dourados probabilísticos e jackpot com bônus no domínio. Eclipse Total: Jackpot do Eclipse Dourado.
- **Hina Regras:** zona de conduta que penaliza quem ataca dentro dela; domínio de tribunal original. Eclipse Total: Tribunal da Última Regra.
- **Ryuji Vulcão:** projéteis ígneos, poças de lava com dano periódico e erupções. Eclipse Total: Meteoro do Eclipse Ígneo.
- A tela de seleção agora exibe os 16 cards em grade rolável, com nome, título, função, descrição, cor e Eclipse Total.
- Todos os oito novos kits têm quatro skills, especial, despertar, Eclipse Total, cor/aura e traje gerado por código. Os tipos novos de habilidade são executados pelo servidor.
- Regras de balanceamento: cooldowns de 7–18s nas skills, dano base em faixa comparável, crítico aleatório limitado e penalidade vocal/zonas com duração finita; valores ainda precisam de validação em partidas reais.
- Pendências: testar o elenco completo em Roblox Studio/multiplayer, ajustar hitboxes e tempos em latência real, validar colisões das poças e trocas de posição, e refinar silhuetas/roupas com assets artísticos se desejado.

- **Renzo, a Voz do Eclipse:** comandos vocais de empurrão e paralisia com custo de garganta; Eclipse Total Cântico do Eclipse Silente.
- **Elenco total:** Renjiro, Kurogane, Takeshi, Shikuro, Aiko, Kaito, Mira, Rook, Renzo, Goro, Yuna, Daichi, Sora, Kenta, Hina e Ryuji.


## Elenco completo — 24 lutadores originais (Lote 9)
- **Yuki Gelo Eterno:** geada, paredes de gelo e congelamento breve de área. Eclipse Total: Glaciar do Eclipse Imóvel.
- **Flora Eclipse Verde:** raízes de contenção e flores que drenam energia e recuperam parte da vida. Eclipse Total: Jardim Verde do Eclipse.
- **Raiden Relâmpago:** deslocamento elétrico em zigue-zague e queda de raio. Eclipse Total: Céu Partido do Eclipse.
- **Kenji Quadros:** golpes ritmados com interrupções muito curtas a cada segundo acerto. Eclipse Total: Animação do Eclipse Infinito.
- **Nara Ponto Fraco:** marca um adversário; o golpe seguinte amplifica dano e quebra bloqueio. Eclipse Total: Anatomia do Eclipse.
- **Momo Marionete:** constrói uma marionete mecânica temporária que persegue e ataca o alvo. Eclipse Total: Parada Mecânica do Eclipse.
- **Saki Olho de Águia:** tiros de longo alcance; disparo carregado atravessa uma linha de alvos. Eclipse Total: Linha Longa do Eclipse.
- **Kaito Maré:** ondas de repulsão e redemoinho de contenção temporária. Eclipse Total: Oceano Noturno do Eclipse.
- A seleção agora contém 24 cards em grade rolável e campo de busca por nome, título, função ou descrição.
- Os novos lutadores têm quatro skills, especial, despertar, Eclipse Total, cores e acessórios visuais gerados por código. Mecânicas novas são processadas no servidor.
- Balanceamento inicial usa cooldowns de 7–18s, controles breves e dano por pulso reduzido. Ajuste final depende de teste PvP, ping e hitboxes.


## Lote 10 — Polimento visual e Eclipse Total cinematográfico
- Cidade retrabalhada com prédios baixos/médios em amarelo, verde-menta, roxo, rosa e azul pastel; fachadas suaves, janelas simples e letreiros sem neon exagerado.
- Iluminação diurna clara, atmosfera suave e nuvens claras. Ruas em asfalto escuro com linhas brancas, faixas de pedestres reforçadas, calçadas claras e postes pretos.
- Praça central com árvore gigante decorada e caixas de presente destrutíveis. Lojas com balcão, mesas e cadeiras visíveis no interior.
- Golpes agora exibem flash de impacto, partículas coloridas, rachaduras temporárias no chão e dano a trechos de rua/objetos destrutíveis.
- Knockback e ragdoll receberam reforço moderado para o impacto de battlegrounds.
- Eclipse Total agora cria arenas temáticas procedurais por arquétipo/domínio, com cut-in original em GUI, nome do domínio, barra verde de duração, teleporte server-authoritative de jogadores próximos e retorno às posições salvas na cidade ao encerrar.
- As arenas incluem temas próprios para os 24 domínios: vazio, sombras, ringue, invocação, forja, vórtice, solar, gravidade, voz, pedra, arsenal, sangue, festival, jackpot, tribunal, vulcão, gelo, flora, tempestade, quadros, precisão, máquina, águia e maré.
- Durante o domínio, o dono aplica pulsos leves e contínuos aos adversários participantes. Um domínio por servidor é permitido por vez para evitar arenas sobrepostas; cooldown global por jogador foi ampliado para 120 segundos e duração para 10 segundos.
- A câmera recebe zoom e tremor curto durante o cut-in. Todos os efeitos são originais e construídos com GUI/peças/partículas do Roblox; não foram adicionados assets de anime.
- Pendências: validar no Roblox Studio em servidor com vários jogadores, desempenho móvel, colisões, sincronização de câmera, balanceamento dos pulsos e aparência final dos 24 domínios.
