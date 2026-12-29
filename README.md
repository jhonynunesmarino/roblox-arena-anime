# Eclipse Arena — Roblox (Rojo)

Arena PvP original do universo Eclipse, com 24 lutadores, 96 habilidades, 24 especiais, 24 despertares e 24 Eclipse Totais.
Personagens, técnicas, nomes, mapa e efeitos não copiam franquias existentes.

Estado do projeto: Lotes 1–16 publicados na main; o Lote 15 corrigiu a falha de sintaxe Luau e o Lote 16 densificou a cidade.

## Importar e publicar

1. Instale Roblox Studio e Rojo.
2. Execute `rojo serve` e conecte o plugin em `localhost:34872`.
3. Sincronize `default.project.json`; o servidor constrói a Estação Eclipse e os distritos da cidade.
4. Teste em **Test → Start** com vários jogadores, celular e gamepad.
5. Publique pelo Studio. Para DataStore no Studio, habilite API Services somente em universo de teste.

## Controles

- **PC:** clique esquerdo = M1; Q = dash; F = bloqueio/parry; 1–4 = habilidades; R = especial; G = despertar; T =
  Ultimate; Shift ou duplo W = correr; Alt = shift-lock; B = loja.
- **Mobile:** pill preta superior rolável com Personagens, Loja $, Configurações, Emotes, Ranking, Buscar lutador,
  Bloquear layout e Correr. HP/Eclipse finos no centro inferior; habilidades compactas em grade e M1/DEF/Q/R/G/T
  circulares à direita, acima da área de pulo. Menus de Coleção, Loja/Passes/Presentear e Configurações em abas.
- **Gamepad:** R2 = M1; X = dash; L2 = bloqueio; A = skill 1; B = skill 2; D-pad cima = skill 3; D-pad baixo =
  skill 4; RB (ButtonR1) = especial R; Y = despertar G; D-pad esquerdo = domínio T. Os quatro slots e o especial
  já são roteados para as ações validadas pelo servidor e não ocupam o botão de pulo.

## Cidade e HUD atuais

- **Estação Eclipse:** praça segura, plataforma, trilhos, trem, lojas, bancos, pôsteres e área de treino.
- **Avenida Neon:** edifícios urbanos, fachadas com janelas geradas por código e letreiros originais.
- **Cruzamento Central:** praça de batalha e zona do Rei do Eclipse.
- **Becos e Ruelas:** passagens estreitas, escadas de incêndio e objetos destrutíveis.
- **Telhados:** plataformas e passagens de parkour.
- **Parque e Praça:** árvores, bancos e bonecos de treino regenerativos.
- A cidade combina prédios pastel mais altos e próximos das avenidas, vitrines no nível da rua, janelas em fachadas duplas, árvores nas calçadas, faixas de pedestres, postes com luz e calçadas cinza-claro. StreamingEnabled fica desativado para manter o mapa procedural inteiro visível.
- A iluminação atual é diurna e suave. Fendas decorativas e efeitos de combate representam a Energia Eclipse.
- A HUD usa navegação em pill preta, HP/Eclipse compactos, quatro skills com cooldown e controles touch circulares. Ranking fica dentro do item Ranking; distrito, evasão, guarda e placar não ficam soltos na tela.

## Sistemas e segurança

- FFA e Rei do Eclipse, com pontuação server-side na zona central.
- Combate com combo M1, finalizadores, bloqueio/parry, dash, ragdoll, quatro habilidades por lutador, especial,
  despertar e Eclipse Total.
- DataStore com migração defensiva, tentativas com espera progressiva, moedas, KOs, mortes, títulos, missão,
  códigos, recompensa diária e tutorial.
- Missão repetível de 10 KOs, código inicial `ECLIPSE100`, recompensa diária e ranking global Top 10.
- Gamepasses DoubleCoins, VIP e FastAwakening. A loja abre o prompt oficial; o servidor confirma a posse.
- O cliente envia somente intenção de ação, slot, ID de personagem ou código por RemoteEvents.
- O servidor valida remotes, rate limits, posição, alcance e estado do personagem. Dano, cooldowns, moedas, missão,
  resgate e posse de passes são calculados ou confirmados no servidor.
- Objetos destrutíveis têm limite global de seis quebras por segundo, limpeza de peças e regeneração após 30
  segundos.
- O anti-exploit é uma camada de validação, não um anti-cheat completo.

## Validação pendente

