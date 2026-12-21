local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local DoorConsts = require(ReplicatedStorage.Door2.DoorConsts)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local SpinnerConsts = require(script.Parent.SpinnerConsts)
local SpinnerBinder = {}

SpinnerBinder.__index = SpinnerBinder
setmetatable(SpinnerBinder, BaseObject)

function SpinnerBinder.new(instance, manifest)
    local self = BaseObject.new(instance)

    setmetatable(self, SpinnerBinder)
    self.manifest = manifest
    self._pos = 0
    self._vel = 0
    self:_updateSpinning()
    self.maid:GiveTask(instance:GetAttributeChangedSignal(SpinnerConsts.ENABLED_ATTR_NAME):Connect(function()
        self:_updateSpinning()
    end))
    self._fadeOut = false

    return self
end

function SpinnerBinder._updateSpinning(self)
    if self.obj:GetAttribute(SpinnerConsts.ENABLED_ATTR_NAME) == true then
        local accel = self.obj:GetAttribute(SpinnerConsts.ACCEL_ATTR_NAME) or 1
        local dragPct = self.obj:GetAttribute(SpinnerConsts.DRAG_PCT_ATTR_NAME) or 0.05

        self._fadeOut = false
        self.maid.spinning = RunService.Heartbeat:Connect(function(dt)
            if not self._fadeOut then
                self._vel += accel * 1 * dt
            end

            self._vel *= 1 - dragPct
            self._pos += self._vel * dt
            self.manifest.innerModel:PivotTo(self.obj:GetPivot() * CFrame.Angles(0, self._pos, 0))

            if self._fadeOut and math.abs(self._vel) < 0.1 then
                self.maid.spinning = nil
            end
        end)
    else
        self._fadeOut = true
    end
end

return ManifestBinder.new(SpinnerConsts.TAG_NAME, {
    innerModel = DoorConsts.INNER_MODEL_NAME
}, SpinnerBinder)
