# Eclipse Arena — Roblox anime battlegrounds original

Projeto Rojo em Luau. Arena PvP de combate rápido com três lutadores originais:
- **Kael Vórtice** — controle de pressão e deslocamento por vento.
- **Mira Solaris** — projéteis solares, cura limitada e explosão radial.
- **Rook Gravital** — golpes pesados e manipulação gravitacional.

Não utiliza personagens, nomes, modelos, sons, animações, mapas ou código de franquias/jogos existentes. Os efeitos visuais são criados proceduralmente por Parts/Emitters básicos; substitua-os por assets próprios quando tiver arte original.

## Requisitos
- Roblox Studio atualizado.
- [Rojo](https://rojo.space/) instalado.
- Publicação habilitada para a experiência.
- Para testar DataStore no Studio: **Game Settings → Security → Enable Studio Access to API Services**. Use um universo de teste antes de produção.

## Importar
1. Extraia o ZIP.
2. Abra um terminal na pasta do projeto.
3. Execute `rojo serve`.
4. No Roblox Studio, instale/abra o plugin Rojo e conecte em `localhost:34872`.
5. Sincronize o projeto. O `default.project.json` mapeia `src/` para os serviços correspondentes.
6. Em **Workspace**, o servidor cria a arena automaticamente ao iniciar.
7. Teste com **Test → Start** usando 2 ou mais jogadores.

## Controles
- Mouse esquerdo: combo M1 (até 4 golpes).
- Q: dash.
- F: bloquear (segure).
- 1, 2, 3, 4: habilidades do personagem selecionado.
- G: despertar quando a barra estiver cheia.
- B: abrir/fechar a loja cosmética simples.

## Sistemas incluídos
- Arena procedural com plataformas, paredes e pontos de spawn.
- M1 combo com janela de combo, hitbox server-side, stun e knockback.
- Três personagens originais, cada um com quatro habilidades e despertar.
- Dash com cooldown validado no servidor.
- Block com redução de dano e bloqueio frontal.
- Ragdoll simplificado por `PlatformStand` temporário e recuperação.
- Leaderstats: KOs, Deaths e Coins.
- Loja cosmética de títulos compradas com Coins do jogo.
- Persistência por DataStore com `UpdateAsync`, schema version, sanitização e defaults.
- Rate limit por jogador, validação de tipos/IDs/cooldowns e autoridade de dano no servidor.

## Publicar
1. No Studio, crie uma experiência nova e sincronize o projeto.
2. Publique em **File → Publish to Roblox**.
3. Configure nome, descrição, ícone e permissões.
4. Ative API Services no universo publicado.
5. Teste DataStore em uma cópia privada antes de abrir ao público.
6. Ajuste balanceamento, animações e assets próprios. Configure limites de idade/privacidade conforme necessário.

## Observações técnicas / produção
- O DataStore salva moedas, KOs, mortes, personagem e cosméticos equipados. A moeda nunca é aceita do cliente.
- O servidor calcula dano, alvos, cooldowns e recompensas.
- A proteção anti-exploit aqui é uma camada básica, não um anti-cheat completo. Adicione telemetria, revisão de padrões e limites adaptativos antes de escalar.
- O ragdoll é deliberadamente leve e temporário; para produção, troque por constraints Motor6D/ball-socket testadas em rigs R15.
- A loja usa cosméticos visuais demonstrativos. Não há Robux, compras externas ou monetização implementada.
