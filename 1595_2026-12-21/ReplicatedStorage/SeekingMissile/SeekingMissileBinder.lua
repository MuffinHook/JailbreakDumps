local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local NetworkOwnedBinder = require(ReplicatedStorage.NetworkOwned.NetworkOwnedBinder)
local SeekingMissileConsts = require(ReplicatedStorage.SeekingMissile.SeekingMissileConsts)
local SeekingMissileShared = require(ReplicatedStorage.SeekingMissile.SeekingMissileShared)
local SeekingMissileUtils = require(ReplicatedStorage.SeekingMissile.SeekingMissileUtils)
local SeekingMissileBinder = {}

SeekingMissileBinder.__index = SeekingMissileBinder
setmetatable(SeekingMissileBinder, BaseObject)

function SeekingMissileBinder.new(p1, p2)
    local self = BaseObject.new(p1)

    setmetatable(self, SeekingMissileBinder)
    self.alignOrientation = p2.alignOrientation
    self.vectorForce = p2.vectorForce
    self.targetPartObj = p2.targetPartObj
    self.runMaid = Maid.new()
    self.maid:GiveTask(self.runMaid)
    SeekingMissileShared._init(self)
    self.maid:GiveTask(self.onApplyingThrustChanged:Connect(function()
        p2.applyingThrustRemote:FireServer(self.flagApplyingThrust)
    end))
    self.maid:GiveTask(self.onExploded:Connect(function(...)
        p2.explodeRemote:FireServer(...)
    end))
    self.maid:GiveTask(p2.explodeRemote.OnClientEvent:Connect(function(...)
        self.onExploded:Fire(...)
    end))
    self.maid:GivePromise(NetworkOwnedBinder:Promise(p1):andThen(function(p3)
        local function handle()
            self.runMaid:DoCleaning()

            local Value = p2.targetPartObj.Value
            local targetPos = SeekingMissileUtils.getTargetPos(p1)

            if (Value or targetPos) and p3:GetOwner() then
                SeekingMissileShared._run(self)
            end
        end

        self.runMaid:DoCleaning()

        local Value = p2.targetPartObj.Value
        local targetPos = SeekingMissileUtils.getTargetPos(p1)

        if (Value or targetPos) and p3:GetOwner() then
            SeekingMissileShared._run(self)
        end

        self.maid:GiveTask(p2.targetPartObj.Changed:Connect(handle))
        self.maid:GiveTask(SeekingMissileUtils.getTargetPosChangedSignal(p1):Connect(handle))
        self.maid:GiveTask(p3:GetOwnerChangedSignal():Connect(handle))
    end))

    return self
end

function SeekingMissileBinder.SetTargetPart(self, value)
    self.targetPartObj.Value = value
end

function SeekingMissileBinder.SetTargetPos(self, targetPos)
    SeekingMissileUtils.setTargetPos(self.obj, targetPos)
end

return ManifestBinder.new(SeekingMissileConsts.TAG_NAME, {
    alignOrientation = SeekingMissileConsts.ALIGN_ORIENTATION_NAME,
    vectorForce = SeekingMissileConsts.VECTOR_FORCE_NAME,
    targetPartObj = SeekingMissileConsts.TARGET_PART_OBJ_NAME,
    applyingThrustRemote = SeekingMissileConsts.APPLYING_THRUST_REMOTE_NAME,
    explodeRemote = SeekingMissileConsts.EXPLODE_REMOTE_NAME
}, SeekingMissileBinder)
