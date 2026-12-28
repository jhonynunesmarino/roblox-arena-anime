local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Debris=game:GetService("Debris")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local Ragdoll=require(script.Parent.Ragdoll)
local Combat={}
local states={}

local function stateFor(player)
    states[player]=states[player] or {lastM1=0,combo=0,comboAt=0,dashAt=0,block=false,cooldowns={},awakeningUntil=0,rateAt=os.clock(),rateCount=0}
    return states[player]
end
local function characterParts(player)
    local char=player.Character
    if not char then return end
    local root=char:FindFirstChild("HumanoidRootPart")
    local hum=char:FindFirstChildOfClass("Humanoid")
    if not root or not hum or hum.Health<=0 then return end
    return char,root,hum
end
local function validTarget(attacker,model)
    if not model or model==attacker.Character then return end
    local hum=model:FindFirstChildOfClass("Humanoid")
    local root=model:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health<=0 then return end
    local targetPlayer=Players:GetPlayerFromCharacter(model)
    if targetPlayer==attacker then return end
    return hum,root,targetPlayer
end
local function emitBurst(position,color,size)
    local orb=Instance.new("Part")
    orb.Shape=Enum.PartType.Ball; orb.Anchored=true; orb.CanCollide=false
    orb.Material=Enum.Material.Neon; orb.Color=color; orb.Transparency=0.35
    orb.Size=Vector3.new(size,size,size); orb.CFrame=CFrame.new(position); orb.Parent=workspace
    Debris:AddItem(orb,0.25)
end
local function damage(attacker,model,amount,knockback,ragdollTime)
    local hum,root,targetPlayer=validTarget(attacker,model)
    if not hum then return false end
    local attackerRoot=attacker.Character and attacker.Character:FindFirstChild("HumanoidRootPart")
    if not attackerRoot then return false end
    local direction=root.Position-attackerRoot.Position
    if direction.Magnitude>0 then direction=direction.Unit end
    local targetState=targetPlayer and stateFor(targetPlayer)
    local finalDamage=amount
    if targetState and targetState.block and root.CFrame.LookVector:Dot(-direction)>0.15 then
        finalDamage*=Config.BlockDamageMultiplier
    end
    local attackerState=stateFor(attacker)
    if os.clock()<attackerState.awakeningUntil then
        local charData=Config.Characters[attacker:GetAttribute("SelectedCharacter") or "Kael"]
        finalDamage*=charData.Awakening.DamageMultiplier
    end
    hum:TakeDamage(finalDamage)
    Combat.AddAwakening(attacker,math.max(1,math.floor(finalDamage*0.7)))
    if knockback and knockback>0 then root.AssemblyLinearVelocity=direction*knockback+Vector3.new(0,knockback*0.22,0) end
    if ragdollTime then Ragdoll.Apply(model,ragdollTime) end
    emitBurst(root.Position,Color3.fromRGB(105,190,255),2.4)
    if hum.Health<=0 and attacker:GetAttribute("DataReady") then
        local ds=require(script.Parent.DataService).Get(attacker)
        if ds then ds.KOs+=1; ds.Coins=math.min(Config.MaxCoins,ds.Coins+25) end
        local stats=attacker:FindFirstChild("leaderstats")
        if stats then stats.KOs.Value+=1; stats.Coins.Value+=25 end
    end
    return true
end
local function targetsInBox(attacker,cframe,size)
    local params=OverlapParams.new()
    params.FilterType=Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances={attacker.Character}
    local seen={}
    for _,part in ipairs(workspace:GetPartBoundsInBox(cframe,size,params)) do
        local model=part:FindFirstAncestorOfClass("Model")
        if model and not seen[model] and validTarget(attacker,model) then seen[model]=true end
    end
    local list={}
    for model in pairs(seen) do table.insert(list,model) end
    return list
end
local function targetsInRadius(attacker,center,radius)
    local result={}
    for _,player in ipairs(Players:GetPlayers()) do
        if player~=attacker and player.Character then
            local root=player.Character:FindFirstChild("HumanoidRootPart")
            if root and (root.Position-center).Magnitude<=radius then table.insert(result,player.Character) end
        end
    end
    return result
end
local function allowRate(player)
    local s=stateFor(player); local now=os.clock()
    if now-s.rateAt>Config.RemoteWindow then s.rateAt=now; s.rateCount=0 end
    s.rateCount+=1
    return s.rateCount<=Config.RemoteRate*Config.RemoteWindow
