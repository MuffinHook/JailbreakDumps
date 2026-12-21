local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local mapHooked = {}
local HumanoidUnloadService = {}

HumanoidUnloadService.onHumanoidAdded = Signal.new()
HumanoidUnloadService.onHumanoidRemoving = Signal.new()
HumanoidUnloadService.mapHooked = mapHooked

return HumanoidUnloadService
