local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Interval = require(ReplicatedStorage.Std.Interval)
local CollectionService = game:GetService("CollectionService")
local C4Utils = require(ReplicatedStorage.Game.C4.C4Utils)
local Audio = require(ReplicatedStorage.Std.Audio)
local DestructibleSystem = {}

function DestructibleSystem.init()
    local DestructibleBinder = require(script.Parent.DestructibleBinder)

    DestructibleBinder:GetClassAddedSignal():Connect(function(destructible)
        local Prefab = destructible:GetPrefab()

        if CollectionService:HasTag(Prefab, "Tree") then
            destructible._maid:GiveTask(destructible:GetOnHitSignal():Connect(function()
                local MeshPart = destructible:GetInst().MeshPart

                MeshPart.CanCollide = false

                local clone = ReplicatedStorage.Resource.Destructible.LeavesParticle:Clone()
                local Attachment = Instance.new("Attachment")

                Attachment.Parent = MeshPart
                clone.Color = ColorSequence.new(MeshPart.Color)
                clone.Parent = Attachment
                clone:Emit(3)
                clone.Enabled = true
                delay(1.5, function()
                    clone.Enabled = false
                end)
            end))
        elseif CollectionService:HasTag(Prefab, "Powerline") then
            destructible._maid:GiveTask(destructible:GetOnHitSignal():Connect(function()
                local Inst = destructible:GetInst()

                for _, child in ipairs(Inst:GetChildren()) do
                    if child:IsA("BasePart") and child.Name == "Town_Wire" then
                        child.CanCollide = false
                    end
                end

                local MeshPart = Inst.MeshPart

                MeshPart.Attachment.EmitFifteen:Emit(15)
                MeshPart.Attachment.EmitOne:Emit(1)
            end))
        elseif CollectionService:HasTag(Prefab, "GasPump") then
            destructible._maid:GiveTask(destructible:GetOnHitSignal():Connect(function()
                local Inst = destructible:GetInst()

                C4Utils.explosionVisual(Inst.Base.Position)
            end))
        elseif CollectionService:HasTag(Prefab, "Concrete") then
            destructible._maid:GiveTask(destructible:GetOnHitSignal():Connect(function()
                local ConcreteTop = destructible:GetInst().ConcreteTop
                local clone = ReplicatedStorage.Resource.Destructible.ConcreteParticle:Clone()
                local Attachment = Instance.new("Attachment")

                Attachment.Parent = ConcreteTop
                clone.Parent = Attachment
                clone:Emit(1)
                Audio.ObjectLocal(ConcreteTop, 73133715941657)
            end))
        end
    end)
    DestructibleBinder:Start()

    local function handleInsts()
        for v1 in (DestructibleBinder:GetAllSet()) do
            v1:Update()
        end
    end

    Interval.every(2):Connect(handleInsts)
end

return DestructibleSystem
