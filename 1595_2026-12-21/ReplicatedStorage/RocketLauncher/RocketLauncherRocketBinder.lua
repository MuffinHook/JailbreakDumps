local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RocketLauncherConsts = require(ReplicatedStorage.RocketLauncher.RocketLauncherConsts)
local RocketLauncherUtils = require(ReplicatedStorage.RocketLauncher.RocketLauncherUtils)
local SeekingMissileBinder = require(ReplicatedStorage.SeekingMissile.SeekingMissileBinder)
local SeekingMissileConsts = require(ReplicatedStorage.SeekingMissile.SeekingMissileConsts)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local RocketLauncherRocketBinder = {}

RocketLauncherRocketBinder.__index = RocketLauncherRocketBinder
setmetatable(RocketLauncherRocketBinder, BaseObject)

function RocketLauncherRocketBinder.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, RocketLauncherRocketBinder)
    assert(CollectionService:HasTag(self.obj, SeekingMissileConsts.TAG_NAME), "Must be seeking missile")
    SeekingMissileBinder:Promise(self.obj):andThen(function(p2)
        p2.onExploded:Connect(function(p3)
            RocketLauncherUtils.explodeAt(p3)
        end)
    end)

    return self
end

return Binder.new(RocketLauncherConsts.ROCKET_TAG_NAME, RocketLauncherRocketBinder)
