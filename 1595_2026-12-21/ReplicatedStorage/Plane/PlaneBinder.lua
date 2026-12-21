local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local PlaneConsts = require(ReplicatedStorage.Plane.PlaneConsts)
local PlaneUtils = require(ReplicatedStorage.Plane.PlaneUtils)
local PlaneBinder = {}

PlaneBinder.__index = PlaneBinder
setmetatable(PlaneBinder, BaseObject)

function PlaneBinder.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, PlaneBinder)
    self.maid:GiveTask(RxInstanceUtils.observeAttribute(p1, PlaneConsts.BORN_AT_ATTR_NAME, function(startTime, maid)
        if startTime then
            maid:GiveTask(RunService.Heartbeat:Connect(function()
                self:_update(startTime)
            end))
        end
    end))
    self._lastPosition = Vector3.new()

    return self
end

function PlaneBinder._update(self, startTime)
    local elapsed = workspace:GetServerTimeNow() - startTime
    local Duration = self:GetDuration()
    local v1 = math.cos(elapsed)
    local Position = self:GetPositionAt(elapsed)

    self.obj:PivotTo(CFrame.new(Position, self._lastPosition) * CFrame.Angles(0, 3.141592653589793, 0) * CFrame.Angles(0, 0, v1 * 0.4))
    self._lastPosition = Position

    if elapsed < 1 then
        local transparency = math.max(0, 1 - (elapsed - 0) / 1)

        self.obj.Engine.Transparency = transparency
        self.obj.Wings.Transparency = transparency
    elseif Duration - 1 < elapsed then
        local transparency = math.min(1, (elapsed - Duration + 1) / 1)

        self.obj.Engine.Transparency = transparency
        self.obj.Wings.Transparency = transparency
    end
end

function PlaneBinder.SetOrigin(self, origin)
    return PlaneUtils.setOrigin(self.obj, origin)
end

function PlaneBinder.GetOrigin(self)
    return PlaneUtils.getOrigin(self.obj)
end

function PlaneBinder.SetTarget(self, target)
    return PlaneUtils.setTarget(self.obj, target)
end

function PlaneBinder.GetTarget(self)
    return PlaneUtils.getTarget(self.obj)
end

function PlaneBinder.SetSpeed(self, speed)
    return PlaneUtils.setSpeed(self.obj, speed)
end

function PlaneBinder.GetSpeed(self)
    return PlaneUtils.getSpeed(self.obj)
end

function PlaneBinder.SetTypeEnum(self, typeEnum)
    return PlaneUtils.setTypeEnum(self.obj, typeEnum)
end

function PlaneBinder.GetTypeEnum(self)
    return PlaneUtils.getTypeEnum(self.obj)
end

function PlaneBinder.SetBornAt(self, bornAt)
    return PlaneUtils.setBornAt(self.obj, bornAt)
end

function PlaneBinder.GetBornAt(self)
    return PlaneUtils.getBornAt(self.obj)
end

function PlaneBinder.GetDuration(self)
    local Origin = self:GetOrigin()
    local Target = self:GetTarget()
    local Speed = self:GetSpeed()

    assert(Speed > 0, "speed must be > 0")

    return (Target - Origin).Magnitude / Speed
end

function PlaneBinder.GetPositionAt(self, elapsed)
    local Origin = self:GetOrigin()

    if not Origin then
        return
    end

    local Target = self:GetTarget()

    if not Target then
        return
    end

    local Duration = self:GetDuration()

    return PlaneUtils.getPositionAt(elapsed, Origin, Target, PlaneConsts.DRIFT_WIDTH, Duration)
end

return Binder.new(PlaneConsts.TAG_NAME, PlaneBinder)
