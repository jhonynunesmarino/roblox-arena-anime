local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Lighting=game:GetService("Lighting")
local Marketplace=game:GetService("MarketplaceService")
local TweenService=game:GetService("TweenService")
local p=Players.LocalPlayer;local cfg=require(RS.Shared.GameConfig);local rem=RS:WaitForChild("EclipseRemotes");local act=rem:WaitForChild("Action");local notify=rem:WaitForChild("Notify");local pg=p:WaitForChild("PlayerGui")
local gui=Instance.new("ScreenGui");gui.Name="EclipseMenus";gui.ResetOnSpawn=false;gui.DisplayOrder=40;gui.Parent=pg
local function corner(o) local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,9);c.Parent=o end
local function btn(parent,txt,pos,size,fn) local b=Instance.new("TextButton");b.Text=txt;b.Position=pos;b.Size=size;b.BackgroundColor3=Color3.fromRGB(38,51,68);b.TextColor3=Color3.new(1,1,1);b.Font=Enum.Font.GothamBold;b.TextSize=11;b.TextWrapped=true;b.Parent=parent;corner(b);b.Activated:Connect(fn);return b end
local top=Instance.new("Frame");top.Size=UDim2.new(.98,0,0,42);top.Position=UDim2.new(.01,0,0,5);top.BackgroundColor3=Color3.fromRGB(8,11,17);top.Parent=gui;corner(top)
local panel=Instance.new("Frame");panel.Size=UDim2.new(.86,0,.76,0);panel.Position=UDim2.new(.07,0,.14,0);panel.BackgroundColor3=Color3.fromRGB(13,20,31);panel.Visible=false;panel.Parent=gui;corner(panel)
local title=Instance.new("TextLabel");title.Size=UDim2.new(1,-48,0,40);title.Position=UDim2.fromOffset(12,4);title.BackgroundTransparency=1;title.Text="ECLIPSE ARENA";title.TextColor3=Color3.new(1,1,1);title.Font=Enum.Font.GothamBlack;title.TextSize=17;title.Parent=panel
btn(panel,"×",UDim2.new(1,-38,0,6),UDim2.fromOffset(30,30),function() panel.Visible=false end)
local body=Instance.new("ScrollingFrame");body.Position=UDim2.fromOffset(10,48);body.Size=UDim2.new(1,-20,1,-58);body.BackgroundTransparency=1;body.AutomaticCanvasSize=Enum.AutomaticSize.Y;body.CanvasSize=UDim2.new();body.Parent=panel
local function clear() for _,v in ipairs(body:GetChildren()) do v:Destroy() end end
local function item(y,text,fn) btn(body,text,UDim2.fromOffset(3,y),UDim2.new(1,-8,0,38),fn) end
local function open(name,rows) panel.Visible=true;title.Text=name;clear();for i,x in ipairs(rows) do item((i-1)*43,x[1],x[2]) end end
local function shop()
 local rows={{"Emote surpresa • 250 moedas",function() act:FireServer("RandomDrop",{}) end},{"Skin surpresa • 250 moedas",function() act:FireServer("RandomDrop",{}) end},{"Flash de vitória • 250 moedas",function() act:FireServer("RandomDrop",{}) end},{"Entrega de Refrigerante • cura 18 HP / 45s",function() act:FireServer("UseSoda",{}) end},{"Entrega de Itens",function() act:FireServer("RandomDrop",{}) end}}
 for _,k in ipairs({"DoubleCoins","VIP","FastAwakening"}) do local v=cfg.Gamepasses[k];table.insert(rows,{v.DisplayName.." • "..v.Price.." Robux",function() Marketplace:PromptGamePassPurchase(p,v.Id) end}) end
 table.insert(rows,{"Recompensa diária",function() act:FireServer("ClaimDaily",{}) end});open("LOJA",rows)
end
local function collection()
 local rows={};for _,v in ipairs({{"Dança","Dance"},{"Provocação","Taunt"},{"Pose de Poder","Power"},{"Reverência","Bow"}}) do table.insert(rows,{v[1].." • adquirir/equipar",function() act:FireServer("CollectionBuy",{category="Emote",id=v[2]}) end}) end
 for _,v in ipairs({{"Aurora Azul","Azure"},{"Rosa Crepuscular","Rose"},{"Menta Astral","Mint"},{"Ouro Solar","Gold"}}) do table.insert(rows,{v[1].." • skin",function() act:FireServer("CollectionBuy",{category="Skin",id=v[2]}) end}) end
 for _,v in ipairs({{"Nova de Vitória","Nova"},{"Chuva de Pétalas","Petals"},{"Cometa Final","Comet"}}) do table.insert(rows,{v[1].." • flash",function() act:FireServer("CollectionBuy",{category="Flash",id=v[2]}) end}) end
 for _,v in ipairs({{"Dança","Dance"},{"Provocação","Taunt"},{"Pose","Power"},{"Reverência","Bow"}}) do table.insert(rows,{ "Usar "..v[1],function() act:FireServer("PlayEmote",{id=v[2]}) end}) end
 open("COLEÇÃO • EMOTES / SKINS / VITÓRIAS",rows)
