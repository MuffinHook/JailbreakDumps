local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DuffelBagBinder = require(ReplicatedStorage.Game.DuffelBag.DuffelBagBinder)
local OilRigBinder = require(ReplicatedStorage.OilRig.OilRigBinder)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)

OilRigBinder:Start()
DuffelBagBinder:GetClassAddedSignal():Connect(function(duffelBag)
    local maid = Maid.new()

    local function handleRobbery()
        maid:DoCleaning()

        local Robbery = duffelBag:GetRobbery()

        if duffelBag:GetOwner() == Players.LocalPlayer and Robbery == RobberyConsts.ENUM_ROBBERY.OIL_RIG then
            local sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 1837697591, {
                Looped = true,
                Volume = 0.4,
                Group = game:GetService("SoundService").RobberyMusic
            })

            maid:GiveTask(function()
                Audio.promiseFadeTo(sound, 0, 0.5):andThen(function()
                    sound:Destroy()
                end)
            end)
        end
    end

    handleRobbery()
    duffelBag._maid:GiveTask(duffelBag:GetRobberyChangedSignal():Connect(handleRobbery))
    duffelBag._maid:GiveTask(maid)
end)
