local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    MAX_BOUNTY = 25000,
    ROADSPIKE_BOUNTY_PERCENTAGE = 0.1,
    DEFAULT_CRIMINAL_MONEY_EARNED_TO_BOUNTY_PROPORTION = 0.3,
    MUSEUM_ASSIST_BOUNTY_MULT = 0.1,
    POLICE_KILL_BOUNTY = 250,
    SMALL_VIP_SERVER_BOUNTY_MULTIPLIER = 0.1,
    SMALL_VIP_SERVER_MAX_SIZE = 10,
    AVERAGE_BOUNTY_STEP_SIZE_FOR_NOTIFICATION = 4000,
    NOTIFICATION_COOLDOWN_SECONDS = 60,
    BOARD_TAG_NAME = "BountyBoard",
    BOARD_LIST_TAG_NAME = "BountyBoardActiveFrame",
    ROBBERY_CRIMINAL_MONEY_EARNED_TO_BOUNTY_PROPORTION_OVERRIDE = {
        [RobberyConsts.ENUM_ROBBERY.MONEY_TRUCK] = 0
    },
    ROBBERY_TO_MINIMUM_BOUNTY_MAP = {
        [RobberyConsts.ENUM_ROBBERY.TRAIN_CARGO] = 800,
        [RobberyConsts.ENUM_ROBBERY.TRAIN_PASSENGER] = 800,
        [RobberyConsts.ENUM_ROBBERY.CARGO_SHIP] = 800,
        [RobberyConsts.ENUM_ROBBERY.STORE_DONUT] = 500,
        [RobberyConsts.ENUM_ROBBERY.STORE_GAS] = 500,
        [RobberyConsts.ENUM_ROBBERY.STORE_GROCERY] = 500,
        [RobberyConsts.ENUM_ROBBERY.CARGO_PLANE] = 1500,
        [RobberyConsts.ENUM_ROBBERY.POWER_PLANT] = 1000,
        [RobberyConsts.ENUM_ROBBERY.MONEY_TRUCK] = 0,
        [RobberyConsts.ENUM_ROBBERY.JEWELRY] = 1000,
        [RobberyConsts.ENUM_ROBBERY.MUSEUM] = 1250,
        [RobberyConsts.ENUM_ROBBERY.BANK] = 1500,
        [RobberyConsts.ENUM_ROBBERY.TOMB] = 1500,
        [RobberyConsts.ENUM_ROBBERY.CROWN_JEWEL] = 1500,
        [RobberyConsts.ENUM_ROBBERY.MANSION] = 2000,
        [RobberyConsts.ENUM_ROBBERY.OIL_RIG] = 1750,
        [RobberyConsts.ENUM_ROBBERY.DEALERSHIP] = 2500
    }
})
