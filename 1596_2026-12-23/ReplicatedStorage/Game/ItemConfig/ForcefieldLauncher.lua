local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local ForcefieldLauncher = {}

ForcefieldLauncher.Price = 30000
ForcefieldLauncher.MaxShieldDuration = 11.25
ForcefieldLauncher.MinShieldDuration = 3
ForcefieldLauncher.Reload = 4
ForcefieldLauncher.ImageId = Settings.Images.ForcefieldLauncher

return ForcefieldLauncher