Teste no Roblox Studio com multiplayer, latência, rigs R6/R15, celular e gamepad. Confirme
  DataStore/OrderedDataStore, gamepasses reais, streaming, física, hitboxes, arenas de Eclipse Total e interfaces
  em várias resoluções. O pipeline GitHub não executa uma sessão Roblox Studio.

## Lote 7 — Elenco original de oito lutadores
- **Renjiro, o Olho do Eclipse:** atração azul, repulsão rubra, barreira defensiva e domínio Olho do Eclipse
  Eterno.
- **Kurogane, Rei das Mil Sombras:** cortes umbrais e teleporte; evolução do antigo Sable; domínio Eclipse das Mil
  Sombras.
- **Takeshi, Punho Negro:** combate corpo a corpo e detonação de impacto atrasado; domínio Ringue do Eclipse
  Partido.
- **Shikuro, o Invocador:** invoca lobo e corvo de sombra que perseguem e atacam inimigos; domínio Jardim das
  Sombras Vivas.
- **Aiko, Martelo Lunar:** projéteis de pregos de energia e explosões temporizadas; domínio Forja da Lua Quebrada.
- **Kaito Vórtice:** evolução do antigo Kael, com vento e mobilidade; domínio Olho do Furacão Eclipse.
- **Mira Solaris:** luz solar e cura; domínio Aurora do Eclipse.
- **Rook Gravital:** controle de gravidade e massa; domínio Núcleo do Eclipse Colapsado.
- Cada kit tem quatro skills, especial, despertar, Eclipse Total, cor, aura e traje gerado por código. A tela de
  seleção apresenta cards em grade com título, função, descrição e nome do domínio.
- Migração de dados: seleções antigas Kael são convertidas para Kaito; Sable para Kurogane. Moedas, KOs, títulos e
  progresso permanecem no perfil.
- Novos tipos de skill processados no servidor: atração, repulsão, barreira com mitigação temporária, explosão
  atrasada, projétil temporizado e invocações temporárias. A troca de personagem continua validada no servidor e
  bloqueada durante combate.
- O elenco não utiliza personagens, nomes, técnicas, domínios ou assets de franquias existentes.
- Pendência: balanceamento definitivo requer testes PvP com jogadores reais, incluindo dano, cooldowns, alcance e
  comportamento das invocações em latência.


## Expansão intermediária do elenco — Lote 8 (16 lutadores naquele marco)
- **Renzo, a Voz do Eclipse:** comandos sonoros de empurrão e silêncio; uso repetido cobra dano de garganta.
  Eclipse Total: Cântico do Eclipse Silente.
- **Goro, o Golem Gentil:** tanque de pedra macia, punhos pesados e núcleo furioso. Eclipse Total: Coração de
  Pedra Estelar.
- **Yuna Lâminas:** alterna lança, katana e bastão em ataques de alcance e impacto diferentes. Eclipse Total:
  Arsenal do Eclipse Carmesim.
- **Daichi Sangue Eclipse:** projéteis e lâminas rubras, com cura gradual durante o despertar. Eclipse Total: Mar
  Vermelho do Eclipse.
- **Sora Comediante:** efeitos caóticos controlados, teleporte curto, explosão e troca de posição. Eclipse Total:
  Festival do Eclipse Absurdo.
- **Kenta Apostador:** críticos dourados probabilísticos e jackpot com bônus no domínio. Eclipse Total: Jackpot do
  Eclipse Dourado.
- **Hina Regras:** zona de conduta que penaliza quem ataca dentro dela; domínio de tribunal original. Eclipse
  Total: Tribunal da Última Regra.
- **Magoro Vulcão:** projéteis ígneos, poças de lava com dano periódico e erupções. Eclipse Total: Meteoro do
  Eclipse Ígneo.
- A tela de seleção agora exibe os 16 cards em grade rolável, com nome, título, função, descrição, cor e Eclipse
  Total.
- Todos os oito novos kits têm quatro skills, especial, despertar, Eclipse Total, cor/aura e traje gerado por
  código. Os tipos novos de habilidade são executados pelo servidor.
- Regras de balanceamento: cooldowns de 7–18s nas skills, dano base em faixa comparável, crítico aleatório limitado
  e penalidade vocal/zonas com duração finita; valores ainda precisam de validação em partidas reais.
