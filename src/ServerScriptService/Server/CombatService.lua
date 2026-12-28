local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local Ragdoll=require(script.Parent.Ragdoll)
local Combat={};local states={}
local function stateFor(p) states[p]=states[p] or {lastM1=0,combo=0,comboAt=0,dashAt=0,block=false,blockAt=0,cooldowns={},awakeningUntil=0,rateAt=os.clock(),rateCount=0,stunnedUntil=0};return states[p] end
local function parts(p) local c=p.Character;if not c then return end;local r=c:FindFirstChild("HumanoidRootPart");local h=c:FindFirstChildOfClass("Humanoid");if not r or not h or h.Health<=0 then return end;return c,r,h end
local function valid(a,m) if not m or m==a.Character then return end;local h=m:FindFirstChildOfClass("Humanoid");local r=m:FindFirstChild("HumanoidRootPart");if not h or not r or h.Health<=0 then return end;local tp=Players:GetPlayerFromCharacter(m);if tp==a then return end;return h,r,tp end
local function fx(remote,kind,pos,color,size,duration) remote:FireAllClients("FX",kind,pos,color,size,duration or 0.25) end
local function burst(remote,pos,color,size) fx(remote,"Burst",pos,color,size,0.3) end
local function targetsBox(a,cf,size) local op=OverlapParams.new();op.FilterType=Enum.RaycastFilterType.Exclude;op.FilterDescendantsInstances={a.Character};local seen={};for _,pt in ipairs(workspace:GetPartBoundsInBox(cf,size,op)) do local m=pt:FindFirstAncestorOfClass("Model");if m and not seen[m] and valid(a,m) then seen[m]=true end end;local out={};for m in pairs(seen) do table.insert(out,m) end;return out end
local function targetsRadius(a,center,radius) local out={};for _,p in ipairs(Players:GetPlayers()) do if p~=a and p.Character then local r=p.Character:FindFirstChild("HumanoidRootPart");if r and (r.Position-center).Magnitude<=radius then table.insert(out,p.Character) end end end;return out end
local function awardKO(a) if not a:GetAttribute("DataReady") then return end;local ds=require(script.Parent.DataService).Get(a);if ds then ds.KOs+=1;ds.Coins=math.min(Config.MaxCoins,ds.Coins+25) end;a:SetAttribute("RoundKOs",(a:GetAttribute("RoundKOs") or 0)+1);local st=a:FindFirstChild("leaderstats");if st then st.KOs.Value+=1;st.Coins.Value+=25 end end
local function damage(a,m,amount,kb,rag,remote)
 local h,r,tp=valid(a,m);if not h then return false end;local ar=a.Character and a.Character:FindFirstChild("HumanoidRootPart");if not ar then return false end
 local delta=r.Position-ar.Position;local dir=delta.Magnitude>0 and delta.Unit or ar.CFrame.LookVector;local ts=tp and stateFor(tp);local final=amount
 if ts and ts.block and r.CFrame.LookVector:Dot(-dir)>0.1 then
  if os.clock()-ts.blockAt<=Config.ParryWindow then local as=stateFor(a);as.stunnedUntil=os.clock()+0.75;final=0;burst(remote,r.Position,Color3.fromRGB(255,245,150),8);remote:FireClient(tp,"Parry");remote:FireClient(a,"Parried")
  else final*=Config.BlockDamageMultiplier end
 end
 local s=stateFor(a);if os.clock()<s.awakeningUntil then local kit=Config.Characters[a:GetAttribute("SelectedCharacter") or "Kael"];final*=kit.Awakening.DamageMultiplier end
 if final>0 then h:TakeDamage(final);Combat.AddAwakening(a,math.max(1,math.floor(final*0.65))) end
 if kb and kb>0 and final>0 then r.AssemblyLinearVelocity=dir*kb+Vector3.new(0,kb*0.2,0) end
 if rag and final>0 then Ragdoll.Apply(m,rag) end
 burst(remote,r.Position,Color3.fromRGB(115,195,255),3.2)
 if h.Health<=0 then awardKO(a) end
 return true