end
function Combat.Handle(player,action,payload,remote)
    if typeof(action)~="string" or typeof(payload)~="table" or not allowRate(player) then return end
    local char,root,hum=characterParts(player)
    if not char then return end
    local s=stateFor(player)
    local selected=player:GetAttribute("SelectedCharacter") or "Kael"
    local kit=Config.Characters[selected] or Config.Characters.Kael
    if action=="Block" then
        s.block=payload.enabled==true; char:SetAttribute("Blocking",s.block); return
    elseif action=="M1" then
        local now=os.clock()
        if now-s.lastM1<Config.M1Cooldown or s.block then return end
        s.lastM1=now
        if now-s.comboAt>Config.ComboReset then s.combo=0 end
        s.combo=(s.combo%Config.MaxCombo)+1; s.comboAt=now
        for _,target in ipairs(targetsInBox(player,root.CFrame*CFrame.new(0,0,-4.5),Vector3.new(7,6,9))) do
            damage(player,target,kit.M1Damage+(s.combo==4 and 4 or 0),s.combo==4 and 55 or 18,s.combo==4 and 0.9 or nil)
        end
        remote:FireClient(player,"Combo",s.combo)
    elseif action=="Dash" then
        if os.clock()-s.dashAt<Config.DashCooldown or s.block then return end
        s.dashAt=os.clock()
        local direction=root.CFrame.LookVector
        root.AssemblyLinearVelocity=Vector3.new(direction.X*78,math.max(root.AssemblyLinearVelocity.Y,8),direction.Z*78)
        emitBurst(root.Position,Color3.fromRGB(125,210,255),3)
    elseif action=="Skill" then
        local index=tonumber(payload.slot)
        if not index or index%1~=0 or index<1 or index>4 or s.block then return end
        local skill=kit.Skills[index]
        if not skill then return end
        local now=os.clock()
        if now-(s.cooldowns[index] or 0)<skill.Cooldown then return end
        s.cooldowns[index]=now
        if skill.Shape=="Heal" then
            hum.Health=math.min(hum.MaxHealth,hum.Health+skill.Heal)
            emitBurst(root.Position,Color3.fromRGB(255,195,80),8); return
        elseif skill.Shape=="Projectile" then
            local origin=root.Position+root.CFrame.LookVector*4
            local rayParams=RaycastParams.new()
            rayParams.FilterType=Enum.RaycastFilterType.Exclude
            rayParams.FilterDescendantsInstances={char}
            local ray=workspace:Raycast(origin,root.CFrame.LookVector*skill.Range,rayParams)
            local point=ray and ray.Position or (origin+root.CFrame.LookVector*skill.Range)
            emitBurst(point,Color3.fromRGB(100,185,255),6)
            for _,target in ipairs(targetsInRadius(player,point,7)) do damage(player,target,skill.Damage,skill.Knockback,0.7) end
        elseif skill.Shape=="Box" then
            local hitCF=root.CFrame*CFrame.new(0,0,-skill.Range/2)
            for _,target in ipairs(targetsInBox(player,hitCF,skill.Size)) do damage(player,target,skill.Damage,skill.Knockback,0.8) end
            emitBurst(hitCF.Position,Color3.fromRGB(120,180,255),5)
        elseif skill.Shape=="Radius" then
            emitBurst(root.Position,Color3.fromRGB(255,185,80),skill.Radius)
            for _,target in ipairs(targetsInRadius(player,root.Position,skill.Radius)) do damage(player,target,skill.Damage,skill.Knockback,0.85) end
        end
    elseif action=="Awaken" then
        if s.block or os.clock()<s.awakeningUntil then return end
        if (char:GetAttribute("Awakening") or 0)<Config.AwakeningThreshold then return end
        char:SetAttribute("Awakening",0)
        s.awakeningUntil=os.clock()+kit.Awakening.Duration
        emitBurst(root.Position,Color3.fromRGB(255,220,110),16)
        remote:FireClient(player,"Awakened",kit.Awakening.Name)
    end
end
function Combat.AddAwakening(player,amount)
    local char=player.Character
    if not char then return end
    char:SetAttribute("Awakening",math.min(Config.AwakeningThreshold,(char:GetAttribute("Awakening") or 0)+amount))
end
Players.PlayerRemoving:Connect(function(player) states[player]=nil end)
return Combat
