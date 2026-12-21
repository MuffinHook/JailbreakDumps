local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local SmokeGrenadeBinder = require(script.Parent.SmokeGrenadeBinder)
local SmokeGrenadeSystem = {}

function SmokeGrenadeSystem.init()
    SmokeGrenadeBinder:Start()

    local function hide(p1)
        p1._obj.PrimaryPart.Anchored = true
        p1._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
    end

    SmokeGrenadeBinder:GetClassAddedSignal():Connect(function(smokeGrenade)
        RxInstanceUtils.yieldForProperty(smokeGrenade.obj, "PrimaryPart")

        if smokeGrenade:GetCreator() == LocalPlayer then
            smokeGrenade._obj.PrimaryPart.Anchored = true
            smokeGrenade._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
        end

        smokeGrenade._maid:GiveTask(smokeGrenade._creatorIdValue:GetPropertyChangedSignal("Value"):Connect(function()
            if smokeGrenade:GetCreator() == LocalPlayer then
                smokeGrenade._obj.PrimaryPart.Anchored = true
                smokeGrenade._obj:SetPrimaryPartCFrame(CFrame.new(0, -100, 0))
            end
        end))
    end)
end

return SmokeGrenadeSystem
