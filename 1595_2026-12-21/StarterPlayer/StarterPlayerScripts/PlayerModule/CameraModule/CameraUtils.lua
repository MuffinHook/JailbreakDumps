local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local UserGameSettings = UserSettings():GetService("UserGameSettings")
local CameraUtils = {}

local function round(p1: number)
    return (math.floor(p1 + 0.5))
end

local spring = {}

spring.__index = spring

function spring.new(freq, p2)
    return (setmetatable({
        vel = 0,
        freq = freq,
        goal = p2,
        pos = p2
    }, spring))
end

function spring.step(self: table, p4: number)
    local v2 = self.freq * 2 * 3.141592653589793
    local goal = self.goal
    local pos = self.pos
    local vel = self.vel
    local v3 = pos - goal
    local v4 = math.exp(-v2 * p4)
    local v5 = (v3 * (v2 * p4 + 1) + vel * p4) * v4 + goal
    local v6 = (vel * (1 - v2 * p4) - v3 * (v2 * v2 * p4)) * v4

    self.pos = v5
    self.vel = v6

    return v5
end

CameraUtils.Spring = spring

function CameraUtils.map(p5: number, p6: number, p7: number, p8: number, p9: number)
    return (p5 - p6) * (p9 - p8) / (p7 - p6) + p8
end

function CameraUtils.mapClamp(p10: number, p11: number, p12: number, p13: number, p14: number)
    return (math.clamp((p10 - p11) * (p14 - p13) / (p12 - p11) + p13, math.min(p13, p14), (math.max(p13, p14))))
end

function CameraUtils.getLooseBoundingSphere(p15: table)
    local v7 = #p15
    local v8 = table.create(v7)

    for key, value in pairs(p15) do
        v8[key] = value.Position
    end

    local v9 = v8[1]
    local current = v9
    local n1 = 0

    for _, v13 in ipairs(v8) do
        local distance = (v13 - v9).Magnitude

        if n1 < distance then
            current = v13
            n1 = distance
        end
    end

    local v10 = current
    local n2 = 0

    for _, v14 in ipairs(v8) do
        local distance = (v14 - current).Magnitude

        if n2 < distance then
            v10 = v14
            n2 = distance
        end
    end

    local v11 = (current + v10) * 0.5
    local v12 = (current - v10).Magnitude * 0.5

    for _, value in ipairs(v8) do
        local distance = (value - v11).Magnitude

        if v12 < distance then
            v11 += (distance - v12) * 0.5 * (value - v11).Unit
            v12 = (distance + v12) * 0.5
        end
    end

    return v11, v12
end

function CameraUtils.sanitizeAngle(angle: number)
    return (angle + 3.141592653589793) % 6.283185307179586 - 3.141592653589793
end

function CameraUtils.Round(p16: number, p17: number)
    local v15 = 10 ^ p17

    return math.floor(p16 * v15 + 0.5) / v15
end

function CameraUtils.IsFinite(p18: number)
    return p18 == p18 and p18 ~= (1/0) and p18 ~= (-1/0)
end

function CameraUtils.IsFiniteVector3(p19: vector)
    return CameraUtils.IsFinite(p19.X) and CameraUtils.IsFinite(p19.Y) and CameraUtils.IsFinite(p19.Z)
end

function CameraUtils.GetAngleBetweenXZVectors(p20: vector, p21: vector)
    return (math.atan2(p21.X * p20.Z - p21.Z * p20.X, p21.X * p20.X + p21.Z * p20.Z))
end

function CameraUtils.RotateVectorByAngleAndRound(p22: vector, p23: number, p24: number)
    if not (p22.Magnitude > 0) then
        return 0
    end

    p22 = p22.Unit

    local angle = math.atan2(p22.Z, p22.X)

    return math.floor((math.atan2(p22.Z, p22.X) + p23) / p24 + 0.5) * p24 - angle
end

local function SCurveTranform(p25: number)
    p25 = math.clamp(p25, -1, 1)

    if p25 >= 0 then
        return p25 * 0.35 / (0.35 - p25 + 1)
    end

    return -(-p25 * 0.8 / (p25 + 0.8 + 1))
end

local function toSCurveSpace(p26: number)
    return (math.abs(p26) * 2 - 1) * 1.1 - 0.1
end

local function fromSCurveSpace(p27: number)
    return p27 / 2 + 0.5
end

