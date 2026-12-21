local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local RobberyBonusConsts = {
    SPINNER_TOTAL_NUM_CARDS = 35,
    SPINNER_DURATION = 5,
    MANSION_SPIN_DURATION_MULTIPLIER = 1.5,
    FIREWORK_FX_REMOTE_NAME = "RobberyBonusFireworkFx",
    ROBBERY_BONUS_REWARD_SPINNER_TOPIC = "RobberyBonusReward"
}

RobberyBonusConsts.SPINNER_STOP_INDEX = RobberyBonusConsts.SPINNER_TOTAL_NUM_CARDS - 3

return TableUtils.requireValidIndexAndFreeze(RobberyBonusConsts)
