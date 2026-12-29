-- Eclipse Arena HUD: Battlegrounds visual base integrated with server combat.
-- Este script substitui a HUD antiga e cria uma unica ScreenGui EclipseHUD.
--
-- ESTRUTURA
--   1. Servicos e configuracao
--   2. Fabricas de UI
--   3. drawIcon
--   4. HUD: topo, cadeado, centro, botoes   (nada aqui espera por nada)
--   5. Escala
--   6. Entrada
--   7. Dados do jogo e remotes

---------------------------------------------------------------- 1. SERVICOS
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local jogador = Players.LocalPlayer
local playerGui=jogador:FindFirstChildOfClass("PlayerGui")
if not playerGui then warn("[EclipseHUD] PlayerGui ainda nao existe; LocalScript aguardando reinicializacao."); return end

local BRANCO = Color3.new(1, 1, 1)
local PRETO = Color3.new(0, 0, 0)
local ESCURO = Color3.fromRGB(18, 18, 21) -- fundo da pilula
local CINZA = Color3.fromRGB(180, 180, 180) -- icones dos botoes de combate
local CIANO = Color3.fromRGB(70, 215, 255)

local shared=ReplicatedStorage:FindFirstChild("Shared")
local configModule=shared and shared:FindFirstChild("GameConfig")
local configOk,config=pcall(function()
    if not configModule then return nil end
    return require(configModule)
end)
if not configOk then warn("[EclipseHUD] GameConfig indisponivel: "..tostring(config)); config=nil end
local function skillNames()
 local id=jogador:GetAttribute("SelectedCharacter") or "Kaito"
 local kit=config and config.Characters and (config.Characters[id] or config.Characters.Kaito)
 local out={}
 for i=1,4 do local s=kit and kit.Skills and kit.Skills[i]; out[i]=s and s.Name or ("Habilidade "..i) end
 return out
end
local SKILLS=skillNames()
local RECARGA={1,1,1,1}

---------------------------------------------------------------- 2. FABRICAS
local function criar(classe, props, pai)
	local obj = Instance.new(classe)
	for chave, valor in props do
		obj[chave] = valor
	end
	obj.Parent = pai -- Parent por ultimo
	return obj
end

local function arredondar(alvo, raio)
	criar("UICorner", { CornerRadius = UDim.new(raio or 1, 0) }, alvo)
end

local function contorno(alvo, cor, espessura, transparencia)
	criar("UIStroke", {
		Color = cor,
		Thickness = espessura,
		Transparency = transparencia or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, alvo)
end

-- Frame simples posicionado em pixels
local function caixa(pai, nome, x, y, w, h, cor, transparencia)
	return criar("Frame", {
		Name = nome,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundColor3 = cor or PRETO,
		BackgroundTransparency = transparencia or 0,
		BorderSizePixel = 0,
	}, pai)
end

local function texto(pai, conteudo, x, y, w, h, tamanho, fonte)
	return criar("TextLabel", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		Font = fonte or Enum.Font.GothamBold,
		TextSize = tamanho,
		TextColor3 = BRANCO,
		Text = conteudo,
	}, pai)
end

-- Botao invisivel (ou com fundo) em pixels
local function botao(pai, nome, x, y, w, h)
	return criar("TextButton", {
		Name = nome,
		Text = "",
		AutoButtonColor = false,
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(w, h),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, pai)
end

---------------------------------------------------------------- 3. drawIcon
-- Grade de 0 a 100 dentro de um quadrado; tudo em Scale

-- Retangulo com centro em (x, y)
local function bloco(pai, x, y, w, h, cor, raio, rot)
	local f = criar("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(x / 100, y / 100),
		Size = UDim2.fromScale(w / 100, h / 100),
		Rotation = rot or 0,
		BackgroundColor3 = cor,
		BorderSizePixel = 0,
	}, pai)
	if raio and raio > 0 then
		arredondar(f, raio)
	end
	return f
end