function CameraUtils.GamepadLinearToCurve(p28: Vector2)
    local function onAxis(p29)
        local v24 = if p29 < 0 then -1 else 1
        local v25 = (math.abs((math.abs(p29))) * 2 - 1) * 1.1 - 0.1
        local v26 = math.clamp(v25, -1, 1)
        local v27 = ((if v26 >= 0 then v26 * 0.35 / (0.35 - v26 + 1) else -(-v26 * 0.8 / (v26 + 0.8 + 1))) / 2 + 0.5) * v24

        return (math.clamp(v27, -1, 1))
    end

    local X = p28.X
    local v16 = if X < 0 then -1 else 1
    local v17 = (math.abs((math.abs(X))) * 2 - 1) * 1.1 - 0.1
    local v18 = math.clamp(v17, -1, 1)
    local v19 = ((if v18 >= 0 then v18 * 0.35 / (0.35 - v18 + 1) else -(-v18 * 0.8 / (v18 + 0.8 + 1))) / 2 + 0.5) * v16
    local x = math.clamp(v19, -1, 1)
    local Y = p28.Y
    local v20 = if Y < 0 then -1 else 1
    local v21 = (math.abs((math.abs(Y))) * 2 - 1) * 1.1 - 0.1
    local v22 = math.clamp(v21, -1, 1)
    local v23 = ((if v22 >= 0 then v22 * 0.35 / (0.35 - v22 + 1) else -(-v22 * 0.8 / (v22 + 0.8 + 1))) / 2 + 0.5) * v20

    return Vector2.new(x, (math.clamp(v23, -1, 1)))
end

function CameraUtils.ConvertCameraModeEnumToStandard(p30)
    if p30 == Enum.TouchCameraMovementMode.Default then
        return Enum.ComputerCameraMovementMode.Follow
    end

    if p30 == Enum.ComputerCameraMovementMode.Default
        or p30 == Enum.TouchCameraMovementMode.Classic
        or p30 == Enum.DevTouchCameraMovementMode.Classic
        or p30 == Enum.DevComputerCameraMovementMode.Classic
        or p30 == Enum.ComputerCameraMovementMode.Classic then
        return Enum.ComputerCameraMovementMode.Classic
    end

    if p30 == Enum.TouchCameraMovementMode.Follow
        or p30 == Enum.DevTouchCameraMovementMode.Follow
        or p30 == Enum.DevComputerCameraMovementMode.Follow
        or p30 == Enum.ComputerCameraMovementMode.Follow then
        return Enum.ComputerCameraMovementMode.Follow
    end

    if p30 == Enum.TouchCameraMovementMode.Orbital
        or p30 == Enum.DevTouchCameraMovementMode.Orbital
        or p30 == Enum.DevComputerCameraMovementMode.Orbital
        or p30 == Enum.ComputerCameraMovementMode.Orbital then
        return Enum.ComputerCameraMovementMode.Orbital
    end

    if p30 == Enum.ComputerCameraMovementMode.CameraToggle or p30 == Enum.DevComputerCameraMovementMode.CameraToggle then
        return Enum.ComputerCameraMovementMode.CameraToggle
    end

    if p30 == Enum.DevTouchCameraMovementMode.UserChoice or p30 == Enum.DevComputerCameraMovementMode.UserChoice then
        return Enum.DevComputerCameraMovementMode.UserChoice
    end

    return Enum.ComputerCameraMovementMode.Classic
end

local function getMouse()
    local LocalPlayer = Players.LocalPlayer

    if not LocalPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        LocalPlayer = Players.LocalPlayer
    end

    assert(LocalPlayer)

    return LocalPlayer:GetMouse()
end

local v1 = ""
local icon

function CameraUtils.setMouseIconOverride(icon2: string)
    local LocalPlayer = Players.LocalPlayer

    if not LocalPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        LocalPlayer = Players.LocalPlayer
    end

    assert(LocalPlayer)

    local Mouse = LocalPlayer:GetMouse()

    if Mouse.Icon ~= icon then
        v1 = Mouse.Icon
    end

    Mouse.Icon = icon2
    icon = icon2
end

function CameraUtils.restoreMouseIcon()
    local LocalPlayer = Players.LocalPlayer

    if not LocalPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        LocalPlayer = Players.LocalPlayer
    end

    assert(LocalPlayer)

    local Mouse = LocalPlayer:GetMouse()

    if Mouse.Icon == icon then
        Mouse.Icon = v1
    end

    icon = nil
end

local Default = Enum.MouseBehavior.Default
local mouseBehavior

function CameraUtils.setMouseBehaviorOverride(mouseBehavior2)
    if UserInputService.MouseBehavior ~= mouseBehavior then
        Default = UserInputService.MouseBehavior
    end

    UserInputService.MouseBehavior = mouseBehavior2
    mouseBehavior = mouseBehavior2
end

function CameraUtils.restoreMouseBehavior()
    if UserInputService.MouseBehavior == mouseBehavior then
        UserInputService.MouseBehavior = Default
    end

    mouseBehavior = nil
end

local MovementRelative = Enum.RotationType.MovementRelative
local rotationType

function CameraUtils.setRotationTypeOverride(rotationType2)
    if UserGameSettings.RotationType ~= rotationType then
        MovementRelative = UserGameSettings.RotationType
    end

    UserGameSettings.RotationType = rotationType2
    rotationType = rotationType2
end

function CameraUtils.restoreRotationType()
    if UserGameSettings.RotationType == rotationType then
        UserGameSettings.RotationType = MovementRelative
    end

    rotationType = nil
end

return CameraUtils
