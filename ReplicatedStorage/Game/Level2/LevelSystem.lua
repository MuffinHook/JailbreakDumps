local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local LevelConsts = require(script.Parent.LevelConsts)
local LevelSystem = {}

function LevelSystem.init()
    for _, player in ipairs(Players:GetPlayers()) do
        LevelSystem.connectPlayer(player)
    end

    Players.PlayerAdded:Connect(LevelSystem.connectPlayer)
end

function LevelSystem.connectPlayer(p1)
    waitForChild(p1, LevelConsts.LEVEL_VALUE_NAME):andThen(function(instance)
        if LevelSystem._onLevelChangedSignal then
            LevelSystem._onLevelChangedSignal:Fire(p1, instance.Value)
        end

        instance:GetPropertyChangedSignal("Value"):Connect(function()
            if LevelSystem._onLevelChangedSignal then
                LevelSystem._onLevelChangedSignal:Fire(p1, instance.Value)
            end
        end)
    end):catch(warn)
    waitForChild(p1, LevelConsts.EXP_VALUE_NAME):andThen(function(instance)
        if LevelSystem._onExpChangedSignal then
            LevelSystem._onExpChangedSignal:Fire(p1, instance.Value)
        end

        instance:GetPropertyChangedSignal("Value"):Connect(function()
            if LevelSystem._onExpChangedSignal then
                LevelSystem._onExpChangedSignal:Fire(p1, instance.Value)
            end
        end)
    end):catch(warn)
end

function LevelSystem.getOnLevelChangedSignal()
    if LevelSystem._onLevelChangedSignal then
        return LevelSystem._onLevelChangedSignal
    end

    LevelSystem._onLevelChangedSignal = Signal.new()

    return LevelSystem._onLevelChangedSignal
end

function LevelSystem.getOnExpChangedSignal()
    if LevelSystem._onExpChangedSignal then
        return LevelSystem._onExpChangedSignal
    end

    LevelSystem._onExpChangedSignal = Signal.new()

    return LevelSystem._onExpChangedSignal
end

return LevelSystem
