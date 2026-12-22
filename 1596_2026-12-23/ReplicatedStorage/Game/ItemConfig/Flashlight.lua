local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Flashlight = {}

Flashlight.Price = 1000
Flashlight.ImageId = Settings.Images.Flashlight

return Flashlight
