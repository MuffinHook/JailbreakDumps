local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local CrewsSurfaceGuiDisplay = require(script.Parent.CrewsSurfaceGuiDisplay)
local PersistentCrewBattleConsts = require(script.Parent.PersistentCrewBattleConsts)
local CrewsInServerDisplayBinder = {}

CrewsInServerDisplayBinder.__index = CrewsInServerDisplayBinder
setmetatable(CrewsInServerDisplayBinder, BaseObject)

function CrewsInServerDisplayBinder.new(p1)
    local self = CrewsSurfaceGuiDisplay.new(p1, PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.CrewsInServer)

    setmetatable(self, CrewsInServerDisplayBinder)

    return self
end

return Binder.new(PersistentCrewBattleConsts.CREWS_IN_SERVER_DISPLAY_TAG_NAME, CrewsInServerDisplayBinder)
