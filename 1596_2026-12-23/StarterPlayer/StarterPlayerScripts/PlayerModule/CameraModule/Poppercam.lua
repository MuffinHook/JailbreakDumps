local ZoomController = require(script.Parent:WaitForChild("ZoomController"))
local t1 = {}

t1.__index = t1

local cframe = CFrame.new()

local function cframeToAxis(p1: CFrame)
    local axis, angle = p1:ToAxisAngle()

    return axis * angle
end

local function axisToCFrame(p2: vector)
    local Magnitude = p2.Magnitude

    if Magnitude > 1e-5 then
        return CFrame.fromAxisAngle(p2, Magnitude)
    end

    return cframe
end

local function extractRotation(cframe: CFrame)
    local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe:GetComponents()

    return CFrame.new(0, 0, 0, r00, r01, r02, r10, r11, r12, r20, r21, r22)
end

function t1.new()
    return (setmetatable({
        lastCFrame = nil
    }, t1))
end

function t1.Step(self: table, p4: number, cframe_2: CFrame)
    local lastCFrame = self.lastCFrame or cframe_2

    self.lastCFrame = cframe_2

    local Position = cframe_2.Position
    local _, _, _, r00, r01, r02, r10, r11, r12, r20, r21, r22 = cframe_2:GetComponents()
    local cframe2 = CFrame.new(0, 0, 0, r00, r01, r02, r10, r11, r12, r20, r21, r22)
    local p = lastCFrame.p
    local _, _, _, r00_2, r01_2, r02_2, r10_2, r11_2, r12_2, r20_2, r21_2, r22_2 = lastCFrame:GetComponents()
    local cframe3 = CFrame.new(0, 0, 0, r00_2, r01_2, r02_2, r10_2, r11_2, r12_2, r20_2, r21_2, r22_2)
    local posVelocity = (Position - p) / p4
    local axis, angle = (cframe2 * cframe3:inverse()):ToAxisAngle()
    local rotVelocity = axis * angle / p4

    return {
        extrapolate = function(p5)
            local v1 = posVelocity * p5 + Position
            local v2 = rotVelocity * p5
            local Magnitude = v2.Magnitude

            return (if Magnitude > 1e-5 then CFrame.fromAxisAngle(v2, Magnitude) else cframe) * cframe2 + v1
        end,
        posVelocity = posVelocity,
        rotVelocity = rotVelocity
    }
end

function t1.Reset(self)
    self.lastCFrame = nil
end

local BaseOcclusion = require(script.Parent:WaitForChild("BaseOcclusion"))
local self = setmetatable({}, BaseOcclusion)

self.__index = self

function self.new()
    local v3 = setmetatable(BaseOcclusion.new(), self)

    v3.focusExtrapolator = t1.new()

    return v3
end

function self.GetOcclusionMode(_)
    return Enum.DevCameraOcclusionMode.Zoom
end

function self:Enable(_)
    self.focusExtrapolator:Reset()
end

function self:Update(p11, p12, p13, _)
    local cframe = CFrame.new(p13.p, p12.p) * CFrame.new(0, 0, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1)
    local v4 = self.focusExtrapolator:Step(p11, cframe)
    local v5 = ZoomController.Update(p11, cframe, v4)

    return cframe * CFrame.new(0, 0, v5), p13
end

function self.CharacterAdded(_, _, _)
end

function self.CharacterRemoving(_, _, _)
end

function self.OnCameraSubjectChanged(_, _)
end

return self
