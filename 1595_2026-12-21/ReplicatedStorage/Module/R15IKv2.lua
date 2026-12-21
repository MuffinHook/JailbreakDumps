local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SolveIK = require(ReplicatedStorage.Module.Logic).SolveIK
CFrame.new()
local cframe2 = CFrame.new(-0.1, -0.2, -0.05)
local cframe3 = CFrame.new(0.1, -0.2, -0.05)
local cframe4 = CFrame.Angles(1.5707963267948966, 0, 0)

local function isNanV3(p1)
    return p1.x ~= p1.x or p1.y ~= p1.y or p1.z ~= p1.z
end

local function isNanCf(cframe)
    local lookVector = cframe.lookVector
    local v1 = lookVector.x ~= lookVector.x or lookVector.y ~= lookVector.y or lookVector.z ~= lookVector.z

    if not v1 then
        local rightVector = cframe.rightVector

        v1 = rightVector.x ~= rightVector.x or rightVector.y ~= rightVector.y or rightVector.z ~= rightVector.z

        if not v1 then
            local upVector = cframe.upVector

            v1 = upVector.x ~= upVector.x or upVector.y ~= upVector.y or upVector.z ~= upVector.z
        end
    end

    return v1
end

local function ComputeRawArm(joint, joint2, joint3, p2, p3, p4)
    local Part0 = joint.Part0
    local Part1 = joint.Part1
    local v2 = Part0.CFrame * joint.C0 * joint.C1:inverse()
    local v3 = v2 * joint2.C0 * joint2.C1:inverse()
    local v4 = v2 * CFrame.new(0, Part1.Size.Y * 0.5, 0) * p4
    local p = v4.p
    local v5 = (v2.p + v3.p) * 0.5
    local p2 = (v3 * joint3.C0 * joint3.C1:inverse()).p
    local distance = (p - v5).Magnitude
    local distance2 = (v5 - p2).Magnitude
    local v6, v7 = SolveIK(distance, distance2, v4, p2, p3)

    if v7 then
        local lookVector = v7.lookVector
        local v8 = lookVector.x ~= lookVector.x or lookVector.y ~= lookVector.y or lookVector.z ~= lookVector.z

        if not v8 then
            local rightVector = v7.rightVector

            v8 = rightVector.x ~= rightVector.x or rightVector.y ~= rightVector.y or rightVector.z ~= rightVector.z

            if not v8 then
                local upVector = v7.upVector

                v8 = upVector.x ~= upVector.x or upVector.y ~= upVector.y or upVector.z ~= upVector.z
            end
        end

        if not v8 and v6 then
            local lookVector = v6.lookVector
            local v9 = lookVector.x ~= lookVector.x or lookVector.y ~= lookVector.y or lookVector.z ~= lookVector.z

            if not v9 then
                local rightVector = v6.rightVector

                v9 = rightVector.x ~= rightVector.x or rightVector.y ~= rightVector.y or rightVector.z ~= rightVector.z

                if not v9 then
                    local upVector = v6.upVector

                    v9 = upVector.x ~= upVector.x or upVector.y ~= upVector.y or upVector.z ~= upVector.z
                end
            end

            if v9 then
                return
            end

            local v10 = joint.C0:inverse() * Part0.CFrame:inverse() * (v7 * CFrame.new(0, 0, -distance * 0.5) * cframe4) * joint.C1
            local cframe = Part0.CFrame * joint.C0 * v10 * joint.C1:inverse()

            return v10, joint2.C0:inverse() * cframe:inverse() * (v6 * CFrame.new(0, 0, -distance2 * 0.5) * cframe4) * joint2.C1
        end
    end
end

local function BuildPacketArms(p5)
    local packetArms = {}

    packetArms.RightShoulder = p5.RightUpperArm.RightShoulder
    packetArms.RightElbow = p5.RightLowerArm.RightElbow
    packetArms.RightWrist = p5.RightHand.RightWrist
    packetArms.LeftShoulder = p5.LeftUpperArm.LeftShoulder
    packetArms.LeftElbow = p5.LeftLowerArm.LeftElbow
    packetArms.LeftWrist = p5.LeftHand.LeftWrist

    return packetArms
end

local function ComputeArms(packetArms)
    local RightArm = packetArms.RightArm

    if RightArm then
        local RawArm, RawArm2 = ComputeRawArm(
            packetArms.RightShoulder,
            packetArms.RightElbow,
            packetArms.RightWrist,
            RightArm,
            packetArms.RightAngle,
            cframe2
        )

        if RawArm then
            packetArms.RightShoulderTransform = RawArm
        end

        if RawArm2 then
            packetArms.RightElbowTransform = RawArm2
        end
    else
        packetArms.RightShoulderTransform = nil
        packetArms.RightElbowTransform = nil
    end

    local LeftArm = packetArms.LeftArm

    if LeftArm then
        local RawArm, RawArm2 = ComputeRawArm(
            packetArms.LeftShoulder,
            packetArms.LeftElbow,
            packetArms.LeftWrist,
            LeftArm,
            packetArms.LeftAngle,
            cframe3
        )

        if RawArm then
            packetArms.LeftShoulderTransform = RawArm
        end

        if RawArm2 then
            packetArms.LeftElbowTransform = RawArm2
        end
    else
        packetArms.LeftShoulderTransform = nil
        packetArms.LeftElbowTransform = nil
    end
end

local function ApplyArms(packetArms)
    if packetArms.RightShoulderTransform then
        packetArms.RightShoulder.Transform = packetArms.RightShoulderTransform
        packetArms.RightElbow.Transform = packetArms.RightElbowTransform
    end

    if packetArms.LeftShoulderTransform then
        packetArms.LeftShoulder.Transform = packetArms.LeftShoulderTransform
        packetArms.LeftElbow.Transform = packetArms.LeftElbowTransform
    end
end

local function ArmsFull(packetArms)
    ComputeArms(packetArms)

    if packetArms.RightShoulderTransform then
        packetArms.RightShoulder.Transform = packetArms.RightShoulderTransform
        packetArms.RightElbow.Transform = packetArms.RightElbowTransform
    end

    if packetArms.LeftShoulderTransform then
        packetArms.LeftShoulder.Transform = packetArms.LeftShoulderTransform
        packetArms.LeftElbow.Transform = packetArms.LeftElbowTransform
    end
end

local R15IKv2 = {}

R15IKv2.BuildPacketArms = BuildPacketArms
R15IKv2.Arms = ArmsFull
R15IKv2.ComputeArms = ComputeArms
R15IKv2.ApplyArms = ApplyArms

return R15IKv2
