local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local RunUtils = require(ReplicatedStorage.App.RunUtils)

return TableUtils.requireValidIndexAndFreeze({
    SPAWN_DEBOUNCE_PHYSICAL = 5,
    NUM_SAVE_SLOTS = 20,
    NUM_FREE_SAVE_SLOTS = 10,
    SPAWN_DEBOUNCE_NON_PREMIUM = if RunUtils.isMainWorld() then 90 else 30,
    SPAWN_DEBOUNCE_PREMIUM = if RunUtils.isMainWorld() then 60 else 10
})
