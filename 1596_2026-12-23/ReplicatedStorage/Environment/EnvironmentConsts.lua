local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Enumer = require(ReplicatedStorage.Std.Enumer)

return TableUtils.requireValidIndexAndFreeze({
    TIME_OF_DAY_ATTR_NAME = "TimeOfDay",
    PRECIPITATION_ATTR_NAME = "Precipitation",
    TIME_OF_DAY_ENUM = Enumer({ "Day", "Night" }),
    PRECIPITATION_ENUM = Enumer({ "Rain", "None" }),
    SNOW = if RunUtils.isMainWorld() then true else false
})
