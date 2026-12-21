local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("ServerStorage")
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)

Binder.new("ShootingRangeTarget", function(p1)
    local maid = Maid.new()
    local v1 = true
    local v2

    maid:GiveTask(function()
        v1 = false

        if v2 then
            v2:cancel()
        end
    end)
    maid:GivePromise(DoorUtils.promiseInnerModel(p1):andThen(function(instance)
        task.wait(0.5)

        local ShootingRangePart = instance:FindFirstChild("ShootingRangePart")

        if ShootingRangePart then
            ShootingRangePart.CanCollide = true
        end

        while v1 do
            v2 = Promise.resolve():andThenCall(DoorUtils.setOpen, p1, not DoorUtils.getOpen(p1)):andThenCall(
                Promise.delay,
                DoorUtils.getDuration(p1) or 1
            )
            v2:await()
        end
    end))

    return maid
end):Start()
