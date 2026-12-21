local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C4System = require(ReplicatedStorage.Game.C4.C4System)
local Falling = require(ReplicatedStorage.Game.Falling)
local Paraglide = require(ReplicatedStorage.Game.Paraglide)
local Audio = require(ReplicatedStorage.Std.Audio)
local Binder = require(ReplicatedStorage.Std.Binder)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RateLimiter = require(ReplicatedStorage.Std.RateLimiter)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local LocalPlayer = Players.LocalPlayer
local rateLimiter = RateLimiter.new(1, 3)

local function getVehicleSpeed(model)
    local PrimaryPart = model.PrimaryPart

    if not PrimaryPart then
        return 0
    end

    return PrimaryPart.AssemblyLinearVelocity.Magnitude
end

local function flingPlayer(position: vector)
    local Character = LocalPlayer.Character
    local v1 = Character and Character.PrimaryPart

    if not v1 or v1.CollisionGroup == "PlayersInTrain" or not rateLimiter:UseBudget("VehicleRagdoll") then
        return
    end

    Audio.ObjectLocal(v1, 82708037443413, {
        Volume = 0.5
    })

    if Falling.IsSkydiving() then
        Falling.StopSkydiving()
    end

    if Paraglide.IsFlying() then
        Paraglide.ParachuteStop()
    end

    C4System.onExplode(position, 100000, 60, 60, false, 1)
end

Binder.new("RagdollVehicle", function(model)
    local maid = Maid.new()

    maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model, "Model", function(model2, maid)
        maid:GiveTask(RxInstanceUtils.observeOneChildNamed(model2, "RagdollPart", function(ragdollPart, maid)
            if not ragdollPart:IsA("BasePart") then
                return
            end

            ragdollPart.CanTouch = true
            maid:GiveTask(Audio.ObjectLocal(ragdollPart, 82708037443413, {
                DoNotPlay = true
            }))
            maid:GiveTask(ragdollPart.Touched:Connect(function(hit)
                local ancestorPartHumanoid = CharacterUtils.getAncestorPartHumanoid(hit)

                if not ancestorPartHumanoid
                    or ancestorPartHumanoid.Parent ~= LocalPlayer.Character
                    or VehicleUtils.GetLocalVehiclePacket() ~= nil
                    or ancestorPartHumanoid.RootPart.Position.Y > ragdollPart.Position.Y then
                    return
                end

                local PrimaryPart = model.PrimaryPart

                if not ((if not PrimaryPart then 0 else PrimaryPart.AssemblyLinearVelocity.Magnitude) < 55) then
                    flingPlayer(ragdollPart.Position)
                end
            end))
        end))
    end))

    return maid
end):Start()
