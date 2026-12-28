# Eclipse Arena — Roblox (Rojo)

Arena PvP original com Kael Vórtice, Mira Solaris e Rook Gravital. Personagens, habilidades, mapa e efeitos são originais.

## Importar e publicar
1. Instale Roblox Studio e Rojo.
2. Na pasta do projeto, execute `rojo serve` e conecte o plugin Rojo em `localhost:34872`.
3. Sincronize `default.project.json`; o servidor gera a arena e a placa global.
4. Teste em **Test → Start** com vários jogadores, celular e gamepad.
5. Publique pelo Studio. Para DataStore no Studio, habilite API Services somente em universo de teste.

## Controles
- PC: clique esquerdo M1; Q dash; F block/parry; 1–4 skills; G despertar; B abre loja.
- Touch: botões grandes para M1, dash, block, skills, despertar e loja.
- Gamepad: R2 M1; X dash; L2 block; A/B e D-pad cima/baixo skills; Y despertar.

## Sistemas
- Combate FFA com combo M1, block/parry, dash, quatro skills por personagem e despertar.
- Arena original 240×240 com plataformas, cobertura, pilares, limites, spawns e atmosfera.
- DataStore sanitizado com migração defensiva, moedas, KOs, mortes, títulos, missão, códigos, recompensa diária e tutorial.
- Recompensa diária crescente, resgatável a cada 24 horas; sequência cresce até sete dias.
- Missão repetível de 10 KOs, com recompensa em moedas calculada no servidor.
- Código de resgate inicial `ECLIPSE100`, uma utilização por jogador.
- Ranking global Top 10 via OrderedDataStore, exibido na placa do mapa e na HUD.
- Gamepasses configuráveis em `Config.Gamepasses`: DoubleCoins, VIP e FastAwakening. IDs iguais a zero desativam os passes e mostram “em breve”.
- DoubleCoins concede 2x moedas por KO; VIP concede título/aura e 1.5x moedas; FastAwakening concede 1.5x carga por dano. Bônus de moedas acumulam quando o jogador possui mais de um passe.
- HUD responsiva, botões touch e suporte básico a gamepad.
- Tutorial inicial curto, marcado como visto no perfil.

## Configuração de gamepasses
Edite `src/ReplicatedStorage/Shared/GameConfig.lua` e substitua cada `Id = 0` pelo ID real do Game Pass publicado no mesmo universo Roblox. A propriedade é consultada no servidor com `UserOwnsGamePassAsync`, `pcall` e cache; nunca é aceita do cliente.

## Segurança e validação
O cliente envia somente intenção de ação, slot, ID de personagem ou código. Dano, cooldowns, moeda, missão, resgate e posse de passes são validados no servidor. O anti-exploit é uma camada básica, não um anti-cheat completo.

Antes da abertura pública, teste DataStore/OrderedDataStore com API Services habilitado, permissões de publicação, Game Passes reais, multiplayer com latência, rigs R6/R15 e interfaces em vários tamanhos de tela. Nenhum teste Roblox Studio foi executado pelo pipeline GitHub.