end
local function rateOK(p) local s=stateFor(p);local n=os.clock();if n-s.rateAt>Config.RemoteWindow then s.rateAt=n;s.rateCount=0 end;s.rateCount+=1;return s.rateCount<=Config.RemoteRate*Config.RemoteWindow end
function Combat.Handle(p,action,payload,remote)
 if typeof(action)~="string" or typeof(payload)~="table" or not rateOK(p) then return end
 local char,root,hum=parts(p);if not char then return end;local s=stateFor(p);local now=os.clock();if now<s.stunnedUntil then return end
 local id=p:GetAttribute("SelectedCharacter") or "Kael";local kit=Config.Characters[id] or Config.Characters.Kael
 if action=="Block" then local enabled=payload.enabled==true;if enabled and not s.block then s.blockAt=now end;s.block=enabled;char:SetAttribute("Blocking",enabled);return
 elseif action=="M1" then
  if now-s.lastM1<Config.M1Cooldown or s.block then return end;s.lastM1=now;if now-s.comboAt>Config.ComboReset then s.combo=0 end;s.combo=s.combo%4+1;s.comboAt=now
  local hits=0;for _,m in ipairs(targetsBox(p,root.CFrame*CFrame.new(0,0,-4.7),Vector3.new(8,6,10))) do if damage(p,m,kit.M1Damage+(s.combo==4 and 5 or 0),s.combo==4 and 62 or 16,s.combo==4 and 0.85 or nil,remote) then hits+=1 end end
  remote:FireClient(p,"Combo",s.combo);if hits>0 then fx(remote,"Hitstop",root.Position,kit.Accent,1,0.08) end
 elseif action=="Dash" then
  if now-s.dashAt<Config.DashCooldown or s.block then return end;s.dashAt=now;local v=root.CFrame.LookVector;root.AssemblyLinearVelocity=Vector3.new(v.X*82,math.max(root.AssemblyLinearVelocity.Y,9),v.Z*82);burst(remote,root.Position,kit.Accent,5);remote:FireClient(p,"DashCooldown",Config.DashCooldown)
 elseif action=="Skill" then
  local i=tonumber(payload.slot);if not i or i%1~=0 or i<1 or i>4 or s.block then return end;local skill=kit.Skills[i];if now-(s.cooldowns[i] or 0)<skill.Cooldown then return end;s.cooldowns[i]=now;remote:FireClient(p,"SkillCooldown",i,skill.Cooldown)
  if skill.Shape=="Heal" then hum.Health=math.min(hum.MaxHealth,hum.Health+skill.Heal);burst(remote,root.Position,kit.Accent,10)
  elseif skill.Shape=="Projectile" then local origin=root.Position+root.CFrame.LookVector*4;local rp=RaycastParams.new();rp.FilterType=Enum.RaycastFilterType.Exclude;rp.FilterDescendantsInstances={char};local hit=workspace:Raycast(origin,root.CFrame.LookVector*skill.Range,rp);local point=hit and hit.Position or origin+root.CFrame.LookVector*skill.Range;fx(remote,"Beam",origin,kit.Accent,(point-origin).Magnitude,0.22);burst(remote,point,kit.Accent,8);for _,m in ipairs(targetsRadius(p,point,8)) do damage(p,m,skill.Damage,skill.Knockback,0.7,remote) end
  elseif skill.Shape=="Box" then local cf=root.CFrame*CFrame.new(0,0,-skill.Range/2);fx(remote,"Slash",cf.Position,kit.Accent,skill.Range,0.25);for _,m in ipairs(targetsBox(p,cf,skill.Size)) do damage(p,m,skill.Damage,skill.Knockback,0.8,remote) end
  elseif skill.Shape=="Radius" then fx(remote,"Wave",root.Position,kit.Accent,skill.Radius*2,0.35);for _,m in ipairs(targetsRadius(p,root.Position,skill.Radius)) do damage(p,m,skill.Damage,skill.Knockback,0.8,remote) end end
 elseif action=="Awaken" then
  if s.block or now<s.awakeningUntil or (char:GetAttribute("Awakening") or 0)<Config.AwakeningThreshold then return end;char:SetAttribute("Awakening",0);s.awakeningUntil=now+kit.Awakening.Duration;char:SetAttribute("Awakened",true);burst(remote,root.Position,kit.Accent,20);remote:FireAllClients("AwakeningAura",p.UserId,kit.Accent,kit.Awakening.Duration);remote:FireClient(p,"Awakened",kit.Awakening.Name);task.delay(kit.Awakening.Duration,function() if char.Parent then char:SetAttribute("Awakened",false) end end)
 end
end
function Combat.AddAwakening(p,n) local c=p.Character;if c then c:SetAttribute("Awakening",math.min(Config.AwakeningThreshold,(c:GetAttribute("Awakening") or 0)+n)) end end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
return Combat