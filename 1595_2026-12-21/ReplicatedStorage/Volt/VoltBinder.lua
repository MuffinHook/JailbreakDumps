local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local VoltConsts = require(ReplicatedStorage.Volt.VoltConsts)
local VoltBinder = {}

VoltBinder.__index = VoltBinder
setmetatable(VoltBinder, BaseObject)

function VoltBinder.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, VoltBinder)

    local Engine = self.obj.Engine

    self.maid:GiveTask(RunService.Heartbeat:Connect(function()
        local engineSound = Engine:FindFirstChild(VoltConsts.ENGINE_SOUND_NAME)
        local speed = Engine.Velocity.Magnitude

        if engineSound then
            engineSound.PlaybackSpeed = (math.abs(speed) + 5) / 150
        end
    end))

    return self
end

return Binder.new(VoltConsts.TAG_NAME, VoltBinder)
