local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local TrackingSpotlight = {}

TrackingSpotlight.__index = TrackingSpotlight
setmetatable(TrackingSpotlight, BaseObject)

function TrackingSpotlight.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, TrackingSpotlight)
    self.motor = instance:WaitForChild("Pivot"):WaitForChild("TrackingSpotlightMotor")
    self._lastDt = os.clock()
    self._maxDYaw = 0.6283185307179586
    self._lastPitch = 0
    self._lastYaw = 0
    self._pitchSpring = Spring.new(self._lastPitch, 0, 0.6, 15)
    self._yawSpring = Spring.new(self._lastYaw, 0, 0.6, 15)

    local function updateTarget()
        local TrackingSpotlightTargetUserId = instance:GetAttribute("TrackingSpotlightTargetUserId")
        local Player = if TrackingSpotlightTargetUserId then Players:GetPlayerByUserId(TrackingSpotlightTargetUserId) else nil

        if Player then
            self:TrackPlayer(Player)
        else
            self:StopTracking()
        end
    end

    self.maid:GiveTask(instance:GetAttributeChangedSignal("TrackingSpotlightTargetUserId"):Connect(updateTarget))

    local TrackingSpotlightTargetUserId = instance:GetAttribute("TrackingSpotlightTargetUserId")
    local Player = if TrackingSpotlightTargetUserId then Players:GetPlayerByUserId(TrackingSpotlightTargetUserId) else nil

    if Player then
        self:TrackPlayer(Player)
    else
        self:StopTracking()
    end

    return self
end

function TrackingSpotlight.TrackPlayer(self, player)
    local maid = Maid.new()

    self.maid.trackingMaid = maid
    maid:GiveTask(RunService.Heartbeat:Connect(function()
        if not player.Character or not player.Character.PrimaryPart then
            self:StopTracking()

            return
        end

        local PrimaryPartPosition = player.Character.PrimaryPart.Position

        self:MoveTowardsTarget(PrimaryPartPosition)

        local humanoid = CharacterUtils.getHumanoid(player.Character)

        if not humanoid then
            return
        end

        local Tip = self.obj:FindFirstChild("Top"):FindFirstChild("Tip")
        local TipPosition = Tip.Position
        local LookVector = Tip.CFrame.LookVector

        if GeomUtils.isPointInCylinder(PrimaryPartPosition, TipPosition, LookVector, 200, 2.5) then
            if not humanoid:GetAttribute("IsInTrackingSpotlight") then
                humanoid:SetAttribute("IsInTrackingSpotlight", true)
            end
        elseif humanoid:GetAttribute("IsInTrackingSpotlight") then
            humanoid:SetAttribute("IsInTrackingSpotlight", nil)
        end
    end))
    maid:GiveTask(function()
        local humanoid = CharacterUtils.getHumanoid(player.Character)

        if humanoid then
            humanoid:SetAttribute("IsInTrackingSpotlight", nil)
        end
    end)
    maid:GiveTask(function()
        self._lastPitch = 0
        self._lastYaw = 0
        self.motor.C1 = CFrame.new()
    end)
end

function TrackingSpotlight.StopTracking(self)
    self.maid.trackingMaid = nil
end

function TrackingSpotlight.MoveTowardsTarget(self, position)
    local now = os.clock()
    local dt = now - self._lastDt

    self._lastDt = now

    local Pivot = self.obj:FindFirstChild("Pivot")
    local Top = self.obj:FindFirstChild("Top")
    local Pivot2 = Top:FindFirstChild("Pivot")
    local Tip = Top:FindFirstChild("Tip")
    local localPoint = Pivot2.CFrame:PointToObjectSpace(Tip.Position)
    local localPoint2 = Pivot.CFrame:PointToObjectSpace(position)
    local v1, v2 = GeomUtils.offsetLookAtTarget(
        localPoint.x,
        localPoint.y,
        nil,
        localPoint2.x,
        localPoint2.y,
        localPoint2.z
    )

    self._lastPitch = self._lastPitch + math.clamp(
        GeomUtils.shortAngleDist(self._lastPitch, v2),
        -self._maxDYaw * dt,
        self._maxDYaw * dt
    )
    self._lastYaw = self._lastYaw + math.clamp(
        GeomUtils.shortAngleDist(self._lastYaw, v1),
        -self._maxDYaw * dt,
        self._maxDYaw * dt
    )

    local pitch = self._pitchSpring:SetTarget(self._lastPitch)
    local yaw = self._yawSpring:SetTarget(self._lastYaw)

    self.motor.C1 = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
end

return Binder.new("TrackingSpotlight", TrackingSpotlight)
