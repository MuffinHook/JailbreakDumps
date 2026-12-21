local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local GameModeUtils = {}

function GameModeUtils.getGameModeNames()
    local gameModeNames = TableUtils.map(ReplicatedStorage.GameMode.Mode:GetChildren(), function(p1)
        return p1.Name
    end)

    table.insert(gameModeNames, "CrewBattle")

    return gameModeNames
end

function GameModeUtils.getGameModesRunning()
    return CollectionService:GetTagged("GameMode")
end

function GameModeUtils.isThisGameModeRunning(name)
    for _, v1 in GameModeUtils.getGameModesRunning() do
        if v1.Name == name then
            return true
        end
    end

    return false
end

return GameModeUtils
