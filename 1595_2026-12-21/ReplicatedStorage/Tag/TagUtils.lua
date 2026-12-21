local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local TagUtils = {}

function TagUtils.isPointInTag(p1, tag)
    for _, value in ipairs(CollectionService:GetTagged(tag)) do
        assert(value:IsA("BasePart"))

        if RegionUtils.CastPoint({
            c = value.CFrame,
            s = value.Size
        }, p1) then
            return true
        end
    end

    return false
end

return TagUtils
