local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Interval = require(ReplicatedStorage.Std.Interval)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local HomeBinder = require(script.Parent.HomeBinder)
local HomeSystem = {}

HomeSystem._currentStandingHome = nil
HomeSystem.onEntered = Signal.new()
HomeSystem.onExited = Signal.new()

function HomeSystem.init()
    HomeBinder:Start()
    Interval.every(0.25):Connect(function()
        local currentStandingHome = HomeSystem.queryCurrentStandingHome()

        if HomeSystem._currentStandingHome ~= currentStandingHome then
            local _currentStandingHome = HomeSystem._currentStandingHome

            HomeSystem._currentStandingHome = currentStandingHome

            if currentStandingHome then
                HomeSystem.onEntered:Fire(currentStandingHome)
            else
                HomeSystem.onExited:Fire(_currentStandingHome)
            end
        end
    end)
end

function HomeSystem.queryCurrentStandingHome()
    local rootPart = PlayerUtils.getRootPart(LocalPlayer)

    if not rootPart then
        return
    end

    local Position = rootPart.Position

    for _, value in ipairs(HomeBinder:GetAll()) do
        if value:IsPointInStandingPrism(Position) then
            return value
        end
    end
end

return HomeSystem
