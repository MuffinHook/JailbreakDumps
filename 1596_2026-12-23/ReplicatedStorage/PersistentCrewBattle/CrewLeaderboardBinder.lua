local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local CrewsSurfaceGuiDisplay = require(script.Parent.CrewsSurfaceGuiDisplay)
local PersistentCrewBattleConsts = require(script.Parent.PersistentCrewBattleConsts)
local CrewLeaderboardBinder = {}

CrewLeaderboardBinder.__index = CrewLeaderboardBinder
setmetatable(CrewLeaderboardBinder, BaseObject)

function CrewLeaderboardBinder.new(p1)
    local self = CrewsSurfaceGuiDisplay.new(p1, PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.Leaderboard)

    setmetatable(self, CrewLeaderboardBinder)

    return self
end

return Binder.new(PersistentCrewBattleConsts.CREW_LEADERBOARD_TAG_NAME, CrewLeaderboardBinder)
