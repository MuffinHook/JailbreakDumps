local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Time

local function CalculateConstants(p1, p2, p3, p4, p5)
    p4 = p4 or 0.25
    p5 = p5 or {}

    local v2 = p1 + p2 * p4 + Vector3.new(0, -98.10000000000001 * p4 * p4, 0)
    local direction = (p3 - v2).Unit
    local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(v2, direction, 999, p5)
    local distance = (position - v2).Magnitude
    local dot = p2:Dot(direction)

    return v2, p4, ((dot * dot + 3000 * distance) ^ 0.5 - dot) / 1500, position
end

local v1
local t1 = {}

t1.__index = t1

function t1.new(origin, originVelocity, target, p6, dropPeriod, ignoreList)
    local self = setmetatable({}, t1)

    if not p6 then
        p6 = "RocketPart"
    end

    self.Rotation = CFrame.Angles(0, 0, 0)

    if p6 == "RocketPart" then
        self.Rotation = CFrame.Angles(0, 3.141592653589793, 0)
    end

    local clone = ReplicatedStorage.Resource[p6]:Clone()

    clone.CanCollide = false
    clone.Anchored = true
    clone.Parent = workspace
    clone.CFrame = origin * self.Rotation
    self.Part = clone
    self.Origin = origin
    self.OriginVelocity = originVelocity
    self.Target = target
    self.DropPeriod = dropPeriod
    self.IgnoreList = ignoreList

    return self
end

function t1:Animate(NowSync)
    NowSync = NowSync or Time.GetNowSync()

    local OriginVelocity = self.OriginVelocity
    local LookVector = (self.Origin * self.Rotation).LookVector
    local Constants, Constants2, Constants3 = CalculateConstants(
        self.Origin.p,
        OriginVelocity,
        self.Target,
        self.DropPeriod,
        self.IgnoreList
    )
    local direction = (self.Target - Constants).Unit
    local dot = OriginVelocity:Dot(direction)
    local v3 = NowSync - 0.03333333333333333

    local function Ignite()
        self.Part.Fire.Enabled = true
        Audio.ObjectLocal(self.Part, 1386598740, {
            TimePosition = 0.5,
            Volume = 0.5
        })
        Audio.ObjectLocal(self.Part, 9058734199, {
            Volume = 0.6,
            Pitch = 0.6,
            EmitterSize = 25
        })
    end

    local function Heartbeat()
        local NowSync2 = Time.GetNowSync()
        local v4 = NowSync2 - NowSync
        local v5 = NowSync2 - v3

        v3 = NowSync2

        if v4 - v5 < Constants2 and Constants2 <= v4 then
            Ignite()
        end

        if v4 - v5 < Constants2 + Constants3 and Constants2 + Constants3 <= v4 then
            self:Explode()
        end

        if v4 < Constants2 then
            local y = -98.10000000000001 * v4 * v4

            self.Part.CFrame = self.Origin * self.Rotation + OriginVelocity * v4 + Vector3.new(0, y, 0)
        elseif v4 < Constants2 + Constants3 then
            v4 -= Constants2

            local v6 = 750 * v4 * v4
            local v7 = LookVector:Lerp(direction, (math.min(v4 * 10, 1)))

            self.Part.CFrame = CFrame.new(v1, v7) + Constants + dot * direction * v4 + direction * v6
        end
    end

    self.Runtime = RunService.Heartbeat:Connect(Heartbeat)
end

function t1:Explode()
    delay(2, function()
        self:Destroy()
    end)
    self.Part.Transparency = 1
    self.Part.CanCollide = false
    self.Part.Fire.Enabled = false

    local Explosion = Instance.new("Explosion")

    Explosion.ExplosionType = Enum.ExplosionType.NoCraters
    Explosion.DestroyJointRadiusPercent = 0
    Explosion.Position = self.Part.Position
    Explosion.Parent = workspace

    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://55224766"
    Sound.Parent = self.Part
    Sound.Volume = 0.8
    Sound:Play()
end

function t1:Destroy()
    self.Part:Destroy()
    self.Part = nil
    self.Runtime:Disconnect()
    self.Runtime = nil
end

local function LaunchMissile(origin, originVelocity, target, NowSync, p10, dropPeriod, ignoreList)
    t1.new(origin, originVelocity, target, p10, dropPeriod, ignoreList):Animate(NowSync)
end

return {
    CalculateConstants = CalculateConstants,
    LaunchMissile = LaunchMissile,
    Init = function()
        v1 = Vector3.new()
        Audio = require(ReplicatedStorage.Std.Audio)
        Time = require(ReplicatedStorage.Module.Time)
    end
}