-- Linha grossa entre dois pontos
local function linha(pai, x1, y1, x2, y2, esp, cor)
	local dx, dy = x2 - x1, y2 - y1
	local comp = math.sqrt(dx * dx + dy * dy)
	bloco(pai, (x1 + x2) / 2, (y1 + y2) / 2, comp + esp, esp, cor, 1, math.deg(math.atan2(dy, dx)))
end

local function caminho(pai, pontos, esp, cor, fechar)
	for i = 1, #pontos - 1 do
		linha(pai, pontos[i][1], pontos[i][2], pontos[i + 1][1], pontos[i + 1][2], esp, cor)
	end
	if fechar then
		linha(pai, pontos[#pontos][1], pontos[#pontos][2], pontos[1][1], pontos[1][2], esp, cor)
	end
end

-- Poligono PREENCHIDO: fatia a forma em faixas horizontais
local function poligono(pai, pontos, cor)
	local PASSO = 2.5
	for y = PASSO / 2, 100, PASSO do
		local cortes = {}
		for i, a in pontos do
			local b = pontos[i % #pontos + 1]
			if (a[2] <= y and b[2] > y) or (b[2] <= y and a[2] > y) then
				table.insert(cortes, a[1] + (y - a[2]) / (b[2] - a[2]) * (b[1] - a[1]))
			end
		end
		table.sort(cortes)
		for i = 1, #cortes - 1, 2 do
			-- +0.8 na altura evita frestas entre as faixas
			bloco(pai, (cortes[i] + cortes[i + 1]) / 2, y, cortes[i + 1] - cortes[i], PASSO + 0.8, cor)
		end
	end
end

-- Circulo vazado; espessura em pixels, proporcional ao icone
local function anel(pai, x, y, diametro, espPx, cor)
	local f = bloco(pai, x, y, diametro, diametro, cor, 1)
	f.BackgroundTransparency = 1
	contorno(f, cor, espPx)
end

local DESENHOS = {}

-- Botoes de combate (preenchidos)
DESENHOS.escudo = function(p, cor)
	poligono(p, { { 50, 4 }, { 88, 17 }, { 84, 55 }, { 70, 78 }, { 50, 96 }, { 30, 78 }, { 16, 55 }, { 12, 17 } }, cor)
end

DESENHOS.estrela = function(p, cor) -- 4 pontas
	poligono(p, { { 50, 0 }, { 62, 38 }, { 100, 50 }, { 62, 62 }, { 50, 100 }, { 38, 62 }, { 0, 50 }, { 38, 38 } }, cor)
end

DESENHOS.correr = function(p, cor)
	bloco(p, 66, 13, 19, 19, cor, 1)
	linha(p, 56, 32, 45, 55, 15, cor)
	caminho(p, { { 55, 33 }, { 34, 32 }, { 24, 46 } }, 9, cor)
	caminho(p, { { 56, 36 }, { 68, 50 }, { 84, 47 } }, 9, cor)
	caminho(p, { { 46, 55 }, { 63, 70 }, { 56, 92 } }, 11, cor)
	caminho(p, { { 44, 55 }, { 33, 74 }, { 12, 74 } }, 11, cor)
end

DESENHOS.punho = function(p, cor) -- de lado, socando para a esquerda
	for i = 0, 3 do
		bloco(p, 17 + i * 17, 41, 15, 36, cor, 0.45)
	end
	bloco(p, 46, 70, 66, 20, cor, 0.4) -- polegar
	bloco(p, 82, 55, 24, 46, cor, 0.25) -- pulso
end

DESENHOS.seta = function(p, cor) -- pulo
	poligono(p, { { 50, 10 }, { 92, 55 }, { 69, 55 }, { 69, 76 }, { 31, 76 }, { 31, 55 }, { 8, 55 } }, cor)
	bloco(p, 50, 88, 38, 12, cor, 0.2)
end

-- Icones do topo e do cadeado
DESENHOS.fechar = function(p, cor)
	linha(p, 25, 25, 75, 75, 16, cor)
	linha(p, 75, 25, 25, 75, 16, cor)
end

DESENHOS.pessoa = function(p, cor)
	bloco(p, 50, 28, 40, 40, cor, 1)
	bloco(p, 50, 75, 74, 38, cor, 0.5)
end

DESENHOS.loja = function(p, cor)
	bloco(p, 50, 20, 84, 20, cor, 0.2) -- toldo
	for i = 0, 3 do
		bloco(p, 19 + i * 21, 35, 19, 16, cor, 1)
	end
	bloco(p, 22, 66, 11, 42, cor)
	bloco(p, 78, 66, 11, 42, cor)
	bloco(p, 50, 86, 66, 11, cor)
	bloco(p, 50, 65, 26, 18, cor, 0.2)
end

DESENHOS.engrenagem = function(p, cor)
	for i = 0, 3 do
		bloco(p, 50, 50, 20, 94, cor, 0.25, i * 45)
	end
	bloco(p, 50, 50, 68, 68, cor, 1)
	bloco(p, 50, 50, 28, 28, ESCURO, 1)
end

DESENHOS.mochila = function(p, cor, tam)
	anel(p, 50, 20, 26, math.max(1, tam * 0.09), cor) -- alca
	bloco(p, 50, 58, 64, 70, cor, 0.3)
	bloco(p, 50, 68, 44, 7, ESCURO)
	bloco(p, 50, 80, 7, 18, ESCURO)
end

DESENHOS.trofeu = function(p, cor, tam)
	anel(p, 24, 28, 28, math.max(1, tam * 0.08), cor) -- alcas
	anel(p, 76, 28, 28, math.max(1, tam * 0.08), cor)
	poligono(p, { { 24, 8 }, { 76, 8 }, { 72, 40 }, { 60, 56 }, { 40, 56 }, { 28, 40 } }, cor)
	bloco(p, 50, 68, 13, 28, cor)
	bloco(p, 50, 86, 48, 14, cor, 0.25)
end

DESENHOS.lupa = function(p, cor, tam)
	anel(p, 42, 42, 54, math.max(1.5, tam * 0.13), cor)
	linha(p, 63, 63, 85, 85, 15, cor)
end

DESENHOS.cadeado = function(p, cor, tam)
	anel(p, 50, 34, 40, math.max(1.5, tam * 0.11), cor)
	bloco(p, 50, 66, 66, 52, cor, 0.18)
	bloco(p, 50, 66, 10, 18, ESCURO, 1)
end

DESENHOS.boneco = function(p, cor) -- emotes
	bloco(p, 54, 14, 22, 22, cor, 1)
	linha(p, 50, 34, 48, 58, 15, cor)
	caminho(p, { { 18, 46 }, { 34, 34 }, { 66, 36 }, { 82, 24 } }, 10, cor)
	caminho(p, { { 48, 60 }, { 32, 90 } }, 12, cor)
	caminho(p, { { 48, 60 }, { 68, 74 }, { 66, 92 } }, 12, cor)
end

-- drawIcon(pai, nome, tamanhoEmPixels, cor) -> Frame centralizado no pai
local function drawIcon(pai, nome, tamanho, cor)
	local base = criar("Frame", {
		Name = "Icone_" .. nome,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(tamanho, tamanho),
		BackgroundTransparency = 1,
	}, pai)
	local desenhar = DESENHOS[nome]
	if desenhar then
		desenhar(base, cor or BRANCO, tamanho)
	else
		warn("[HUD] icone desconhecido: " .. nome)
	end
	return base
end

---------------------------------------------------------------- 4. HUD
for _,nome in {"EclipseHUD","HUDTopo","HUDCombate"} do local g=playerGui:FindFirstChild(nome); if g then g:Destroy() end end

-- Todos os cliques saem por aqui. Em outro LocalScript:
-- playerGui.HUDCombate.Acao.Event:Connect(function(nome, pressionado) ... end)
local combate=criar("ScreenGui",{Name="EclipseHUD",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,ScreenInsets=Enum.ScreenInsets.DeviceSafeInsets,DisplayOrder=50},playerGui)
local acao=criar("BindableEvent",{Name="Acao"},combate)
local telaTopo=combate
local menuAction=playerGui:FindFirstChild("EclipseMenuAction") or Instance.new("BindableEvent")
menuAction.Name="EclipseMenuAction"; menuAction.Parent=playerGui

---------------- 4.1 TOPO: pilula, "..." e vida
local LARGURA_TOPO = 720
local topo=caixa(telaTopo,"TopPill",0,0,LARGURA_TOPO,44,PRETO,1)
topo.AnchorPoint=Vector2.new(0.5,0); topo.Position=UDim2.new(0.5,0,0,4)
local escalaTopo = criar("UIScale", {}, topo)

local pilula = caixa(topo, "Pilula", 0, 0, 534, 44, ESCURO, 0.05)
arredondar(pilula)

local function itemTopo(nome, x, largura)
	local b = botao(pilula, nome, x, 0, largura, 44)
	b.Activated:Connect(function()
		acao:Fire(nome, true)
	end)
	return b
end

-- X: recolhe e abre a pilula
local fechar = botao(pilula, "Fechar", 4, 4, 36, 36)
fechar.BackgroundColor3 = Color3.fromRGB(52, 52, 58)
fechar.BackgroundTransparency = 0
arredondar(fechar)
drawIcon(fechar, "fechar", 17)

local itens = {} -- tudo que some quando a pilula recolhe

local personagens = itemTopo("personagens", 48, 140)
drawIcon(personagens, "pessoa", 17).Position = UDim2.fromOffset(16, 22)
texto(personagens, "Personagens", 30, 0, 106, 44, 15)
table.insert(itens, personagens)

local loja = itemTopo("loja", 196, 70)
drawIcon(loja, "loja", 19).Position = UDim2.fromOffset(14, 22)
local dinheiroTexto = texto(loja, "$0", 26, 0, 44, 44, 15)
dinheiroTexto.TextScaled = true
criar("UITextSizeConstraint", { MaxTextSize = 15 }, dinheiroTexto)
table.insert(itens, loja)

for i, nome in { "engrenagem", "mochila", "trofeu", "lupa", "cadeado", "boneco" } do
	local b = itemTopo(nome, 270 + (i - 1) * 43, 43)
	drawIcon(b, nome, 20)
	table.insert(itens, b)
end

local mais = botao(topo, "mais", 542, 0, 44, 44)
mais.BackgroundColor3 = ESCURO
mais.BackgroundTransparency = 0.05
arredondar(mais)
for i = -1, 1 do
	local ponto = caixa(mais, "Ponto", 20 + i * 8, 20, 4, 4, BRANCO)
	arredondar(ponto)
end
mais.Activated:Connect(function()
	acao:Fire("mais", true)
end)

local vidaFundo,vidaCheio

local aberta = true
fechar.Activated:Connect(function() menuAction:Fire("Fechar") end)

---------------- 4.2 CADEADO (esquerda)
local escalas = {}

local function grupo(nome, ancora, posicao, largura, altura)
	local f = caixa(combate, nome, 0, 0, largura, altura, PRETO, 1)
	f.AnchorPoint = ancora
	f.Position = posicao
	table.insert(escalas, criar("UIScale", {}, f))
	return f
end

-- Circulo cinza translucido com borda (estilo da referencia)
local function circulo(pai, nome, x, y, diametro, icone, tamanhoIcone)
	local b = botao(pai, nome, x - diametro / 2, y - diametro / 2, diametro, diametro)
	b.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	b.BackgroundTransparency = 0.4
	arredondar(b)
	contorno(b, CINZA, 2, 0.35)
	drawIcon(b, icone, tamanhoIcone, CINZA)
	return b
end

local esquerda = grupo("Esquerda", Vector2.new(0, 0), UDim2.fromOffset(74, 88), 44, 44)
local travaCamera = circulo(esquerda, "trava", 22, 22, 44, "cadeado", 22)
travaCamera.Activated:Connect(function()
	acao:Fire("trava", true)
end)

---------------- 4.3 CENTRO: nome, barra grande, duas finas e skills
local centro=grupo("Centro",Vector2.new(0.5,1),UDim2.fromScale(0.5,1),340,158)
local nomePersonagem=texto(centro,"",0,0,340,28,24,Enum.Font.PatrickHand); nomePersonagem.TextStrokeTransparency=.15
local vidaFundo=caixa(centro,"Vida",0,30,340,20,Color3.fromRGB(125,130,138),.18); arredondar(vidaFundo,.4); contorno(vidaFundo,ESCURO,1.5)
local vidaCheio=caixa(vidaFundo,"Cheio",0,0,0,0,Color3.fromRGB(145,150,158)); vidaCheio.Size=UDim2.fromScale(1,1); arredondar(vidaCheio,.4)
local barra=caixa(centro,"Eclipse",0,54,340,7,Color3.fromRGB(10,60,100),.1)
local barraCheio=caixa(barra,"Cheio",0,0,0,0,CIANO); barraCheio.Size=UDim2.fromScale(0,1)
local cargas={}

local botoesSkill,nomesSkill={},{}
for i=1,4 do
 local b=botao(centro,"Skill"..i,4+(i-1)*84,70,80,78); b.BackgroundTransparency=1

	local numero=texto(b,tostring(i),0,0,80,24,22,Enum.Font.PatrickHand)
	numero.TextStrokeTransparency = 0.3

	local rotulo=texto(b,SKILLS[i] or ("Habilidade "..i),1,26,78,48,14,Enum.Font.SourceSans)
	rotulo.TextWrapped = true
	rotulo.TextScaled = true -- nome comprido encolhe em vez de cortar
	rotulo.TextStrokeTransparency = 0.5
	rotulo.TextYAlignment = Enum.TextYAlignment.Top
	criar("UITextSizeConstraint", { MaxTextSize = 14 }, rotulo)

	botoesSkill[i], nomesSkill[i] = b, rotulo
end

---------------- 4.4 BOTOES DE COMBATE (direita)
-- x e y contam a partir do canto inferior direito (grupo de 260 x 270)
local direita = grupo("Direita", Vector2.new(1, 1), UDim2.fromScale(1, 1), 260, 270)

local POSICOES = {
	-- nome,     distancia da direita, distancia de baixo
	{ "escudo", 105, 224 },
	{ "estrela", 217, 175 },
	{ "correr", 105, 140 },
	{ "punho", 190, 90 },
	{ "seta", 105, 55 },
}

for _, dados in POSICOES do
	local nome = dados[1]
	local b = circulo(direita, nome, 260 - dados[2], 270 - dados[3], 66, nome, 40)

	-- InputBegan/Ended permite SEGURAR (ex.: defesa)
	b.InputBegan:Connect(function(entrada)
		local tipo = entrada.UserInputType
		if tipo ~= Enum.UserInputType.Touch and tipo ~= Enum.UserInputType.MouseButton1 then
			return
		end
		if nome == "seta" then
			local hum = jogador.Character and jogador.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Jump = true
			end
		end
		acao:Fire(nome, true)
		local ligacao
		ligacao = entrada.Changed:Connect(function()
			if entrada.UserInputState == Enum.UserInputState.End then
				ligacao:Disconnect()
				acao:Fire(nome, false)
			end
		end)
	end)
end

---------------------------------------------------------------- 5. ESCALA
-- A referencia tem ~450 de altura; outras telas escalam a partir dai
local function ajustarEscala()
	local t = combate.AbsoluteSize
	if t.Y > 10 then
		local s = math.clamp(math.min(t.Y / 450, t.X / 900), 0.7, 1.5)
		for _, escala in escalas do
			escala.Scale = s
		end
	end
	local livre = telaTopo.AbsoluteSize.X
	if livre > 10 then
		escalaTopo.Scale = math.min(1, (livre - 8) / LARGURA_TOPO)
	end
end
combate:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustarEscala)
telaTopo:GetPropertyChangedSignal("AbsoluteSize"):Connect(ajustarEscala)
ajustarEscala()

pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

-- Esconde o botao de pulo padrao do celular (a nossa seta substitui)
task.spawn(function()
	local toque = playerGui:WaitForChild("TouchGui", 10)
	local quadro = toque and toque:WaitForChild("TouchControlFrame", 10)
	local pulo = quadro and quadro:WaitForChild("JumpButton", 10)
	if pulo then
		local function esconder()
			if pulo.Visible then
				pulo.Visible = false
			end
		end
		pulo:GetPropertyChangedSignal("Visible"):Connect(esconder)
		esconder()
	end
end)

---------------------------------------------------------------- 6. ENTRADA
local remoteFolder=ReplicatedStorage:FindFirstChild("EclipseRemotes")
local actionRemote=remoteFolder and remoteFolder:FindFirstChild("Action")
local skillEnds={}
local function usarSkill(i)
 if actionRemote and actionRemote:IsA("RemoteEvent") then actionRemote:FireServer("Skill",{slot=i}) end
end

for i, b in botoesSkill do
	b.Activated:Connect(function()
		usarSkill(i)
	end)
end

local TECLAS = {
	[Enum.KeyCode.One] = 1,
	[Enum.KeyCode.Two] = 2,
	[Enum.KeyCode.Three] = 3,
	[Enum.KeyCode.Four] = 4,
}

UserInputService.InputBegan:Connect(function(entrada, jaProcessado)
	local i = TECLAS[entrada.KeyCode]
	if i and not jaProcessado then
		usarSkill(i)
	end
end)

---------------------------------------------------------------- 7. DADOS
local function preencher(cheio, fracao)
	fracao = math.clamp(fracao, 0, 1)
	cheio.Size = UDim2.fromScale(fracao, 1)
	cheio.Visible = fracao > 0
end

-- Atributos definidos pelo SERVIDOR no Player:
-- Eclipse (0-100), Carga1 e Carga2 (0-1), Dinheiro (numero), Personagem (texto)
local function ler(nome, padrao)
	local valor = jogador:GetAttribute(nome)
	if type(valor) == type(padrao) then
		return valor
	end
	return padrao
end

local function atualizarAtributos()
 local char=jogador.Character; local eclipse=char and char:GetAttribute("Awakening") or 0
 preencher(barraCheio,(tonumber(eclipse) or 0)/100)
 local id=jogador:GetAttribute("SelectedCharacter") or "Kaito"
 local kit=config and config.Characters and (config.Characters[id] or config.Characters.Kaito)
 nomePersonagem.Text=kit and kit.DisplayName or id
 SKILLS=skillNames()
 for i=1,4 do if nomesSkill[i] then nomesSkill[i].Text=SKILLS[i] end end
 local stats=jogador:FindFirstChild("leaderstats"); local coins=stats and stats:FindFirstChild("Coins")
 dinheiroTexto.Text="$"..tostring(coins and coins.Value or 0)
end
jogador.AttributeChanged:Connect(atualizarAtributos)
jogador.CharacterAdded:Connect(function(char) char:GetAttributeChangedSignal("Awakening"):Connect(atualizarAtributos); atualizarAtributos() end)
if jogador.Character then jogador.Character:GetAttributeChangedSignal("Awakening"):Connect(atualizarAtributos) end
local function bindCoinStats(statsFolder)
    if not statsFolder then return end
    local function bindCoin(value)
        if value and value.Name=="Coins" and value:IsA("IntValue") then value.Changed:Connect(atualizarAtributos); atualizarAtributos() end
    end
    bindCoin(statsFolder:FindFirstChild("Coins"))
    statsFolder.ChildAdded:Connect(bindCoin)
end
bindCoinStats(jogador:FindFirstChild("leaderstats"))
jogador.ChildAdded:Connect(function(ch) if ch.Name=="leaderstats" then bindCoinStats(ch) end end)
atualizarAtributos()

local conexoes = {}

local function ligarPersonagem(personagem)
	for _, c in conexoes do
		c:Disconnect()
	end
	table.clear(conexoes)

	local hum=personagem:FindFirstChildOfClass("Humanoid")
    if not hum then
        local conn; conn=personagem.ChildAdded:Connect(function(ch) if ch:IsA("Humanoid") then conn:Disconnect(); if jogador.Character==personagem then ligarPersonagem(personagem) end end end)
        return
    end

	local function atualizar()
        local fracao=if hum.MaxHealth>0 then hum.Health/hum.MaxHealth else 0
        preencher(vidaCheio,fracao); vidaCheio.BackgroundColor3=Color3.fromRGB(145,150,158)
    end
	table.insert(conexoes, hum.HealthChanged:Connect(atualizar))
	table.insert(conexoes, hum:GetPropertyChangedSignal("MaxHealth"):Connect(atualizar))
	atualizar()
end

jogador.CharacterAdded:Connect(ligarPersonagem)
if jogador.Character then
	task.spawn(ligarPersonagem, jogador.Character)
end

local notifyRemote=remoteFolder and remoteFolder:FindFirstChild("Notify")
local function bindNotify(remote)
 if remote and remote:IsA("RemoteEvent") then
  remote.OnClientEvent:Connect(function(kind,a,b)
   if kind=="SkillCooldown" then skillEnds[a]=os.clock()+(tonumber(b) or 0) end
  end)
 end
end
bindNotify(notifyRemote)
ReplicatedStorage.ChildAdded:Connect(function(folder)
 if folder.Name=="EclipseRemotes" then
  remoteFolder=folder
  folder.ChildAdded:Connect(function(remote)
   if remote.Name=="Action" then actionRemote=remote elseif remote.Name=="Notify" then bindNotify(remote) end
  end)
 end
end)
acao.Event:Connect(function(name,pressed)
 if name=="escudo" and actionRemote then actionRemote:FireServer("Block",{enabled=pressed==true})
 elseif name=="estrela" and pressed and actionRemote then actionRemote:FireServer("Dash",{})
 elseif name=="correr" and actionRemote then actionRemote:FireServer("Sprint",{enabled=pressed==true})
 elseif name=="punho" and pressed and actionRemote then actionRemote:FireServer("M1",{})
 elseif name=="personagens" then menuAction:Fire("Personagens")
 elseif name=="loja" then menuAction:Fire("Loja")
 elseif name=="engrenagem" then menuAction:Fire("Configurações")
 elseif name=="mochila" then menuAction:Fire("Coleção")
 elseif name=="trofeu" then menuAction:Fire("Ranking")
 elseif name=="lupa" then menuAction:Fire("Buscar lutador")
 elseif name=="cadeado" then menuAction:Fire("Bloquear layout")
 elseif name=="boneco" then menuAction:Fire("Emotes")
 elseif name=="mais" then menuAction:Fire("Frases")
 elseif name=="fechar" then menuAction:Fire("Fechar") end
end)
task.spawn(function()
 while combate.Parent do
  for i=1,4 do
   local remaining=math.max(0,(skillEnds[i] or 0)-os.clock())
   if nomesSkill[i] then
    nomesSkill[i].Text=remaining>0 and (SKILLS[i].."\n"..math.ceil(remaining).."s") or SKILLS[i]
    nomesSkill[i].TextColor3=remaining>0 and Color3.fromRGB(145,145,145) or BRANCO
   end
  end
  task.wait(.1)
 end
end)