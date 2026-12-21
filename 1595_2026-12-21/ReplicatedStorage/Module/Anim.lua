local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local Anim = {}

Anim.__index = Anim

function Anim.new(duration)
    assert(duration)
    assert(duration > 0)

    local self = {}

    setmetatable(self, Anim)
    self.Maid = Maid.new()
    self.Duration = duration
    self.BornAt = os.clock()
    self.OnCompleted = Signal.new()
    self.Maid:GiveTask(self.OnCompleted)
    self.OnCanceled = Signal.new()
    self.Maid:GiveTask(self.OnCanceled)
    self.IsCompleted = false

    return self
end

function Anim.Update(self)
    local alpha = (os.clock() - self.BornAt) / self.Duration

    if alpha >= 1 and self.IsCompleted == false then
        self.IsCompleted = true
        self.OnCompleted:Fire()
    end

    return (math.clamp(alpha, 0, 1))
end

function Anim.Destroy(self)
    if self.Maid == nil then
        return
    end

    local Maid = self.Maid

    self.Maid = nil

    if self.IsCompleted == false then
        self.OnCanceled:Fire()
    end

    Maid:Destroy()
end

return Anim
