local Players=game:GetService("Players")
local Data=require(script.Parent.DataService)
local S={}
local cooldown={}
local emotes={Dance={Name="Dança do Eclipse",Cost=180},Taunt={Name="Provocação Lunar",Cost=220},Power={Name="Pose de Poder",Cost=260},Bow={Name="Reverência",Cost=120}}
local skins={Azure={Name="Aurora Azul",Cost=350},Rose={Name="Rosa Crepuscular",Cost=450},Mint={Name="Menta Astral",Cost=500},Gold={Name="Ouro Solar",Cost=800}}
local flashes={Nova={Name="Nova de Vitória",Cost=300},Petals={Name="Chuva de Pétalas",Cost=400},Comet={Name="Cometa Final",Cost=650}}
local phrases={"Você não passa do eclipse!","Domínio liberado!","A noite está do meu lado!","Seu próximo passo será o último!","A luz ainda não venceu!"}
local function tell(r,p,s) r:FireClient(p,"Message",s) end
function S.Handle(p,k,v,r)
 local d=Data.Get(p);if not d then return end
 if k=="CollectionBuy" then
  local cat=v.category;local catalog=cat=="Emote" and emotes or cat=="Skin" and skins or cat=="Flash" and flashes
  local item=catalog and catalog[v.id];local field=cat=="Emote" and "OwnedEmotes" or cat=="Skin" and "OwnedSkins" or "OwnedFlashes"
  if not item then return end
  if table.find(d[field],v.id) then tell(r,p,"Você já possui esse item.");return end
  if d.Coins<item.Cost then tell(r,p,"Moedas insuficientes.");return end
  d.Coins-=item.Cost;table.insert(d[field],v.id);local ls=p:FindFirstChild("leaderstats");local c=ls and ls:FindFirstChild("Coins");if c then c.Value=d.Coins end;tell(r,p,"Adquirido: "..item.Name)
 elseif k=="CollectionEquip" then
  local f=v.category=="Emote" and {"OwnedEmotes","EquippedEmote"} or v.category=="Skin" and {"OwnedSkins","EquippedSkin"} or v.category=="Flash" and {"OwnedFlashes","EquippedFlash"}
  if f and table.find(d[f[1]],v.id) then d[f[2]]=v.id;tell(r,p,"Item equipado.") end
 elseif k=="PlayEmote" then
  if table.find(d.OwnedEmotes,v.id) and emotes[v.id] then r:FireAllClients("PlayEmote",p.UserId,v.id) end
 elseif k=="UseSoda" then
  local now=os.clock();if now-(cooldown[p] or 0)<45 then tell(r,p,"Refrigerante em recarga.");return end
  local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid");if not h or h.Health<=0 or h.Health>=h.MaxHealth then tell(r,p,"Não é possível usar agora.");return end
  cooldown[p]=now;h.Health=math.min(h.MaxHealth,h.Health+18);tell(r,p,"Refrigerante entregue: +18 HP.")
 elseif k=="RandomDrop" then
  if d.Coins<250 then tell(r,p,"São necessárias 250 moedas.");return end
  d.Coins-=250;local choices={{"OwnedEmotes","Dance"},{"OwnedSkins","Azure"},{"OwnedFlashes","Nova"}};local pick=choices[math.random(1,#choices)]
  if not table.find(d[pick[1]],pick[2]) then table.insert(d[pick[1]],pick[2]) end
  local ls=p:FindFirstChild("leaderstats");local c=ls and ls:FindFirstChild("Coins");if c then c.Value=d.Coins end;tell(r,p,"Entrega surpresa: "..pick[2])
 elseif k=="GiftOffer" then
  local target=Players:GetPlayerByUserId(v.target);local amount=math.floor(v.amount)
  if not target or target==p or amount<1 or amount>1000 or d.Coins<amount or target:GetAttribute("GiftPending") then tell(r,p,"Presente indisponível.");return end
  target:SetAttribute("GiftPending",true);target:SetAttribute("GiftFrom",p.UserId);target:SetAttribute("GiftAmount",amount);tell(r,p,"Pedido enviado.");r:FireClient(target,"GiftOffer",p.UserId,p.DisplayName,amount)
 elseif k=="GiftAccept" then
  local from=Players:GetPlayerByUserId(p:GetAttribute("GiftFrom") or 0);local amount=p:GetAttribute("GiftAmount") or 0;p:SetAttribute("GiftPending",false);p:SetAttribute("GiftFrom",nil);p:SetAttribute("GiftAmount",nil)
  local fd=from and Data.Get(from);if not fd or amount<1 or fd.Coins<amount then tell(r,p,"Presente expirado.");return end
  fd.Coins-=amount;d.Coins=math.min(2000000,d.Coins+amount)
  for _,pl in ipairs({from,p}) do local pr=Data.Get(pl);local ls=pl:FindFirstChild("leaderstats");local c=ls and ls:FindFirstChild("Coins");if c and pr then c.Value=pr.Coins end end
  tell(r,p,"Presente recebido!");tell(r,from,"Presente entregue.")
 elseif k=="VoiceLine" then
  local now=os.clock();if now-(cooldown[p.."voice"] or 0)<8 then return end;cooldown[p.."voice"]=now
  r:FireAllClients("VoiceLine",p.UserId,phrases[math.clamp(math.floor(v.index),1,#phrases)])
 end
end
Players.PlayerRemoving:Connect(function(p) cooldown[p]=nil end)
return S