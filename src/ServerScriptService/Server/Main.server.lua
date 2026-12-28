local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Config=require(ReplicatedStorage.Shared.GameConfig)
local DataService=require(script.Parent.DataService)
local ArenaBuilder=require(script.Parent.ArenaBuilder)
local Combat=require(script.Parent.CombatService)
ArenaBuilder.Build()
local remotes=Instance.new("Folder");remotes.Name="EclipseRemotes";remotes.Parent=ReplicatedStorage
local action=Instance.new("RemoteEvent");action.Name="Action";action.Parent=remotes
local notify=Instance.new("RemoteEvent");notify.Name="Notify";notify.Parent=remotes
local function stats(p,d) local f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p;for _,n in ipairs({"KOs","Deaths","Coins"}) do local v=Instance.new("IntValue");v.Name=n;v.Value=d[n];v.Parent=f end end
local function title(p,c,d) local head=c:FindFirstChild("Head");if not head then return end;local old=head:FindFirstChild("EclipseTitle");if old then old:Destroy() end;local info;for _,it in ipairs(Config.Cosmetics.Titles) do if it.Id==d.EquippedTitle then info=it end end;if not info then return end;local g=Instance.new("BillboardGui");g.Name="EclipseTitle";g.Size=UDim2.fromOffset(180,30);g.StudsOffset=Vector3.new(0,2.8,0);g.AlwaysOnTop=true;g.Parent=head;local l=Instance.new("TextLabel");l.Size=UDim2.fromScale(1,1);l.BackgroundTransparency=1;l.Text=info.Name;l.TextColor3=info.Color;l.TextStrokeTransparency=0.3;l.Font=Enum.Font.GothamBold;l.TextScaled=true;l.Parent=g end
Players.PlayerAdded:Connect(function(p) local d=DataService.Load(p);p:SetAttribute("SelectedCharacter",d.Character);p:SetAttribute("DataReady",true);stats(p,d);p.CharacterAdded:Connect(function(c) c:SetAttribute("Awakening",0);c:SetAttribute("Blocking",false);task.wait(0.35);title(p,c,d);local h=c:FindFirstChildOfClass("Humanoid");if h then h.Died:Connect(function() d.Deaths+=1;local st=p:FindFirstChild("leaderstats");if st then st.Deaths.Value=d.Deaths end end) end end) end)
action.OnServerEvent:Connect(function(p,kind,payload) if typeof(kind)~="string" or typeof(payload)~="table" then return end;local d=DataService.Get(p);if kind=="SelectCharacter" then if d and typeof(payload.id)=="string" and Config.Characters[payload.id] then d.Character=payload.id;p:SetAttribute("SelectedCharacter",payload.id);notify:FireClient(p,"Selected",payload.id) end;return end
 if kind=="BuyCosmetic" or kind=="EquipTitle" then if not d then return end;if typeof(payload.id)~="string" then return end;for _,it in ipairs(Config.Cosmetics.Titles) do if it.Id==payload.id then if kind=="BuyCosmetic" then if not table.find(d.OwnedTitles,it.Id) and d.Coins>=it.Cost then d.Coins-=it.Cost;table.insert(d.OwnedTitles,it.Id);d.EquippedTitle=it.Id;if p.Character then title(p,p.Character,d) end;local st=p:FindFirstChild("leaderstats");if st then st.Coins.Value=d.Coins end;notify:FireClient(p,"Message","Comprado e equipado: "..it.Name) end elseif table.find(d.OwnedTitles,it.Id) then d.EquippedTitle=it.Id;if p.Character then title(p,p.Character,d) end end;break end end;return end
 Combat.Handle(p,kind,payload,notify)
end)
task.spawn(function() while true do for n=Config.IntermissionDuration,1,-1 do notify:FireAllClients("Round","Próxima rodada em "..n);task.wait(1) end
  for _,p in ipairs(Players:GetPlayers()) do p:SetAttribute("RoundKOs",0) end
  notify:FireAllClients("Round","RODADA INICIADA • FFA")
  for n=Config.RoundDuration,1,-1 do notify:FireAllClients("Timer",n);task.wait(1) end
  local winner,best=nil,-1;for _,p in ipairs(Players:GetPlayers()) do local k=p:GetAttribute("RoundKOs") or 0;if k>best then winner,best=p,k end end
  notify:FireAllClients("Winner",winner and winner.Name or "Sem vencedor",math.max(best,0));task.wait(7)
 end end)
game:BindToClose(function() for _,p in ipairs(Players:GetPlayers()) do DataService.Save(p) end end)