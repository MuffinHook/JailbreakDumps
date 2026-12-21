local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local PlayerDataConsts = {
    AUTO_SAVE_INTERVAL = 30,
    SEMAPHORE_SORTED_MAP_NUM_SHARDS = 20,
    TIMES_TO_RETRY_SEMAPHORE_OPERATION = 60,
    DELAY_BETWEEN_SEMAPHORE_OPERATION_RETRIES = 1,
    VEHICLE_ITEM_TYPE = "Vehicle",
    VEHICLE_CUSTOMIZATION_ITEM_TYPE = "VehicleCustomization",
    HOME_ITEM_ITEM_TYPE = "HomeItem",
    ITEM_SKIN_ITEM_TYPE = "ItemSkin",
    SAFE_ITEM_TYPE = "Safe",
    CONSUMABLE_ITEM_TYPE = "Consumable"
}

PlayerDataConsts.SEMAPHORE_EXPIRATION_TIME = PlayerDataConsts.AUTO_SAVE_INTERVAL * 2 + 60
PlayerDataConsts.FUNCTION_TYPES = {
    "Defaults",
    PlayerDataConsts.VEHICLE_ITEM_TYPE,
    PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE,
    PlayerDataConsts.HOME_ITEM_ITEM_TYPE,
    PlayerDataConsts.ITEM_SKIN_ITEM_TYPE,
    PlayerDataConsts.SAFE_ITEM_TYPE,
    PlayerDataConsts.CONSUMABLE_ITEM_TYPE
}
PlayerDataConsts.FUNCTION_TYPE_TO_INDEX = {}

for i, value in ipairs(PlayerDataConsts.FUNCTION_TYPES) do
    PlayerDataConsts.FUNCTION_TYPE_TO_INDEX[value] = i
end

PlayerDataConsts.ITEM_TYPE_SET = {}

for _, value in ipairs(PlayerDataConsts.FUNCTION_TYPES) do
    if value ~= "Defaults" then
        PlayerDataConsts.ITEM_TYPE_SET[value] = true
    end
end

return TableUtils.requireValidIndexAndFreeze(PlayerDataConsts)
