-- Eclipse Arena: server-authoritative collection, settings, gifts and voice lines.
local Players=game:GetService("Players")
local Data=require(script.Parent.DataService)
local Config=require(game:GetService("ReplicatedStorage").Shared.GameConfig)
local S={}
local sodaCooldown,voiceCooldown,giftCooldown,pendingGifts,pendingBySender,emoteCooldown={},{},{},{},{},{}
local emotes={Dance={Name="Dança do Eclipse",Cost=180},Taunt={Name="Provocação Lunar",Cost=220},Power={Name="Pose de Poder",Cost=260},
    Bow={Name="Reverência",Cost=120}}
local skins={
Azure={Name="Aurora Azul",Cost=350,Color=Color3.fromRGB(70,155,255)},
Rose={Name="Rosa Crepuscular",Cost=450,Color=Color3.fromRGB(245,115,170)},
Mint={Name="Menta Astral",Cost=500,Color=Color3.fromRGB(100,220,180)},
Gold={Name="Ouro Solar",Cost=800,Color=Color3.fromRGB(255,205,85)}
}
local flashes={Nova={Name="Nova de Vitória",Cost=300},Petals={Name="Chuva de Pétalas",Cost=400},Comet={Name="Cometa Final",Cost=650}}
local phrases={"Você não passa do eclipse!","Domínio liberado!","A noite está do meu lado!","Seu próximo passo será o último!",
    "A luz ainda não venceu!","Meu brilho encerra esta batalha!","A arena reconhece meu poder!"}

-- Original cosmetic assets and equipment helpers.

local function tell(r,p,msg) r:FireClient(p,"Message",msg)
end

local function syncCollection(r,p,d)
    r:FireClient(p,"CollectionData",{titles=d.OwnedTitles,emotes=d.OwnedEmotes,skins=d.OwnedSkins,flashes=d.OwnedFlashes,
        equippedTitle=d.EquippedTitle,equippedEmote=d.EquippedEmote,equippedSkin=d.EquippedSkin,equippedFlash=d.EquippedFlash})
end

local function syncCoins(p,d) local ls=p:FindFirstChild("leaderstats")
    local c=ls and ls:FindFirstChild("Coins")
    if c then
        c.Value=d.Coins
    end
end

local function catalog(category)
    if category=="Emote" then
        return emotes,"OwnedEmotes"
    end
    if category=="Skin" then
        return skins,"OwnedSkins"
    end
    if category=="Flash" then
        return flashes,"OwnedFlashes"
    end
    if category=="Title" then
        return Config.Cosmetics.Titles,"OwnedTitles"
    end
end

local function titleItem(id) for _,v in ipairs(Config.Cosmetics.Titles) do
        if v.Id==id then
            return v
        end
    end
end

local function owns(d,field,id) return table.find(d[field],id)~=nil
end

local function setTitleVisual(p,id)
    local ch=p.Character
    local head=ch and ch:FindFirstChild("Head")
    if not head then
        return
    end
    local old=head:FindFirstChild("EclipseTitle")
    if old then
        old:Destroy()
    end
    local it=titleItem(id)
    local bb=Instance.new("BillboardGui")
    bb.Name="EclipseTitle"
    bb.Size=UDim2.fromOffset(150,20)
    bb.StudsOffset=Vector3.new(0,3.35,0)
    bb.MaxDistance=70
    bb.Parent=head
    local t=Instance.new("TextLabel")
    t.Size=UDim2.fromScale(1,1)
    t.BackgroundTransparency=1
    t.Text=(p:GetAttribute("IsVIP") and "VIP • " or "")..(it and it.Name or "Novato")
    t.TextColor3=p:GetAttribute("IsVIP") and Color3.fromRGB(255,215,95) or (it and it.Color or Color3.new(1,1,1))
    t.TextStrokeTransparency=.5
    t.Font=Enum.Font.GothamBold
    t.TextSize=11
    t.Parent=bb
    p:SetAttribute("EquippedTitle",id)
end

function S.GetSkinColor(id) local item=skins[id]
    return item and item.Color or nil
