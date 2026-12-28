# Eclipse Arena — Roblox (Rojo)

Arena PvP original com Kael Vórtice, Mira Solaris e Rook Gravital. Personagens, nomes, habilidades, mapa e efeitos são originais; nenhum conteúdo de franquia/jogo existente é utilizado.

## Importar e publicar
1. Instale Roblox Studio e Rojo.
2. Na pasta do projeto, execute `rojo serve` e conecte o plugin Rojo em `localhost:34872`.
3. Sincronize `default.project.json`; o servidor gera a arena no Workspace.
4. Teste em **Test → Start** com vários jogadores e dispositivos touch.
5. Publique pelo Studio. Para DataStore no Studio, habilite API Services apenas em universo de teste primeiro.

## Controles
- PC: Mouse esquerdo M1; Q dash; F block/parry; 1–4 skills; G awakening; B loja.
- Celular: botões M1, Dash, Block, skills 1–4 e Awaken na HUD; seleção por botões.

## Sistemas
- Combo de quatro golpes com hitstop visual, empurrão final e ragdoll leve.
- Block frontal com redução de dano e janela curta de parry perfeito.
- Dash com cooldown no servidor e indicador visual local.
- Efeitos locais replicados: bursts, ondas, feixes, iluminação e aura de awakening; sem áudio de terceiros.
- Três kits equilibrados com quatro skills, cooldowns e multiplicador temporário de awakening.
- Arena 240x240 com plataformas elevadas, coberturas, pilares, limites, spawns e atmosfera.
- HUD de vida, energia, KOs, cooldowns, timer e top 3 da rodada; botões touch.
- FFA com respawn padrão, intermissão, rodada temporizada e anúncio do vencedor.
- Loja de títulos cosméticos e DataStore sanitizado; compras/seleção validadas no servidor.
- Dano, hitboxes, alcance, cooldowns, parry e recompensa calculados no servidor; rate limit por jogador.

## Segurança e validação
O anti-exploit é uma camada básica, não um anti-cheat completo. Teste latência, respawn, DataStore, rigs R6/R15 e multiplayer no Studio antes de abrir a experiência. O ranking exibido é placar da rodada e leaderstats persistentes; não é um ranking global persistente. Efeitos usam Parts/PointLights/ParticleEmitter padrão sem IDs externos. Não inclui áudio customizado.