- Pendências: testar o elenco completo em Roblox Studio/multiplayer, ajustar hitboxes e tempos em latência real,
  validar colisões das poças e trocas de posição, e refinar silhuetas/roupas com assets artísticos se desejado.

- **Renzo, a Voz do Eclipse:** comandos vocais de empurrão e paralisia com custo de garganta; Eclipse Total
  Cântico do Eclipse Silente.
- **Elenco no marco do Lote 8:** Renjiro, Kurogane, Takeshi, Shikuro, Aiko, Kaito, Mira, Rook, Renzo, Goro, Yuna, Daichi, Sora, Kenta, Hina e Magoro.


## Elenco atual — 24 lutadores originais (Lote 9)
- **Yuki Gelo Eterno:** geada, paredes de gelo e congelamento breve de área. Eclipse Total: Glaciar do Eclipse
  Imóvel.
- **Flora Eclipse Verde:** raízes de contenção e flores que drenam energia e recuperam parte da vida. Eclipse
  Total: Jardim Verde do Eclipse.
- **Raiden Relâmpago:** deslocamento elétrico em zigue-zague e queda de raio. Eclipse Total: Céu Partido do
  Eclipse.
- **Kenji Quadros:** golpes ritmados com interrupções muito curtas a cada segundo acerto. Eclipse Total: Animação
  do Eclipse Infinito.
- **Nara Ponto Fraco:** marca um adversário; o golpe seguinte amplifica dano e quebra bloqueio. Eclipse Total:
  Anatomia do Eclipse.
- **Momo Marionete:** constrói uma marionete mecânica temporária que persegue e ataca o alvo. Eclipse Total:
  Parada Mecânica do Eclipse.
- **Saki Olho de Águia:** tiros de longo alcance; disparo carregado atravessa uma linha de alvos. Eclipse Total:
  Linha Longa do Eclipse.
- **Umito, Condutor das Marés:** ondas de repulsão e redemoinho de contenção temporária. Eclipse Total: Oceano Noturno do Eclipse.
- A seleção agora contém 24 cards em grade rolável e campo de busca por nome, título, função ou descrição.
- Os novos lutadores têm quatro skills, especial, despertar, Eclipse Total, cores e acessórios visuais gerados por
  código. Mecânicas novas são processadas no servidor.
- Balanceamento inicial usa cooldowns de 7–18s, controles breves e dano por pulso reduzido. Ajuste final depende de
  teste PvP, ping e hitboxes.


## Lote 10 — Polimento visual e Eclipse Total cinematográfico
- Cidade retrabalhada com prédios baixos/médios em amarelo, verde-menta, roxo, rosa e azul pastel; fachadas suaves,
  janelas simples e letreiros sem neon exagerado.
- Iluminação diurna clara, atmosfera suave e nuvens claras. Ruas em asfalto escuro com linhas brancas, faixas de
  pedestres reforçadas, calçadas claras e postes pretos.
- Praça central com árvore gigante decorada e caixas de presente destrutíveis. Lojas com balcão, mesas e cadeiras
  visíveis no interior.
- Golpes agora exibem flash de impacto, partículas coloridas, rachaduras temporárias no chão e dano a trechos de
  rua/objetos destrutíveis.
- Knockback e ragdoll receberam reforço moderado para o impacto de battlegrounds.
- Eclipse Total agora cria arenas temáticas procedurais por arquétipo/domínio, com cut-in original em GUI, nome do
  domínio, barra verde de duração, teleporte server-authoritative de jogadores próximos e retorno às posições
  salvas na cidade ao encerrar.
- As arenas incluem temas próprios para os 24 domínios: vazio, sombras, ringue, invocação, forja, vórtice, solar,
  gravidade, voz, pedra, arsenal, sangue, festival, jackpot, tribunal, vulcão, gelo, flora, tempestade, quadros,
  precisão, máquina, águia e maré.
- Durante o domínio, o dono aplica pulsos leves e contínuos aos adversários participantes. Um domínio por servidor
  é permitido por vez para evitar arenas sobrepostas; cooldown global por jogador foi ampliado para 120 segundos e
  duração para 10 segundos.
- A câmera recebe zoom e tremor curto durante o cut-in. Todos os efeitos são originais e construídos com
  GUI/peças/partículas do Roblox; não foram adicionados assets de anime.
- Pendências: validar no Roblox Studio em servidor com vários jogadores, desempenho móvel, colisões, sincronização
  de câmera, balanceamento dos pulsos e aparência final dos 24 domínios.


