local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CircleActionUtils = require(script.Parent.CircleActionUtils)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local UI = require(ReplicatedStorage.Module.UI)
local CircleAction = {}

CircleAction.__index = CircleAction
setmetatable(CircleAction, BaseObject)

function CircleAction.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, CircleAction)

    local OnPressedRemote = instance:WaitForChild("OnPressedRemote")

    local function preUpdateFun(p1)
        p1.Enabled = not (instance:GetAttribute("CircleActionDisabled") == true)
        p1.Duration = instance:GetAttribute("CircleActionDuration") or 0
        p1.Timed = p1.Duration > 0.001

        local tagPart = CircleActionUtils.getTagPart(instance)

        if instance:IsA("Model") then
            p1.ValidRoot = instance
        end

        p1.Part = tagPart
        p1.Name = instance:GetAttribute("CircleActionText") or instance.Name
        p1.Dist = instance:GetAttribute("CircleActionDist") or 10
    end

    local t1 = {
        Name = "[### MISSING ###]",
        Timed = false,
        Dist = 0,
        Enabled = true,
        PreUpdatePeriod = 0.2,
        Callback = function(_, p3)
            OnPressedRemote:FireServer(p3)

            return true
        end,
        PreUpdateFun = preUpdateFun
    }

    self.maid:GiveTask(UI.CircleAction.Add(t1, instance))

    return self
end

return Binder.new("CircleAction", CircleAction)
