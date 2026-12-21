local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Settings = require(ReplicatedStorage.Resource.Settings)
local Signal = require(ReplicatedStorage.Std.Signal)
local WindowGroup = require(ReplicatedStorage.Module.Window.WindowGroup)
local GameUtil = {}

GameUtil.OnTeamChanged = Signal.new()
GameUtil.Team = Settings.EnumTeam.Prisoner
GameUtil.Schedule = nil
GameUtil.bounty = 0
GameUtil.onBountyChanged = Signal.new()
GameUtil.removeDeathGui = Signal.new()
GameUtil.removeDeathLighting = nil

local windowGroup = WindowGroup.new()

function GameUtil.getCenterWindowGroup()
    return windowGroup
end

return GameUtil