## Lote 11 — menus completos e coleção Eclipse
- Barra superior preta original com acesso a personagens/busca, loja, configurações, coleção/emotes, ranking,
  bloqueio de layout e corrida.
- Coleção separada em Emotes, Skins, Títulos e Vitórias. Emotes procedurais usam Tween nos membros; skins alteram
  a paleta, aura e traje do lutador equipado; flashes equipados são disparados pelo KO confirmado.
- Títulos Novato, Tempestade, Radiante e Singularidade continuam disponíveis; Rei das Sombras (25 KOs), Olho do
  Eclipse (75), Soberano Noturno (150) e Queda Estelar (300) são desbloqueados por KOs e equipáveis.
- Loja separada em Loja, Passes e Presentear. Os três gamepasses existentes mantêm IDs e preços; cosméticos e
  entregas usam moedas do jogo. Refrigerante restaura 18 HP com recarga de 45s.
- Presentes de moedas e itens exigem destinatário selecionado, confirmação do remetente e aceite do destinatário.
  O servidor limita valor, frequência, pedidos pendentes, expiração e ownership, e impede saldo acima do teto.
- Configurações Geral, Controles, Áudio, Desempenho e Diversão são salvas no perfil; incluem dano, tremor, corrida
  automática, escala, grupos de volume, sombras, fumaça destrutível, FPS/ping, chuva e efeitos de cor/ambiente
  locais.
- A barra superior mostra o saldo de moedas atualizado; busca filtra o elenco e Ranking consulta a classificação
  global.
- Frases originais dos lutadores aparecem em balões sobre a cabeça com cooldown no servidor. Regras do Eclipse
  estão disponíveis no painel.
- Inventário e configurações são migrados defensivamente no DataStore; perfis recebem autosave periódico e flush
  no encerramento.
- Limitação visual: Roblox não expõe um shader de inversão real de pixels a LocalScripts; “Inverter cores” usa
  ColorCorrection aproximada. “Gravidade visual” altera câmera/FOV, não a física do servidor. Volumes são roteados
  por SoundGroups; a trilha de música só terá efeito quando houver sons classificados como música.
- Pendências de validação: testar Roblox Studio/live DataStore, compras reais, presentes em multiplayer, UI em
  resoluções móveis, áudio e efeitos em dispositivos reais. Nenhum teste de runtime foi executado neste commit.


## Lote 12 — Eclipse City: tour urbano
- Bulevares pretos segmentados em blocos de asfalto, com linhas brancas laterais, marcas de faixa e cruzamentos
  sinalizados; calçadas largas em concreto claro, meio-fio e juntas.
- Fachadas pastel em amarelo, roxo vivo, menta, azul, branco e rosa, com janelas recuadas, vitrines coloridas,
  letreiros de lojas e billboards originais.
- Máquina vermelha Eclipse Soda na calçada com ProximityPrompt: compra por 35 moedas, cura 18 HP e cooldown
  compartilhado de 45 segundos. O servidor valida saldo, estado de vida e recarga.
- Praça reforçada com relógio/placar, manchas de neve decorativas, lixeiras, bancos destrutíveis, postes listrados
  e cordões de luzes coloridas; a árvore festiva e presentes permanecem no centro.
- Cerca de ripas brancas com pilares de tijolo, árvores secas sem folhas, becos, escadas e passagem subterrânea
  curta com paredes metálicas xadrez e acessos em rampa/escada.
- Trechos de rua e calçada divididos em segmentos menores regeneráveis; destruição de asfalto gera blocos cinza,
  fumaça e retorno automático do trecho. Cercas, presentes, lixeiras, bancos e postes leves usam o sistema de
  partes destrutíveis existente.
- Os oito pontos de spawn seguro foram reposicionados ao redor da praça central para que o passeio pela cidade
  seja o início padrão; a estação e a área de treino continuam preservadas.
- Construção procedural continua sob o modelo EclipseArena, usa helpers compartilhados e mantém StreamingEnabled e
  os sistemas anteriores.
- Validação pendente: abrir no Roblox Studio para conferir proporções, colisões e acesso real ao túnel, interação
  da máquina, streaming e desempenho em aparelhos móveis. Não foi executado teste de runtime neste commit.


