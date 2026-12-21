game:GetService("ReplicatedStorage")
local TrappedTrapUtils = require(script.Parent.TrappedTrapUtils)
local Event
local TrappedBookshelf = {}

function TrappedBookshelf.init(p1)
    Event = p1.Event
end

function TrappedBookshelf.setup(p2)
    local t1 = {
        doorName = "FakeDoor",
        spikesName = "Spikes",
        referenceName = "Shelving",
        regionName = "Region",
        spikeSizeMin = 1.562,
        spikeSizeMax = 6.534,
        damageAmount = 36,
        audioId = 6909242121,
        doorCloseDelay = 1,
        offsetCf = CFrame.new(0.0900421143, 0.141143799, 0.781, 1, 0, 0, 0, 1, 0, 0, 0, 1)
    }

    TrappedTrapUtils.setup(p2, t1, Event)
end

return TrappedBookshelf
