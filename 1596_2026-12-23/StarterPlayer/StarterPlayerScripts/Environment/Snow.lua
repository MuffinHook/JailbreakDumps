local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.App.RunUtils)
local EnvironmentConsts = require(ReplicatedStorage.Environment.EnvironmentConsts)
local EnvironmentUtils = require(ReplicatedStorage.Environment.EnvironmentUtils)
local SnowballProjectile = require(ReplicatedStorage.Environment.SnowballProjectile)
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local Maid = require(ReplicatedStorage.Std.Maid)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local LocalPlayer = Players.LocalPlayer

if not EnvironmentConsts.SNOW then
    return
end

local DefaultSnow = ReplicatedStorage.Resource.DefaultSnow
local maid = Maid.new()

for _, child in DefaultSnow:GetChildren() do
    if child:IsA("BasePart") then
        child.CanCollide = false
        child.CanTouch = false
        child.CanQuery = false
    end
end

local function StartSnow()
    DefaultSnow.Parent = workspace
    maid:GiveTask(function()
        DefaultSnow.Parent = ReplicatedStorage.Resource
    end)

    local v1 = Vector3.new(0, 0, 0)
    local n1 = 0

    maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        debug.profilebegin("snow Update")
        n1 += dt

        if n1 > 0.2 then
            n1 = 0
        end

        local Character = LocalPlayer.Character and LocalPlayer.Character.PrimaryPart

        if Character then
            v1 = Character.Position + Character.Velocity * Vector3.new(1, 0, 1)
        end

        if n1 == 0 then
            local raycastParams = RaycastParams.new()

            raycastParams.FilterDescendantsInstances = {
                workspace.Vehicles,
                LocalPlayer.Character,
                DefaultSnow,
                workspace:FindFirstChild("Clouds")
            }

            local v2 = Raycast.collidable(v1, Vector3.new(0, 1, 0), 100, raycastParams) ~= nil

            if DefaultSnow.RainFall.Rain.Enabled == true and v2 then
                DefaultSnow.RainFall.Rain:Clear()
            end

            DefaultSnow.RainFall.Rain.Enabled = not v2
        end

        if DefaultSnow.RainFall.Rain.Enabled then
            DefaultSnow.RainFall.Position = v1 + Vector3.new(0, 37, 0)
        end

        debug.profileend()
    end))
end

local function UpdateSnowCheck()
    if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
        maid:Destroy()

        return false
    end

    StartSnow()

    return true
end

EnvironmentUtils.getPrecipitationChangedSignal():Connect(function()
    if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
        maid:Destroy()
    else
        StartSnow()
    end
end)

if EnvironmentUtils.getPrecipitation() == EnvironmentConsts.PRECIPITATION_ENUM.Rain then
    maid:Destroy()
else
    StartSnow()
end

local SnowballRemote = ReplicatedStorage.Environment:FindFirstChild("SnowballRemote")

if SnowballRemote then
    SnowballRemote.OnClientEvent:Connect(function(p1, p2)
        SnowballProjectile.throw(p1, p2)
    end)
end

CharacterUtil.OnLocalPunched:Connect(function(p3: CFrame)
    SnowballProjectile.throw(Players.LocalPlayer, p3)
end)
