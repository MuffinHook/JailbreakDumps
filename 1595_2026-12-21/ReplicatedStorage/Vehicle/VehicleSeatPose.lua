local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VehicleSeatPose = {}

VehicleSeatPose.VALUE_NAME = "SeatPoseTransform"
VehicleSeatPose.ATTR_NAME = "HasVehicleSeatPose"

local started = false

local function isCharacterJoint(instance)
    return instance:IsA("JointInstance") or instance:IsA("AnimationConstraint")
end

function VehicleSeatPose.computeTransform(child, child2, child3)
    local v1 = child2.CFrame:toObjectSpace(child3.CFrame)

    return child.C0:Inverse() * v1 * child.C1
end

function VehicleSeatPose.setTarget(parent, valueValue: CFrame)
    local value = parent:FindFirstChild(VehicleSeatPose.VALUE_NAME)

    if not value then
        value = Instance.new("CFrameValue")
        value.Name = VehicleSeatPose.VALUE_NAME
        value.Parent = parent
    end

    assert(value:IsA("CFrameValue"))
    value.Value = valueValue
end

function VehicleSeatPose.applyTargets(p1, instance, p2)
    for _, child in p1:GetChildren() do
        if child:IsA("BasePart") then
            for _, child2 in child:GetChildren() do
                if (child2:IsA("JointInstance") or child2:IsA("AnimationConstraint")) and child2.Part1 then
                    local child = instance:FindFirstChild(child2.Part1.Name)
                    local child3 = instance:FindFirstChild(child2.Part0.Name)

                    if child and child.Name == "HumanoidRootPart" then
                        child = p2
                    elseif child3 and child3.Name == "HumanoidRootPart" then
                        child3 = p2
                    end

                    if child3 and child3:IsA("BasePart") and child and child:IsA("BasePart") then
                        local transform = VehicleSeatPose.computeTransform(child2, child3, child)

                        VehicleSeatPose.setTarget(child2, transform)
                    end
                end
            end
        end
    end

    p1:SetAttribute(VehicleSeatPose.ATTR_NAME, true)
end

function VehicleSeatPose.clear(instance)
    for _, descendant in instance:GetDescendants() do
        if descendant:IsA("JointInstance") or descendant:IsA("AnimationConstraint") then
            local value = descendant:FindFirstChild(VehicleSeatPose.VALUE_NAME)

            if value then
                value:Destroy()
            end

            local JointC0 = descendant:FindFirstChild("JointC0")

            if JointC0 then
                JointC0:Destroy()
            end

            local JointC1 = descendant:FindFirstChild("JointC1")

            if JointC1 then
                JointC1:Destroy()
            end
        end
    end

    instance:SetAttribute(VehicleSeatPose.ATTR_NAME, nil)
end

function VehicleSeatPose.applyTransforms(character)
    for _, descendant in character:GetDescendants() do
        if descendant:IsA("JointInstance") or descendant:IsA("AnimationConstraint") then
            local value = descendant:FindFirstChild(VehicleSeatPose.VALUE_NAME)

            if value and value:IsA("CFrameValue") then
                descendant.Transform = value.Value
            end
        end
    end
end

function VehicleSeatPose.startClientApply()
    if started or not RunService:IsClient() then
        return
    end

    started = true
    RunService.PreSimulation:Connect(function()
        for _, player in Players:GetPlayers() do
            local Character = player.Character

            if Character and Character:GetAttribute(VehicleSeatPose.ATTR_NAME) then
                VehicleSeatPose.applyTransforms(Character)
            end
        end
    end)
end

return VehicleSeatPose
