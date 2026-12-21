local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
require(ReplicatedStorage.App.RunConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    AMOUNT_VALUE_NAME = "Amount",
    MAXIMUM_VALUE_NAME = "Maximum",
    DEADLINE_VALUE_NAME = "Deadline",
    ROBBERY_ID_VALUE_NAME = "RobberyId",
    CHOOSE_ROBBERY_REMOTE_NAME = "ChooseRobbery",
    VAULT_INTERACT_REMOTE_NAME = "VaultInteract",
    ARMING_TEAM_ID_ATTR_NAME = "ArmingTeamId",
    MIN_PLAYERS_TO_ARM_VAULT = 1,
    VAULT_MONEY_PER_ARREST = 200,
    VAULT_BAG_MULTIPLE = 0.3,
    VAULT_BAG_MULTIPLE_VIP = 0.05,
    CASH_PER_COLLECT = 100,
    MAX_AMOUNT_STORED = 5000,
    ARM_COUNTDOWN_TIME = if RunUtils.isStudio() then 2 else 10,
    TIMER_DURATION = if RunUtils.isStudio() then 45 else 600
})
