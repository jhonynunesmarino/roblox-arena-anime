local Ragdoll = {}
function Ragdoll.Apply(character, duration)
    local humanoid=character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health<=0 then return end
    local token=(character:GetAttribute("RagdollToken") or 0)+1
    character:SetAttribute("RagdollToken",token)
    humanoid.PlatformStand=true
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)
    task.delay(duration or 0.65,function()
        if character.Parent and character:GetAttribute("RagdollToken")==token then
            humanoid.PlatformStand=false
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
end
return Ragdoll
