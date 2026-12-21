local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local _ = {
    year = 2023,
    month = 7,
    day = 27,
    hour = 17
}
local UnixTimestamp = DateTime.fromUniversalTime(2023, 7, 27, 21).UnixTimestamp

return TableUtils.requireValidIndexAndFreeze({
    SALE_DURATION_SECONDS = 604800,
    NUM_VEHICLE_CUSTOMIZATIONS = 6,
    VEHICLE_CUSTOMIZATION_PRICE_MULTIPLIER = 0.75,
    NUM_VEHICLES = 1,
    VEHICLE_PRICE_MULTIPLIER = 0.9,
    CATEGORY_NAME = "Featured",
    FIRST_SALE_START_TIMESTAMP = UnixTimestamp
})
