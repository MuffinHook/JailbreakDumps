local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Sword = {}

Sword.Price = 20000
Sword.ImageId = Settings.Images.Sword
Sword.EquipTime = 0.5

return Sword
