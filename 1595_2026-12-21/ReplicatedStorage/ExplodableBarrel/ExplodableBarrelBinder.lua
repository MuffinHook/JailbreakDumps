local ReplicatedStorage = game:GetService("ReplicatedStorage")
local C4Utils = require(ReplicatedStorage.Game.C4.C4Utils)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Joint = require(ReplicatedStorage.Std.Joint)
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local ExplodableBarrel = {}

ExplodableBarrel.__index = ExplodableBarrel
setmetatable(ExplodableBarrel, BaseObject)

function ExplodableBarrel.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, ExplodableBarrel)
    self.exploded = false
    self.visualModel = assert(instance:FindFirstChild("Visual"), "no visual model found")

    local ExplodeRemote = instance:FindFirstChild("ExplodeRemote")

    self.maid:GiveTask(ExplodeRemote.OnClientEvent:Connect(function()
        self:Explode()
    end))

    return self
end

function ExplodableBarrel.Explode(self)
    if self.exploded then
        warn("barrel already exploded")

        return
    end

    self.exploded = true

    local clone = self.visualModel:Clone()

    task.delay(5, function()
        clone:Destroy()
    end)
    PartUtils.setCanTouch(clone, false)
    self.visualModel:Destroy()
    clone.Parent = workspace

    local PrimaryPart = clone.PrimaryPart

    Joint.WeldAllTo(clone, PrimaryPart)
    C4Utils.explosionVisual(PrimaryPart.Position)

    local Attachment = Instance.new("Attachment")

    Attachment.Parent = PrimaryPart

    local VectorForce = Instance.new("VectorForce")

    VectorForce.Attachment0 = Attachment
    VectorForce.RelativeTo = Enum.ActuatorRelativeTo.World
    VectorForce.Force = Vector3.new(0, workspace.Gravity * PrimaryPart.AssemblyMass * 0.5, 0)
    VectorForce.Parent = PrimaryPart
    PrimaryPart.AssemblyLinearVelocity += Vector3.new(0, math.sqrt(2 * workspace.Gravity * 0.5 * 20), 0)
    PrimaryPart.AssemblyAngularVelocity += GeomUtils.randomPointInSphere() * 10
end

return Binder.new("ExplodableBarrel", ExplodableBarrel)
