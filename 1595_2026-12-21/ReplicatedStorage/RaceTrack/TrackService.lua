local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local TrackService = {}

TrackService.screenText, TrackService.updateScreenText = Roact.createBinding("")

return TrackService
