local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local VaultDoorPuzzleConsts = {
    NUM_BLINKS_ATTR_NAME = "NumBlinks",
    MIN_TIME_BETWEEN_BLINKS_ATTR_NAME = "MinTimeBetweenBlinks",
    MAX_TIME_BETWEEN_BLINKS_ATTR_NAME = "MaxTimeBetweenBlinks"
}

return TableUtils.requireValidIndexAndFreeze(VaultDoorPuzzleConsts)
