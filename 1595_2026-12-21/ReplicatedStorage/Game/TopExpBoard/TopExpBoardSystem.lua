local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local TopExpBoardConsts = require(script.Parent.TopExpBoardConsts)
local TopExpBoardSystem = {}

function TopExpBoardSystem.init()
    Binder.new(TopExpBoardConsts.TAG_NAME, require(script.Parent.TopExpBoard)):Start()
end

return TopExpBoardSystem
