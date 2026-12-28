-- Applies a short physics knockdown with token-based recovery.
local Ragdoll = {}

-- Temporarily places a living Humanoid in physics state.
function Ragdoll.Apply(character, duration)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return
    end

    local token = (character:GetAttribute("RagdollToken") or 0) + 1
    character:SetAttribute("RagdollToken", token)
    humanoid.PlatformStand = true
    character:SetAttribute("Ragdolled", true)
    humanoid:ChangeState(Enum.HumanoidStateType.Physics)

    task.delay(duration or 0.65, function()
        if character.Parent and character:GetAttribute("RagdollToken") == token and humanoid.Health > 0 then
            humanoid.PlatformStand = false
            character:SetAttribute("Ragdolled", false)
            humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end)
end

-- Cancels a knockdown immediately after the server spends an evasion charge.
function Ragdoll.Cancel(character)
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not humanoid or humanoid.Health <= 0 then
        return false
    end

    character:SetAttribute("RagdollToken", (character:GetAttribute("RagdollToken") or 0) + 1)
    character:SetAttribute("Ragdolled", false)
    humanoid.PlatformStand = false
    humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
    return true
end

return Ragdoll
