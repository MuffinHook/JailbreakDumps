local function RagdollSetup(parent)
    local BallSocketConstraint = Instance.new("BallSocketConstraint")

    BallSocketConstraint.Name = "RagdollNeck"
    BallSocketConstraint.Attachment0 = parent.UpperTorso.NeckRigAttachment
    BallSocketConstraint.Attachment1 = parent.Head.NeckRigAttachment
    BallSocketConstraint.LimitsEnabled = true
    BallSocketConstraint.UpperAngle = 45
    BallSocketConstraint.TwistLimitsEnabled = true
    BallSocketConstraint.TwistLowerAngle = -40
    BallSocketConstraint.TwistUpperAngle = 40
    BallSocketConstraint.Enabled = false
    BallSocketConstraint.Parent = parent

    local BallSocketConstraint2 = Instance.new("BallSocketConstraint")

    BallSocketConstraint2.Name = "RagdollWaist"
    BallSocketConstraint2.Attachment0 = parent.LowerTorso.WaistRigAttachment
    BallSocketConstraint2.Attachment1 = parent.UpperTorso.WaistRigAttachment
    BallSocketConstraint2.LimitsEnabled = true
    BallSocketConstraint2.UpperAngle = 5
    BallSocketConstraint2.Enabled = false
    BallSocketConstraint2.Parent = parent

    local HingeConstraint = Instance.new("HingeConstraint")

    HingeConstraint.Name = "RagdollLeftWrist"
    HingeConstraint.Attachment0 = parent.LeftLowerArm.LeftWristRigAttachment
    HingeConstraint.Attachment1 = parent.LeftHand.LeftWristRigAttachment
    HingeConstraint.Enabled = false
    HingeConstraint.Parent = parent

    local HingeConstraint2 = Instance.new("HingeConstraint")

    HingeConstraint2.Name = "RagdollRightWrist"
    HingeConstraint2.Attachment0 = parent.RightLowerArm.RightWristRigAttachment
    HingeConstraint2.Attachment1 = parent.RightHand.RightWristRigAttachment
    HingeConstraint2.Enabled = false
    HingeConstraint2.Parent = parent

    local HingeConstraint3 = Instance.new("HingeConstraint")

    HingeConstraint3.Name = "RagdollLeftKnee"
    HingeConstraint3.Attachment0 = parent.LeftUpperLeg.LeftKneeRigAttachment
    HingeConstraint3.Attachment1 = parent.LeftLowerLeg.LeftKneeRigAttachment
    HingeConstraint3.LimitsEnabled = true
    HingeConstraint3.UpperAngle = 15
    HingeConstraint3.LowerAngle = -45
    HingeConstraint3.Enabled = false
    HingeConstraint3.Parent = parent

    local HingeConstraint4 = Instance.new("HingeConstraint")

    HingeConstraint4.Name = "RagdollRightKnee"
    HingeConstraint4.Attachment0 = parent.RightUpperLeg.RightKneeRigAttachment
    HingeConstraint4.Attachment1 = parent.RightLowerLeg.RightKneeRigAttachment
    HingeConstraint4.LimitsEnabled = true
    HingeConstraint4.UpperAngle = 15
    HingeConstraint4.LowerAngle = -45
    HingeConstraint4.Enabled = false
    HingeConstraint4.Parent = parent

    local HingeConstraint5 = Instance.new("HingeConstraint")

    HingeConstraint5.Name = "RagdollLeftAnkle"
    HingeConstraint5.Attachment0 = parent.LeftLowerLeg.LeftAnkleRigAttachment
    HingeConstraint5.Attachment1 = parent.LeftFoot.LeftAnkleRigAttachment
    HingeConstraint5.LimitsEnabled = true
    HingeConstraint5.UpperAngle = 15
    HingeConstraint5.LowerAngle = -45
    HingeConstraint5.Enabled = false
    HingeConstraint5.Parent = parent

    local HingeConstraint6 = Instance.new("HingeConstraint")

    HingeConstraint6.Name = "RagdollRightAnkle"
    HingeConstraint6.Attachment0 = parent.RightLowerLeg.RightAnkleRigAttachment
    HingeConstraint6.Attachment1 = parent.RightFoot.RightAnkleRigAttachment
    HingeConstraint6.LimitsEnabled = true
    HingeConstraint6.UpperAngle = 15
    HingeConstraint6.LowerAngle = -45
    HingeConstraint6.Enabled = false
    HingeConstraint6.Parent = parent

    local BallSocketConstraint3 = Instance.new("BallSocketConstraint")

    BallSocketConstraint3.Name = "RagdollLeftShoulder"
    BallSocketConstraint3.Attachment0 = parent.UpperTorso.LeftShoulderRigAttachment
    BallSocketConstraint3.Attachment1 = parent.LeftUpperArm.LeftShoulderRigAttachment
    BallSocketConstraint3.Enabled = false
    BallSocketConstraint3.Parent = parent

    local BallSocketConstraint4 = Instance.new("BallSocketConstraint")

    BallSocketConstraint4.Name = "RagdollRightShoulder"
    BallSocketConstraint4.Attachment0 = parent.UpperTorso.RightShoulderRigAttachment
    BallSocketConstraint4.Attachment1 = parent.RightUpperArm.RightShoulderRigAttachment
    BallSocketConstraint4.Enabled = false
    BallSocketConstraint4.Parent = parent

    local BallSocketConstraint5 = Instance.new("BallSocketConstraint")

    BallSocketConstraint5.Name = "RagdollLeftElbow"
    BallSocketConstraint5.Attachment0 = parent.LeftUpperArm.LeftElbowRigAttachment
    BallSocketConstraint5.Attachment1 = parent.LeftLowerArm.LeftElbowRigAttachment
    BallSocketConstraint5.Enabled = false
    BallSocketConstraint5.Parent = parent

    local BallSocketConstraint6 = Instance.new("BallSocketConstraint")

    BallSocketConstraint6.Name = "RagdollRightElbow"
    BallSocketConstraint6.Attachment0 = parent.RightUpperArm.RightElbowRigAttachment
    BallSocketConstraint6.Attachment1 = parent.RightLowerArm.RightElbowRigAttachment
    BallSocketConstraint6.Enabled = false
    BallSocketConstraint6.Parent = parent

    local BallSocketConstraint7 = Instance.new("BallSocketConstraint")

    BallSocketConstraint7.Name = "RagdollLeftHip"
    BallSocketConstraint7.Attachment0 = parent.LowerTorso.LeftHipRigAttachment
    BallSocketConstraint7.Attachment1 = parent.LeftUpperLeg.LeftHipRigAttachment
    BallSocketConstraint7.Enabled = false
    BallSocketConstraint7.Parent = parent

    local BallSocketConstraint8 = Instance.new("BallSocketConstraint")

    BallSocketConstraint8.Name = "RagdollRightHip"
    BallSocketConstraint8.Attachment0 = parent.LowerTorso.RightHipRigAttachment
    BallSocketConstraint8.Attachment1 = parent.RightUpperLeg.RightHipRigAttachment
    BallSocketConstraint8.Enabled = false
    BallSocketConstraint8.Parent = parent
