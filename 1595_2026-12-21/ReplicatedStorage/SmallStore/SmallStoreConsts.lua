local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Robbery.RobberyConsts)
local Enumer = require(ReplicatedStorage.Std.Enumer)

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    SMALL_STORE_TAG = "SmallStore",
    ROB_REMOTE_NAME = "RobRemote",
    HOLD_DURATION = 10,
    CASH_COLLECT = 750,
    NPC_NAME = "NPC",
    NPC_STATE_ATTR_NAME = "State",
    THREAT_ANIMATION = 113721132181046,
    NPC_STATE = Enumer({ "Sleep", "Idle", "Rob", "Throw" }),
    NPC_ANIMATIONS = {
        Sleep = 84352754577395,
        Idle = 507766388,
        Rob = 92519319868329,
        Throw = 108111751987462
    }
})
