local CameraUtils = require(script.Parent.Parent.CameraUtils)
local VehicleCameraConfig = require(script.Parent.VehicleCameraConfig)
local map = CameraUtils.map
local mapClamp = CameraUtils.mapClamp
local sanitizeAngle = CameraUtils.sanitizeAngle

local function getYaw(p1)
    local _, v1 = p1:toEulerAnglesYXZ()

    return sanitizeAngle(v1)
end

local function getPitch(p2)
    return sanitizeAngle((p2:toEulerAnglesYXZ()))
end

local function stepSpringAxis(p3, p4, p5, p6, p7)
    local v2 = sanitizeAngle(p6 - p5)
    local v3 = math.exp(-p4 * p3)

    return sanitizeAngle((v2 * (1 + p4 * p3) + p7 * p3) * v3 + p5), (p7 * (1 - p4 * p3) - v2 * (p4 * p4 * p3)) * v3
end

local t1 = {}

t1.__index = t1

function t1.new(fRising, fFalling, p8)
    return (setmetatable({
        fRising = fRising,
        fFalling = fFalling,
        g = p8,
        p = p8,
        v = p8 * 0
    }, t1))
end

function t1.step(self, p10)
    local fRising = self.fRising
    local fFalling = self.fFalling
    local g = self.g
    local p = self.p
    local v = self.v
    local v4 = 6.283185307179586 * (v > 0 and fRising or fFalling)
    local v5 = p - g
    local v6 = math.exp(-v4 * p10)
    local v7 = (v5 * (1 + v4 * p10) + v * p10) * v6 + g
    local v8 = (v * (1 - v4 * p10) - v5 * (v4 * v4 * p10)) * v6

    self.p = v7
    self.v = v8

    return v7
end

local t2 = {}

t2.__index = t2

function t2.new(p11)
    assert(typeof(p11) == "CFrame")

    local t3 = {
        yawV = 0,
        pitchV = 0
    }
    local _, v9 = p11:toEulerAnglesYXZ()

    t3.yawG = sanitizeAngle(v9)

    local _, v10 = p11:toEulerAnglesYXZ()

    t3.yawP = sanitizeAngle(v10)
    t3.pitchG = sanitizeAngle((p11:toEulerAnglesYXZ()))
    t3.pitchP = sanitizeAngle((p11:toEulerAnglesYXZ()))
    t3.fSpringYaw = t1.new(
        VehicleCameraConfig.yawReponseDampingRising,
        VehicleCameraConfig.yawResponseDampingFalling,
        0
    )
    t3.fSpringPitch = t1.new(
        VehicleCameraConfig.pitchReponseDampingRising,
        VehicleCameraConfig.pitchResponseDampingFalling,
        0
    )

    return (setmetatable(t3, t2))
end

function t2.setGoal(self, transform)
    assert(typeof(transform) == "CFrame")

    local _, v11 = transform:toEulerAnglesYXZ()

    self.yawG = sanitizeAngle(v11)
    self.pitchG = sanitizeAngle((transform:toEulerAnglesYXZ()))
end

function t2.getCFrame(self)
    return CFrame.fromEulerAnglesYXZ(self.pitchP, self.yawP, 0)
end

function t2.step(self, p15, p16, p17, p18, p19)
    assert(typeof(p15) == "number")
    assert(typeof(p17) == "number")
    assert(typeof(p16) == "number")
    assert(typeof(p18) == "number")

    local fSpringYaw = self.fSpringYaw
    local fSpringPitch = self.fSpringPitch

    fSpringYaw.g = mapClamp(
        map(p18, 0, 1, p17, 0),
        math.rad(VehicleCameraConfig.cutoffMinAngularVelYaw),
        math.rad(VehicleCameraConfig.cutoffMaxAngularVelYaw),
        1,
        0
    )
    fSpringPitch.g = mapClamp(
        map(p18, 0, 1, p16, 0),
        math.rad(VehicleCameraConfig.cutoffMinAngularVelPitch),
        math.rad(VehicleCameraConfig.cutoffMaxAngularVelPitch),
        1,
        0
    )

    local v12 = 6.283185307179586 * VehicleCameraConfig.yawStiffness * fSpringYaw:step(p15)

    if p19 then
        v12 = 0
    end

    local v13 = 6.283185307179586 * VehicleCameraConfig.pitchStiffness * fSpringPitch:step(p15) * map(
        p18,
        0,
        1,
        1,
        VehicleCameraConfig.firstPersonResponseMul
    )
    local v14 = v12 * map(p18, 0, 1, 1, VehicleCameraConfig.firstPersonResponseMul)
    local yawG = self.yawG
    local yawP = self.yawP
    local yawV = self.yawV
    local v15 = sanitizeAngle(yawP - yawG)
    local v16 = math.exp(-v14 * p15)
    local v17 = sanitizeAngle((v15 * (1 + v14 * p15) + yawV * p15) * v16 + yawG)
    local v18 = (yawV * (1 - v14 * p15) - v15 * (v14 * v14 * p15)) * v16

    self.yawP = v17
    self.yawV = v18

    if p19 then
        self.yawV = 0
    end

    local pitchG = self.pitchG
    local pitchP = self.pitchP
    local pitchV = self.pitchV
    local v19 = sanitizeAngle(pitchP - pitchG)
    local v20 = math.exp(-v13 * p15)
    local v21 = sanitizeAngle((v19 * (1 + v13 * p15) + pitchV * p15) * v20 + pitchG)
    local v22 = (pitchV * (1 - v13 * p15) - v19 * (v13 * v13 * p15)) * v20

    self.pitchP = v21
    self.pitchV = v22

    return self:getCFrame()
end

local VehicleCameraCore = {}

VehicleCameraCore.__index = VehicleCameraCore

function VehicleCameraCore.new(p20)
    return (setmetatable({
        vrs = t2.new(p20)
    }, VehicleCameraCore))
end

function VehicleCameraCore.step(self, p22, p23, p24, p25, p26)
    return self.vrs:step(p22, p23, p24, p25, p26)
end

function VehicleCameraCore.setTransform(self, transform)
    self.vrs:setGoal(transform)
end

return VehicleCameraCore