end

local function EnableHumanoid(humanoid, enabled)
    for _, enumItem in next, Enum.HumanoidStateType:GetEnumItems() do
        if enumItem ~= Enum.HumanoidStateType.None and enumItem ~= Enum.HumanoidStateType.Dead then
            humanoid:SetStateEnabled(enumItem, enabled)
        end
    end
end

local function Ragdoll(character)
    local Humanoid = character:FindFirstChild("Humanoid")

    if not Humanoid or not character.PrimaryPart then
        return
    end

    local UpperTorso = character:FindFirstChild("UpperTorso")

    if not UpperTorso then
        return
    end

    workspace.CurrentCamera.CameraSubject = UpperTorso
    EnableHumanoid(Humanoid, false)
    Humanoid:ChangeState(Enum.HumanoidStateType.FallingDown)
end

local function Unragdoll(character)
    local Humanoid = character:FindFirstChild("Humanoid")

    if not Humanoid then
        return
    end

    local RootPart = Humanoid.RootPart

    if not Humanoid.Sit then
        local x, y, z, r00, _, r02, r10, r11, r12, r20, _, r22 = RootPart.CFrame:GetComponents()

        RootPart.CFrame = (if r11 >= 0 then CFrame.new(x, y, z, r00, 0, r02, r10, 1, r12, r20, 0, r22) else CFrame.new(x, y, z, r00, 0, -r02, r10, 1, -r12, r20, 0, -r22)) * CFrame.new(0, Humanoid.HipHeight, 0)
    end

    EnableHumanoid(Humanoid, true)

    if not character:GetAttribute("InVehicle") then
        Humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
        workspace.CurrentCamera.CameraSubject = Humanoid
    end
