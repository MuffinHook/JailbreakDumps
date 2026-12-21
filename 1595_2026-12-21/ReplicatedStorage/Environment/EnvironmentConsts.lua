local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.App.RunUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Enumer = require(ReplicatedStorage.Std.Enumer)

return TableUtils.requireValidIndexAndFreeze({
    TIME_OF_DAY_ATTR_NAME = "TimeOfDay",
    PRECIPITATION_ATTR_NAME = "Precipitation",
    SNOW = false,
    TIME_OF_DAY_ENUM = Enumer({ "Day", "Night" }),
    PRECIPITATION_ENUM = Enumer({ "Rain", "None" })
})