end
local settings={damage=true,shake=true,auto=false,shadows=true,smoke=true,stats=false,invert=false,gravity=false,sunset=false,dark=false,rain=false,scale=1}
local function config()
 local rows={};for _,v in ipairs({{"Contador de dano","damage"},{"Tremor de tela","shake"},{"Correr automático","auto"},{"Sombras","shadows"},{"Fumaça","smoke"},{"FPS / ping","stats"},{"Inverter cores","invert"},{"Gravidade visual","gravity"},{"Pôr do sol","sunset"},{"Escuridão","dark"},{"Chuva","rain"}}) do table.insert(rows,{v[1].." • "..(settings[v[2]] and "ON" or "OFF"),function() settings[v[2]]=not settings[v[2]];local c=Lighting:FindFirstChild("EclipseLocalGrade") or Instance.new("ColorCorrectionEffect");c.Name="EclipseLocalGrade";c.Parent=Lighting;c.Saturation=settings.invert and -0.8 or 0;c.Contrast=settings.dark and .3 or 0;c.TintColor=settings.sunset and Color3.fromRGB(255,190,140) or Color3.new(1,1,1);Lighting.GlobalShadows=settings.shadows;config() end}) end
 table.insert(rows,{"Escala UI • alterar",function() settings.scale=settings.scale>=1.2 and .8 or settings.scale+.1;gui.UIScale.Scale=settings.scale;config() end});open("CONFIGURAÇÕES",rows)
end
local names={"Personagens","Loja","Configurações","Emotes","Ranking","Buscar lutador","Bloquear layout","Correr"}
for i,n in ipairs(names) do btn(top,n,UDim2.new((i-1)/8,2,0,5),UDim2.new(1/8,-4,0,32),function()
 if n=="Personagens" or n=="Buscar lutador" then local g=pg:FindFirstChild("EclipseSelect");if g then g.Enabled=not g.Enabled end
 elseif n=="Loja" then shop() elseif n=="Configurações" then config() elseif n=="Emotes" then collection()
 elseif n=="Ranking" then local g=pg:FindFirstChild("EclipseHUD");local s=g and g:FindFirstChild("ScorePanel");if s then s.Visible=not s.Visible end
 elseif n=="Correr" then act:FireServer("Sprint",{enabled=true}) end
end) end
btn(panel,"REGRAS DO JOGO",UDim2.fromOffset(10,50),UDim2.new(1,-20,0,32),function() open("REGRAS",{{"Sem trapaças, exploits ou automações.",function() end},{"Respeite todos; assédio não é permitido.",function() end},{"Sem conteúdo impróprio ou ofensivo.",function() end},{"Não abuse de falhas para obter vantagens.",function() end}}) end)
notify.OnClientEvent:Connect(function(k,a,b,c)
 if k=="Message" then title.Text=tostring(a)
 elseif k=="GiftOffer" then open("PRESENTE DE "..tostring(b),{{"ACEITAR • "..tostring(c).." moedas",function() act:FireServer("GiftAccept",{}) end}})
 elseif k=="PlayEmote" then local pl=Players:GetPlayerByUserId(a);local ch=pl and pl.Character;local hum=ch and ch:FindFirstChildOfClass("Humanoid");if hum then local motors={};for _,m in ipairs(ch:GetDescendants()) do if m:IsA("Motor6D") and (m.Name=="LeftShoulder" or m.Name=="RightShoulder" or m.Name=="Waist" or m.Name=="Root") then table.insert(motors,m) end end;local originals={};for _,m in ipairs(motors) do originals[m]=m.Transform end;local tilt=b=="Dance" and math.rad(28) or b=="Taunt" and math.rad(-35) or b=="Power" and math.rad(48) or math.rad(-18);for _,m in ipairs(motors) do local z=(m.Name=="LeftShoulder" and -1 or 1);TweenService:Create(m,TweenInfo.new(.28,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Transform=CFrame.Angles(tilt*z,0,tilt)}):Play() end;task.delay(1.25,function() for m,cf in pairs(originals) do if m.Parent then TweenService:Create(m,TweenInfo.new(.35),{Transform=cf}):Play() end end end) end\n elseif k=="VoiceLine" then local pl=Players:GetPlayerByUserId(a);local h=pl and pl.Character and pl.Character:FindFirstChild("Head");if h then local bb=Instance.new("BillboardGui");bb.Size=UDim2.fromOffset(220,48);bb.StudsOffset=Vector3.new(0,3.5,0);bb.Adornee=h;bb.AlwaysOnTop=true;bb.Parent=gui;local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.Text=b;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(10,15,25);t.TextColor3=Color3.new(1,1,1);t.Parent=bb;corner(t);task.delay(3,function() bb:Destroy() end) end end
end)
local scale=Instance.new("UIScale");scale.Parent=gui