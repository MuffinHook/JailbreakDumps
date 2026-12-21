local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
require(ReplicatedStorage.App.RunUtils)
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Clouds3D = ReplicatedStorage.Resource.Clouds3D
local maid = Maid.new()

local function tweenClouds(p1, p2)
    for _, basePart in Clouds3D:QueryDescendants("BasePart") do
        if not p1 then
            for key, value in p2 do
                basePart[key] = value
            end
        else
            TweenService:Create(basePart, p1, p2):Play()
        end
    end
end

local tweenInfo = TweenInfo.new(1.5)
local tweenInfo2 = TweenInfo.new(2)
local n1 = 0
local started = false

local function startRain()
    started = true
    n1 += 1

    local v1 = n1
    local t1 = {
        Transparency = 1,
        Color = Clouds3D:GetAttribute("Color")
    }

    for _, basePart in Clouds3D:QueryDescendants("BasePart") do
        for key, value in t1 do
            basePart[key] = value
        end
    end

    Clouds3D.Parent = workspace
    tweenClouds(tweenInfo, {
        Transparency = 0
    })
    maid:GiveTask(function()
        tweenClouds(tweenInfo2, {
            Transparency = 1
        })
        task.delay(tweenInfo2.Time, function()
            if n1 == v1 then
                Clouds3D.Parent = ReplicatedStorage.Resource
            end
        end)
    end)
end

local function updateRainingCheck()
    if EnvironmentUtils.getPrecipitation() ~= EnvironmentConsts.PRECIPITATION_ENUM.Rain then
        started = false
        maid:Destroy()

        return false
    end

    if started then
        return false
    end

    maid:Destroy()
    startRain()

    return true
end

EnvironmentUtils.getPrecipitationChangedSignal():Connect(updateRainingCheck)
task.spawn(updateRainingCheck)
