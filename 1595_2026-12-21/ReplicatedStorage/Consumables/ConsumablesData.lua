local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local ConsumablesData = {
    MansionInvite = {
        NoTrade = true
    }
}

return TableUtils.requireValidIndexAndFreeze(ConsumablesData)
