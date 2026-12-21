game:GetService("ReplicatedStorage")
local TrappedTrapUtils = require(script.Parent.TrappedTrapUtils)
local Event
local TrappedSpikes = {}

function TrappedSpikes.init(p1)
    Event = p1.Event
end

function TrappedSpikes.setup(p2)
    local t1 = {
        doorName = "FakeDoor",
        spikesName = "Spikes",
        referenceName = "Metal",
        regionName = "Region",
        spikeSizeMin = 1.31,
        spikeSizeMax = 5,
        damageAmount = 36,
        audioId = 6909242121,
        doorCloseDelay = 1,
        offsetCf = CFrame.new(-0.00280761719, -1.17230225, 0.356445312, 1, 0, 0, 0, 1, 0, 0, 0, 1)
    }

    TrappedTrapUtils.setup(p2, t1, Event)
end

return TrappedSpikes
