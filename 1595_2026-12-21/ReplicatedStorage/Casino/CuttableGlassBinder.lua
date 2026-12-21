local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local CuttableGlass = {}

CuttableGlass.__index = CuttableGlass
setmetatable(CuttableGlass, BaseObject)

function CuttableGlass.new(validRoot, p1)
    local self = BaseObject.new(validRoot)

    setmetatable(self, CuttableGlass)

    local function action(_, p3)
        if p3 then
            validRoot:FindFirstChild("CutRemote"):FireServer()

            return true
        end
    end

    local function preUpdateFun(p4)
        p4.Enabled = validRoot:GetAttribute("IsCut") == false
    end

    local t1 = {
        Name = "Break",
        NoRay = true,
        Timed = true,
        Duration = 0.5,
        Dist = 8,
        PreUpdatePeriod = 0.5,
        Attachment = p1.promptAttachment,
        ValidRoot = validRoot,
        Callback = action,
        PreUpdateFun = preUpdateFun
    }

    CircleAction.Add(t1, validRoot)
    self.maid:GiveTask(function()
        CircleAction.Remove(validRoot)
    end)

    return self
end

return ManifestBinder.new("CuttableGlass", {
    holeAttachment = "Hole",
    promptAttachment = "Prompt"
}, CuttableGlass)
