local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local setupAnimations = require(ReplicatedStorage.NPC.setupAnimations)
local NPCUtils = require(ReplicatedStorage.NPC.NPCUtils)
local NPCShared = require(ReplicatedStorage.NPC.NPCShared)
local NPC = {}

NPC.__index = NPC

function NPC.new(obj, manifest)
    local self = {}

    setmetatable(self, NPC)
    self.maid = Maid.new()
    self._maid = self.maid
    self.obj = obj
    self.manifest = manifest
    self.humanoid = manifest.humanoid
    self._humanoid = self.humanoid
    self.maid:GiveTask(task.delay(0.5, function()
        self.maid:GiveTask(setupAnimations(obj))
    end))
    NPCShared.setup(self)

    return self
end

function NPC.IsLocallyOwned(self)
    return NPCUtils.getNetworkOwner(self.obj) == Players.LocalPlayer
end

function NPC.GetTargetType(self)
    return NPCUtils.getTargetType(self.obj)
end

function NPC.SetTargetType(self, targetType)
    NPCUtils.setTargetType(self.obj, targetType)
end

function NPC.GetTarget(self)
    return NPCUtils.getTarget(self.obj)
end

function NPC.SetLookAt(self, p6, p7)
    NPCUtils.setLookAt(self.obj, p6, p7)
end

function NPC.Destroy(self)
    self.maid:Destroy()
    setmetatable(self, nil)
end

return NPC
