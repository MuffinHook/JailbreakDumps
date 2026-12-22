local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RadioService = require(ReplicatedStorage.Radio.RadioService)
local RadioController = require(ReplicatedStorage.Radio.RadioController)

RadioService.init()
RadioController.init()