end

function S.ApplyEquippedTitle(p) local d=Data.Get(p)
    if d then
        setTitleVisual(p,d.EquippedTitle)
    end
end

function S.SyncAchievements(p,remote)
    local d=Data.Get(p)
    if not d then
        return
    end
    local changed=false
    for _,it in ipairs(Config.Cosmetics.Titles) do
        if it.RequiredKOs and d.KOs>=it.RequiredKOs and not owns(d,"OwnedTitles",it.Id) then
            table.insert(d.OwnedTitles,it.Id)
            changed=true
            tell(remote,p,"Título desbloqueado: "..it.Name.." • Coleção > Títulos")
            remote:FireClient(p,"TitleUnlocked",it.Id,it.Name)
        end
    end
    if changed then
        syncCollection(remote,p,d)
    end
end

function S.AwardKO(p,remote)
    local d=Data.Get(p)
    if not d then
        return
    end
    S.SyncAchievements(p,remote)
    local flash=d.EquippedFlash
    if flash~="" and flashes[flash] then
        remote:FireAllClients("VictoryFlash",p.UserId,flash)
    end
end
local remoteSkinRefresh

local function setOwned(p,d,category,id)
    local cat,field=catalog(category)
    local item
    if category=="Title" then
        item=titleItem(id)
    else item=cat and cat[id]
    end
    if not item or not owns(d,field,id) then
        return false
    end
    local equipField=({Emote="EquippedEmote",Skin="EquippedSkin",Flash="EquippedFlash",Title="EquippedTitle"})[category]
    d[equipField]=id
    if category=="Title" then
        setTitleVisual(p,id)
    end
    if category=="Skin" then
        p:SetAttribute("EquippedSkin",id)
        remoteSkinRefresh(p)
    end
    return true
end
remoteSkinRefresh=function(p) p:SetAttribute("EclipseRefreshAppearance",(p:GetAttribute("EclipseRefreshAppearance") or 0)+1)
end
local settingsBoolean={damage=true,shake=true,auto=true,shadows=true,smoke=true,stats=true,invert=true,gravity=true,sunset=true,dark=true,
    rain=true}
local settingsNumber={scale={.75,1.35},sfx={0,1},music={0,1},combat={0,1}}

