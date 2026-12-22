local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Signal = require(ReplicatedStorage.Std.Signal)
local Interval = require(ReplicatedStorage.Std.Interval)
local Countdown = {}

Countdown.__index = Countdown
setmetatable(Countdown, BaseObject)

function Countdown.new(deadlineUnix: number)
    assert(deadlineUnix ~= nil, "Missing deadlineUnix")

    local self = BaseObject.new(nil)

    setmetatable(self, Countdown)
    self.deadlineUnix = deadlineUnix
    self.onTick = Signal.new()
    self.maid:GiveTask(self.onTick)
    self.onFinished = Signal.new()
    self.maid:GiveTask(self.onFinished)
    self.finished = false
    self.maid.tickInterval = Interval.every(1):Connect(function()
        local Remaining = self:GetRemaining()

        if Remaining <= 0 then
            self.onTick:Fire(Remaining)

            if not self.finished then
                self.onFinished:Fire(Remaining)
            end

            self.finished = true
            self.maid.tickInterval = nil
        else
            self.onTick:Fire(Remaining)
        end
    end)

    return self
end

function Countdown.GetNowUnix(self)
    return DateTime.now().UnixTimestamp
end

function Countdown.GetRemaining(self)
    return self.deadlineUnix - self:GetNowUnix()
end

function Countdown.IsFinished(self)
    return self.finished
end

return Countdown
