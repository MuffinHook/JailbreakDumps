local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local DoorConsts = require(script.Parent.DoorConsts)
local DoorUtils = require(script.Parent.DoorUtils)
local Door = {}

Door.__index = Door

function Door.new(model, p1)
    local self = {}

    setmetatable(self, Door)
    self._maid = Maid.new()
    self._updateCallback = nil
    self._maid:GiveTask(model:GetAttributeChangedSignal(DoorConsts.OPEN_ATTR_NAME):Connect(function()
        local v1 = if model:GetAttribute(DoorConsts.OPEN_ATTR_NAME) == true then 1 else 0

        self:_updateEndJ(model, v1)
    end))
    self._maid:GiveTask(model:GetAttributeChangedSignal(DoorConsts.MAX_ANGLE_ATTR_NAME):Connect(function()
        local pctOpen = model:GetAttribute(DoorConsts.PCT_OPEN_ATTR_NAME)

        if pctOpen == nil then
            pctOpen = if model:GetAttribute(DoorConsts.OPEN_ATTR_NAME) then 1 else 0
        end

        self:_updateEndJ(model, pctOpen)
    end))
    self._maid:GiveTask(model:GetAttributeChangedSignal(DoorConsts.PCT_OPEN_ATTR_NAME):Connect(function()
        self:_updateEndJ(model, (model:GetAttribute(DoorConsts.PCT_OPEN_ATTR_NAME)))
    end))
    self._maid:GiveTask(RxInstanceUtils.observeProperty(model, "PrimaryPart", function(p2, maid)
        if p2 then
            maid:GiveTask(RxInstanceUtils.observeProperty(p1.innerModel, "PrimaryPart", function(p3)
                if p3 then
                    local pctOpen = model:GetAttribute(DoorConsts.PCT_OPEN_ATTR_NAME)

                    if pctOpen == nil then
                        pctOpen = if model:GetAttribute(DoorConsts.OPEN_ATTR_NAME) then 1 else 0
                    end

                    self._lastJ = pctOpen
                    self:_updateEndJ(model, pctOpen, true)
                end
            end))
        end
    end))

    return self
end

function Door.SetUpdateCallback(self, updateCallback)
    self._updateCallback = updateCallback

    return function()
        if self._updateCallback == updateCallback then
            self._updateCallback = nil

            return true
        end

        return false
    end
end

function Door._updateEndJ(self, model, p6, p7)
    local innerModel = model:FindFirstChild(DoorConsts.INNER_MODEL_NAME)
    local PrimaryPart = model.PrimaryPart
    local duration = model:GetAttribute(DoorConsts.DURATION_ATTR_NAME)
    local shouldSwing = model:GetAttribute(DoorConsts.SHOULD_SWING_ATTR_NAME)
    local maxAngle = model:GetAttribute(DoorConsts.MAX_ANGLE_ATTR_NAME)
    local motorObj = PrimaryPart:FindFirstChild(DoorConsts.MOTOR_OBJ_NAME)
    local v2 = Enum.EasingDirection[model:GetAttribute(DoorConsts.EASING_DIRECTION_ATTR_NAME)]
    local v3 = Enum.EasingStyle[model:GetAttribute(DoorConsts.EASING_STYLE_ATTR_NAME)]
    local v4 = if shouldSwing then maxAngle else innerModel.PrimaryPart.Size.X
    local lastValue = p6 * v4

    if not p7 then
        local v5 = lastValue - self._lastValue
        local v6 = math.abs(v5) / math.abs(v4) * duration
        local startTime = os.clock()
        local n1 = 0

        self._maid._animator = RunService.Heartbeat:Connect(function()
            local now = os.clock()
            local alpha = (now - startTime) / v6
            local Value = TweenService:GetValue(alpha, v3, v2)
            local v7 = Value - n1

            n1 = Value

            local lastValue2 = self._lastValue + v5 * v7

            if v6 <= now - startTime then
                lastValue2 = lastValue
                self._maid._animator = nil
            end

            self._lastValue = lastValue2
            DoorUtils.setValueRaw(PrimaryPart, innerModel, motorObj, shouldSwing, lastValue2)

            if self._updateCallback then
                self._updateCallback(lastValue2, (math.abs(lastValue2 / v5)))
            end
        end)
    else
        self._lastValue = lastValue
        DoorUtils.setValue(model, lastValue)

        if self._updateCallback then
            self._updateCallback(lastValue)
        end
    end
end

function Door.Destroy(self)
    self._maid:Destroy()
    self._maid = nil
    setmetatable(self, nil)
end

return Door