end

local function RagdollServer(player)
    local Character = player.Character

    if not Character then
        return false
    end

    local Humanoid = Character:FindFirstChild("Humanoid")

    if not Humanoid or Humanoid.Sit then
        return false
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart then
        return false
    end

    PrimaryPart.CanCollide = false

    local Head = Character:FindFirstChild("Head")

    if Head then
        Head.CanCollide = true
    end

    local UpperTorso = Character:FindFirstChild("UpperTorso")

    if not UpperTorso then
        return
    end

    UpperTorso.Velocity = PrimaryPart.Velocity * 3
    UpperTorso.RotVelocity = PrimaryPart.Velocity * 0.5

    if not PrimaryPart.Anchored then
        local ok, result = pcall(function()
            PrimaryPart:SetNetworkOwner(player)
        end)

        if ok == false then
            print(result)
        end
    end

    for _, descendant in Character:GetDescendants() do
        if descendant.Parent.Parent == Character and descendant:IsA("AnimationConstraint") and descendant.Name ~= "Root" then
            descendant.Enabled = false
        elseif descendant:IsA("Accessory") then
            descendant.Handle.CanCollide = false
        end
    end

    if not Character:FindFirstChild("RagdollWaist") then
        RagdollSetup(Character)
    end

    for _, child in next, Character:GetChildren() do
        if child:IsA("Constraint") and child.Name:sub(1, 7) == "Ragdoll" then
            child.Enabled = true
        end
    end

    return true
end

local function UnragdollServer(player)
    local Character = player.Character

    if not Character or not Character:FindFirstChild("RagdollWaist") or not Character:FindFirstChild("Humanoid") then
        return false
    end

    local PrimaryPart = Character.PrimaryPart

    if not PrimaryPart then
        return false
    end

    PrimaryPart.CanCollide = true

    local Head = Character:FindFirstChild("Head")

    if Head then
        Head.CanCollide = false
    end

    for _, descendant in Character:GetDescendants() do
        if descendant.Parent.Parent == Character and descendant:IsA("AnimationConstraint") and descendant.Name ~= "Root" then
            descendant.Enabled = true
        end
    end

    for _, child in next, Character:GetChildren() do
        if child:IsA("Constraint") and child.Name:sub(1, 7) == "Ragdoll" then
            child:Destroy()
        end
    end

    return true
end

local function PlayerRemoving(_)
end

return {
    Ragdoll = Ragdoll,
    Unragdoll = Unragdoll,
    RagdollServer = RagdollServer,
    UnragdollServer = UnragdollServer,
    PlayerRemoving = PlayerRemoving,
    IsRagdoll = function(player)
        local Character = player.Character

        if not Character then
            return false
        end

        local RagdollWaist = Character:FindFirstChild("RagdollWaist")

        if not RagdollWaist or not RagdollWaist.Enabled then
            return false
        end

        return true
    end
}
