local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local PlayerStatusConsts = {
    PAID_UNBAN_STATUS_NAME = "PaidUnbanned",
    BANNED_STATUS_NAME = "Banned",
    HAS_DONE_BAN_COUNT_NAME = "BanCount"
}

return TableUtils.requireValidIndexAndFreeze(PlayerStatusConsts)