## Lote 13 — recuperação de spawn, piso e HUD
- Causa identificada na revisão: o HUD continha uma quebra de linha física dentro de uma string Lua no texto do tutorial, erro de sintaxe que impedia o LocalScript inteiro de iniciar. O layout da cidade também não tinha uma baseplate contínua sob todos os distritos; o piso central era apenas uma plataforma local, deixando áreas fora dela sem garantia de colisão.
- Criada uma baseplate sólida de concreto, abrangendo estação, praça e todos os distritos, antes da geração de objetos e SpawnLocations. Um piso de emergência independente também é criado no bootstrap do servidor antes dos módulos.
- O carregamento automático de personagens foi desativado. O servidor constrói o mapa primeiro, configura o perfil e os eventos de CharacterAdded, e só então chama LoadCharacterAsync. O personagem é ancorado, reposicionado na praça central e liberado após a estabilização.
- Se a construção procedural falhar, o bootstrap mantém o piso e cria um SpawnLocation de emergência; a falha é registrada sem interromper o restante do bootstrap.
- Failsafe server-side verifica queda abaixo de Y=-20 e ausência persistente de chão perto do nível da rua. Recupera o personagem para a praça, zera velocidades e restaura a vida.
- HUD e menus agora carregam GameConfig via pcall, com configuração mínima de contingência. A espera pelos remotes tem timeout; o HUD visual pode iniciar mesmo quando o canal de rede não estiver disponível.
- Corrigida a string do tutorial que continha newline literal e quebrava a sintaxe de HUD.client.lua.
- Auditoria estática dos 14 arquivos Luau em Server, StarterPlayerScripts e Shared: nenhuma string entre aspas atravessando linha, bloco/delimitador sem par detectado. Isso não substitui análise do parser Luau nem teste em Roblox Studio.
- StreamingEnabled continua ativo; a baseplate é uma única peça grande e o mapa mantém streaming espacial para a geometria detalhada.
- Pendente: abrir a experiência no Roblox Studio e validar spawn real, queda/recuperação, streaming em cliente novo, HUD em mobile/PC e ausência de erros no Output. Nenhum teste de runtime Roblox foi executado nesta alteração.


## Lote 14 — mundo visível, spawns nas ruas e combate mobile
- Diagnóstico de código: o Workspace estava com StreamingEnabled ativo enquanto o mundo inteiro era gerado dentro de um único Model procedural sem política persistente explícita; a câmera não tinha um script dedicado para reassociar o Humanoid após o carregamento manual de personagens. O projeto também só mostrava os botões de combate após receber o evento de seleção, e as skills estavam separadas numa barra horizontal inferior.
- Streaming espacial mantido, com StreamingMinRadius=512 e StreamingTargetRadius=1024; o Model EclipseArena tenta usar ModelStreamingMode.Persistent, protegido por pcall, para carregar a cidade inteira e evitar que os distritos desapareçam ao entrar. Atmosphere/Fog reduzidos para não apagar a cidade à distância.
- Novo WorldCamera.client.lua força CameraType.Custom e CameraSubject para o Humanoid de cada vida, mantendo câmera clássica em terceira pessoa e zoom normal.
- Removidos os oito SpawnLocations concentrados na praça. O mapa agora gera 24 marcadores invisíveis em avenidas, cruzamentos, ruas, estação, praça, parque e becos. O servidor raycasta o piso real, escolhe um ponto aleatório livre e mantém distância de outros jogadores; quando todos estão ocupados, escolhe o ponto mais desimpedido.
- Spawn e respawn são feitos pelo servidor com personagem ancorado durante reposicionamento; morte agenda LoadCharacterAsync porque CharacterAutoLoads continua desativado. O failsafe de queda também devolve para uma rua aleatória.
- HUD mobile: botões circulares à direita para M1, dash, defesa, especial, despertar e domínio, mais as quatro skills do personagem em grade 2x2. Rótulos usam texto curto em vez de emojis; as skills são exibidas desde o primeiro carregamento, atualizadas quando SelectedCharacter replica e têm feedback visual de cooldown. A barra superior foi compactada e usa texto simples.
- Combate: mantidos M1 em combo de quatro golpes, finalizador com knockback/ragdoll, dash frontal ofensivo e lateral, skills 1–4, especial R, despertar G, domínio T, sprint Shift e duplo toque mobile; no celular, o botão DEF segura a guarda enquanto o dedo permanece pressionado e solta ao levantar. Adicionados i-frames server-side de 0,22 s ao dash, stamina de bloqueio com drenagem/recarga e barra textual, além de contador de combo visível. O domínio agora pode ser ativado durante a janela de despertar: antes, o servidor zerava a barra ao despertar e também exigia que ela continuasse cheia para o domínio, tornando a sequência impossível.
- Todas as decisões de dano, janela de evasão, stamina, cooldown e ativação do domínio permanecem no servidor.
- Pendente: validar o mapa e os controles num cliente Roblox real (Android/iOS/PC), checar Output, colisões, streaming desativado e custo de memória/FPS. A experiência não foi executada no Roblox Studio nesta alteração; o código e a configuração foram publicados no repositório, mas a publicação/sincronização do place no Creator Dashboard não foi feita por esta integração.


