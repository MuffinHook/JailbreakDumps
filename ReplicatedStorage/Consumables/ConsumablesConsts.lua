local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local ConsumablesConsts = {
    UPDATE_CONSUMABLES_REMOTE_NAME = "UpdateConsumables"
}

return TableUtils.requireValidIndexAndFreeze(ConsumablesConsts)