function S.Handle(p,k,v,r)
    local d=Data.Get(p)
    if not d then
        return
    end
    if k=="RequestMenuData" then
        r:FireClient(p,"ClientSettings",d.Settings)
        syncCollection(r,p,d)
    elseif k=="CollectionBuy" then
        local cat,field=catalog(v.category)
        local item=v.category=="Title" and titleItem(v.id) or cat and cat[v.id]
        if not item or v.category=="Title" and item.RequiredKOs then
            return
        end
        if owns(d,field,v.id) then
            tell(r,p,"Você já possui esse item.")
            return
        end
        if d.Coins<item.Cost then
            tell(r,p,"Moedas insuficientes.")
            return
        end
        d.Coins-=item.Cost
        table.insert(d[field],v.id)
        syncCoins(p,d)
        syncCollection(r,p,d)
        tell(r,p,"Adquirido: "..item.Name)
    elseif k=="CollectionEquip" then
        if not setOwned(p,d,v.category,v.id) then
            tell(r,p,"Item ainda não desbloqueado.")
            return
        end
        syncCollection(r,p,d)
        tell(r,p,"Equipado com sucesso.")
    elseif k=="PlayEmote" then
        if not owns(d,"OwnedEmotes",v.id) or not emotes[v.id] then
            return
        end
        local now=os.clock()
        if emoteCooldown[p] and now-emoteCooldown[p]<2 then
            return
        end
        emoteCooldown[p]=now
        r:FireAllClients("PlayEmote",p.UserId,v.id)
    elseif k=="UseSoda" then
        local now=os.clock()
        if sodaCooldown[p] and now-sodaCooldown[p]<45 then
            tell(r,p,"Refrigerante em recarga.")
            return
        end
        local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        if not h or h.Health<=0 or h.Health>=h.MaxHealth then
            tell(r,p,"Não é possível usar agora.")
            return
        end
        sodaCooldown[p]=now
        h.Health=math.min(h.MaxHealth,h.Health+18)
        tell(r,p,"Refrigerante entregue: +18 HP.")
    elseif k=="BuySoda" then
        local now=os.clock()
        if sodaCooldown[p] and now-sodaCooldown[p]<45 then
            tell(r,p,"Máquina em recarga: aguarde.")
            return
        end
        local h=p.Character and p.Character:FindFirstChildOfClass("Humanoid")
        local price=Config.VendingSodaCost or 35
        if not h or h.Health<=0 or h.Health>=h.MaxHealth then
            tell(r,p,"Você não precisa de refrigerante agora.")
            return
        end
        if d.Coins<price then
            tell(r,p,"Moedas insuficientes: são necessárias "..price..".")
            return
        end
        d.Coins-=price
        sodaCooldown[p]=now
        h.Health=math.min(h.MaxHealth,h.Health+18)
        syncCoins(p,d)
        tell(r,p,"Refrigerante comprado: -" .. price .. " moedas • +18 HP.")
    elseif k=="RandomDrop" then
        if d.Coins<250 then
            tell(r,p,"São necessárias 250 moedas.")
            return
        end
        local options={}
        local wanted=v.category
        if not wanted or wanted=="Emote" then
            for id in pairs(emotes) do
                if not owns(d,"OwnedEmotes",id) then
                    table.insert(options,{"Emote",id})
                end
            end
        end
        if not wanted or wanted=="Skin" then
            for id in pairs(skins) do
                if not owns(d,"OwnedSkins",id) then
                    table.insert(options,{"Skin",id})
                end
            end
        end
        if not wanted or wanted=="Flash" then
            for id in pairs(flashes) do
                if not owns(d,"OwnedFlashes",id) then
                    table.insert(options,{"Flash",id})
                end
            end
        end
        if #options==0 then
            tell(r,p,"Você já possui todos os itens desta entrega.")
            return
        end
        local pick=options[math.random(1,#options)]
        local _,field=catalog(pick[1])
        d.Coins-=250
        table.insert(d[field],pick[2])
        syncCoins(p,d)
        syncCollection(r,p,d)
        tell(r,p,"Entrega surpresa: "..pick[2])
    elseif k=="SaveSettings" then
        if typeof(v.settings)~="table" then
            return
        end
        for key in pairs(settingsBoolean) do
            if typeof(v.settings[key])=="boolean" then
                d.Settings[key]=v.settings[key]
            end
        end
        for key,bounds in pairs(settingsNumber) do
            local n=v.settings[key]
            if typeof(n)=="number" and n==n then
                d.Settings[key]=math.clamp(n,bounds[1],bounds[2])
            end
        end
        r:FireClient(p,"ClientSettings",d.Settings)
    elseif k=="GiftOffer" then
        local now=os.clock()
        if giftCooldown[p] and now-giftCooldown[p]<12 then
            tell(r,p,"Aguarde antes de enviar outro presente.")
            return
        end
        local target=Players:GetPlayerByUserId(v.target)
        local amount=math.floor(tonumber(v.amount) or 0)
        local category=v.category or "Coins"
        local id=v.id
        if pendingBySender[p] and pendingBySender[p].expires>now then
            tell(r,p,"Você já tem um presente aguardando resposta.")
            return
        end
        if target and pendingGifts[target] and pendingGifts[target].expires<=now then
            local expired=pendingGifts[target]
            pendingGifts[target]=nil
            if pendingBySender[expired.from]==expired then
                pendingBySender[expired.from]=nil
            end
        end
        if not target or not Data.Get(target) or target==p or pendingGifts[target] or (giftCooldown[p] and now-giftCooldown[p]<12) then
            tell(r,p,"Destinatário indisponível.")
            return
        end
        if category=="Coins" then
            local td=Data.Get(target)
            if amount<1 or amount>1000 or d.Coins<amount or not td or td.Coins+amount>Config.MaxCoins then
                tell(r,p,"Quantidade inválida, saldo insuficiente ou destinatário no limite de moedas.")
                return
            end
        else
            local _,field=catalog(category)
            if not field or typeof(id)~="string" or #id>32 or (category=="Title" and id=="Rookie") or not owns(d,field,id) then
                tell(r,p,"Item não disponível para presente.")
                return
            end
            local td=Data.Get(target)
            if not td or owns(td,field,id) then
                tell(r,p,"O destinatário já possui este item.")
                return
            end
        end
        giftCooldown[p]=now
        pendingGifts[target]={from=p,category=category,id=id,amount=amount,expires=now+25}
        pendingBySender[p]=pendingGifts[target]
        r:FireClient(target,"GiftOffer",p.UserId,p.DisplayName,category=="Coins" and amount or id,category)
        tell(r,p,"Pedido de presente enviado. Aguardando confirmação.")
    elseif k=="GiftAccept" or k=="GiftDecline" then
        local offer=pendingGifts[p]
        if not offer then
            return
        end
        pendingGifts[p]=nil
        if pendingBySender[offer.from]==offer then
            pendingBySender[offer.from]=nil
        end
        if k=="GiftDecline" then
            tell(r,offer.from,"Presente recusado.")
            return
        end
        local from=offer.from
        local fd=from and from.Parent and Data.Get(from)
        if os.clock()>offer.expires or not fd then
            tell(r,p,"Pedido expirado.")
            return
        end
        if offer.category=="Coins" then
            if fd.Coins<offer.amount or d.Coins+offer.amount>Config.MaxCoins then
                tell(r,p,"Saldo mudou ou destinatário atingiu o limite; presente cancelado.")
                return
            end
            fd.Coins-=offer.amount
            d.Coins=math.min(Config.MaxCoins,d.Coins+offer.amount)
            syncCoins(from,fd)
            syncCoins(p,d)
        else
            local _,field=catalog(offer.category)
            if not field or not owns(fd,field,offer.id) or owns(d,field,offer.id) then
                tell(r,p,"Item não pode mais ser transferido.")
                return
            end
            table.remove(fd[field],table.find(fd[field],offer.id))
            table.insert(d[field],offer.id)
            if offer.category=="Title" and fd.EquippedTitle==offer.id then
                fd.EquippedTitle="Rookie"
                S.ApplyEquippedTitle(from)
            end
            if offer.category=="Skin" and fd.EquippedSkin==offer.id then
                fd.EquippedSkin=""
                from:SetAttribute("EquippedSkin","")
                remoteSkinRefresh(from)
            end
            if offer.category=="Emote" and fd.EquippedEmote==offer.id then
                fd.EquippedEmote=""
            end
            if offer.category=="Flash" and fd.EquippedFlash==offer.id then
                fd.EquippedFlash=""
            end
        end
        syncCollection(r,p,d)
        syncCollection(r,from,fd)
        tell(r,p,"Presente recebido!")
        tell(r,from,"Presente entregue com sucesso.")
    elseif k=="VoiceLine" then
        local now=os.clock()
        if voiceCooldown[p] and now-voiceCooldown[p]<8 then
            return
        end
        local rawIndex=tonumber(v.index) or 1
        if rawIndex~=rawIndex or rawIndex==math.huge or rawIndex==-math.huge then
            return
        end
        local index=math.clamp(math.floor(rawIndex),1,#phrases)
        voiceCooldown[p]=now
        r:FireAllClients("VoiceLine",p.UserId,phrases[index])
    end
end
Players.PlayerRemoving:Connect(function(p)
    sodaCooldown[p]=nil
    voiceCooldown[p]=nil
    giftCooldown[p]=nil
    emoteCooldown[p]=nil
    local ownOffer=pendingGifts[p]
    if ownOffer and pendingBySender[ownOffer.from]==ownOffer then
        pendingBySender[ownOffer.from]=nil
    end
    pendingGifts[p]=nil
    pendingBySender[p]=nil
    for target,offer in pairs(pendingGifts) do
        if offer.from==p then
            pendingGifts[target]=nil
        end
    end
end)
return S