## Lote 15 — nomenclatura e auditoria estática

- Nomes de exibição atualizados: Umito, Condutor das Marés (ID interno KaitoMare) e Magoro Vulcão (ID interno Ryuji).
- GameConfig.lua reorganizado com campos em linhas separadas e comentários de arquétipo; valores de gameplay, IDs e ordem do elenco preservados.
- tools/static-check.py verifica elenco, habilidades, ordem de seleção, chamadas legadas, nomes proibidos, IDs de gamepass e README. Execute com python tools/static-check.py.

Saída registrada da verificação estática:

```text
PASS roster: 24 personagens
PASS skills: 96 (4 por personagem)
PASS Special: 24
PASS Ultimate: 24
PASS Awakening: 24
PASS CharacterSelect: ordem idêntica a Config.Characters
PASS Luau legado: nenhum wait()/spawn()/delay() em src/
PASS nomes proibidos: nenhum em src/
PASS gamepasses: 2134604792, 2134255878, 2134273675
PASS README: sem escapes de newline literais
```


## Lote 15 — correção de visibilidade e sintaxe Luau
- StreamingEnabled desativado no projeto Rojo para evitar que a cidade procedural desapareça por carregamento espacial.
- Atmosphere Density e Clouds Cover/Density zerados para remover névoa e nuvens que encobriam a cidade.
- Chaves acentuadas da tabela floorColor convertidas para strings entre colchetes, evitando erro de parser Luau.
- Spawn server-side usa cinco posições fixas nas ruas e orienta o personagem para -Z.
- WorldCamera posiciona a câmera atrás do personagem ao associar o Humanoid e reafirma o enquadramento após 1,6 s no religamento.

## Lote 16 — densidade visual urbana
- Calçadas ajustadas para cinza-claro neutro e exposição, brilho e bloom reduzidos.
- Novos blocos pastel mais altos e próximos das avenidas, com janelas nas duas fachadas.
- Vitrines no nível do jogador com displays e produtos coloridos; letreiros de lojas voltados para a rua.
- Postes com PointLight quente, árvores distribuídas nas calçadas e ruas transversais.
- Praça central mantém a árvore decorada e recebe presentes menores agrupados ao redor da base.
- Faixas de pedestres existentes foram preservadas e permanecem contrastantes com o asfalto escuro.

Validação do repositório: verificações estruturais dos arquivos alterados passaram. O GitHub não reportou workflows/status checks para o commit do Lote 16; teste visual e de runtime ainda requer Roblox Studio.


## Lote 17 — HUD de battlegrounds inspirado na referência
- Barra superior preta fina em pill rolável: Personagens, Loja $, Configurações, Emotes, Ranking, Buscar lutador, Bloquear layout e Correr.
- Coleção com abas Emotes, Skins, Títulos e Vitórias; Configurações com abas Geral, Controles, Áudio e Desempenho.
- Loja separada em Loja, Passes e Presentear; presentes de moedas usam a oferta validada pelo servidor e os passes continuam usando o prompt oficial do Roblox.
- HP e Eclipse compactos no centro inferior, com nome do lutador pequeno. Quatro habilidades com nome curto e cooldown em grade compacta; M1 maior e DEF/Q/R/G/T menores em botões circulares.
- Placar não aparece como botão solto; ranking abre o painel. Distrito, evasão e guarda ficam ocultos da HUD persistente.
- Escala responsiva, SafeInsets do dispositivo e navegação horizontal no celular; textos substituem ícones especiais para evitar tofu.
- Correr envia a intenção ao servidor; o servidor altera WalkSpeed após validar o estado booleano. Dano, cooldowns, compras, ofertas e progressão continuam server-authoritative.
- Referência visual preservada como inspiração de layout; nomes, personagens, habilidades e assets continuam originais.
