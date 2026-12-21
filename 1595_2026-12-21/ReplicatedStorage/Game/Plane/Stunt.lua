local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.ActionButton.ActionButtonService)
require(ReplicatedStorage.Game.Item.Gun)
local BaseUserControlledPlane = require(ReplicatedStorage.Game.Plane.BaseUserControlledPlane)
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Std.Maid)
local Stunt = {}

Stunt.__ClassName = "Stunt"
Stunt.__index = Stunt

function Stunt.new(meta)
    local self = setmetatable({}, Stunt)

    self.Meta = meta
    self.Model = meta.Model

    local t1 = {
        SUSPENSION_HEIGHT_FRONT = 4,
        SUSPENSION_HEIGHT_BACK = 4,
        COEFFICIENT_DRAG = 0.8,
        MAX_THRUST = 790,
        THROTTLE_WHEEL_TURN_MIN = 0.5,
        THROTTLE_TAKEOFF = 0.5,
        HEIGHT_MAX = 1100,
        WHEEL_VISUAL_RADIUS_FRONT = 1.3095,
        WHEEL_VISUAL_RADIUS_BACK = 0.7075,
        CAMERA_OFFSET_CF = CFrame.new(0, 10, 30)
    }

    self.Plane = BaseUserControlledPlane.new(meta, t1)
    self.Maid = self.Plane.Maid
    self.Seats = self.Plane.Seats
    self.BoundingBox = self.Model.BoundingBox
    self.MotorAileronWingRight = meta.MotorAileronWingRight
    self.MotorAileronWingLeft = meta.MotorAileronWingLeft
    self.MotorAileronTailRight = meta.MotorAileronTailRight
    self.MotorAileronTailLeft = meta.MotorAileronTailLeft
    self.MotorAileronTail = meta.MotorAileronTail
    self.MotorPropeller = meta.MotorPropeller
    self.Plane.WheelsConf = meta.WheelsConf

    return self
end

local function MountLocalPlayer(self, _, localPlayer)
    local MotorAileronWingRight = self.MotorAileronWingRight
    local MotorAileronWingLeft = self.MotorAileronWingLeft
    local MotorAileronTailRight = self.MotorAileronTailRight
    local MotorAileronTailLeft = self.MotorAileronTailLeft
    local MotorAileronTail = self.MotorAileronTail
    local MotorPropeller = self.MotorPropeller
    local n1 = 0
    local n2 = 0

    local function HeartbeatAilerons(dt)
        local Joystickx = self.Plane.Joystickx
        local Joysticky = self.Plane.Joysticky
        local InputYaw = self.Plane.InputYaw
        local v1 = (Joystickx * Joystickx + Joysticky * Joysticky) ^ 0.5
        local v2 = v1 > 1 and Joystickx / v1 or Joystickx
        local v3 = v1 > 1 and Joysticky / v1 or Joysticky

        MotorAileronWingRight.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0.3 * (-v3 - v2), 0, 0)
        MotorAileronWingLeft.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0.3 * (-v3 + v2), 0, 0)
        MotorAileronTailRight.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0.2 * (-v3 - v2), 0, 0)
        MotorAileronTailLeft.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0.2 * (-v3 + v2), 0, 0)
        MotorAileronTail.C0 = CFrame.new(0, 0, 1) * CFrame.Angles(-0.5235987755982988, 0, 0) * CFrame.Angles(0, 0.1 * v2 - 0.07 * InputYaw, 0) * CFrame.Angles(0.5235987755982988, 0, 0)
        n1 += (10 + 10 * self.Plane.Throttle) * dt

        if n1 > 6.283185307179586 then
            n1 -= 6.283185307179586
        end

        MotorPropeller.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0, 0, n1)

        local transparency = math.floor(((1 - math.clamp(self.Plane.Throttle, 0, 1) ^ 2) * 0.4 + 0.6) * 20) / 20

        if transparency ~= n2 then
            n2 = transparency
            self.Meta.PropellerDisc.Transparency = transparency
        end
    end

    local function HeartbeatSounds(_)
        local Throttle = self.Plane.Throttle

        self.SoundPropeller.Volume = Throttle * Throttle
    end

    local function Heartbeat(dt)
        HeartbeatAilerons(dt)

        local Throttle = self.Plane.Throttle

        self.SoundPropeller.Volume = Throttle * Throttle
    end

    localPlayer.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))
    localPlayer.Maid:GiveTask(function()
        self.Meta.PropellerDisc.Transparency = 1
    end)
end

local function MountThirdPlayer(self, _, thirdPlayer)
    local MotorPropeller = self.MotorPropeller
    local n3 = 0

    local function Heartbeat(dt)
        n3 += 10 * dt

        if n3 > 6.283185307179586 then
            n3 -= 6.283185307179586
        end

        MotorPropeller.C0 = CFrame.new(0, 0, -1) * CFrame.Angles(0, 0, n3)

        local volume = 1 - math.exp(-self.BoundingBox.Velocity.Magnitude / 50)

        self.SoundPropeller.Volume = volume
    end

    thirdPlayer.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))
    self.Plane:SetParticlesEnabled(true)
end

function Stunt:MountPlayer(player, p7)
    self.Plane:MountPlayer(player, p7)

    local sound = Audio.ObjectLocal(self.Model.BoundingBox, 9058676938, {
        Looped = true,
        Volume = 0,
        Pitch = 1
    })

    sound.MaxDistance = 3000
    sound.EmitterSize = 20
    self.SoundPropeller = sound

    if player == LocalPlayer then
        MountLocalPlayer(self, player, p7)
    else
        MountThirdPlayer(self, player, p7)
    end
end

local function UnmountLocalPlayer(_, _)
end

local function UnmountThirdPlayer(thirdPlayer, _, _)
    thirdPlayer.Plane:SetParticlesEnabled(false)
end

function Stunt:UnmountSeat(seat)
    assert(seat)
    assert(seat.Occupied)
    self.SoundPropeller:Destroy()
    self.SoundPropeller = nil

    if seat.Player ~= LocalPlayer then
        self.Plane:SetParticlesEnabled(false)
    end

    return self.Plane:UnmountSeat(seat)
end

function Stunt:Destroy()
    self.Plane:Destroy()
end

return Stunt
