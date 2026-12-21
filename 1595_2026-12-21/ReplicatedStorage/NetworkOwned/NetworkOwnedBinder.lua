local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local NetworkOwnedConsts = require(ReplicatedStorage.NetworkOwned.NetworkOwnedConsts)
local NetworkOwned = {}

NetworkOwned.__index = NetworkOwned
setmetatable(NetworkOwned, BaseObject)

function NetworkOwned.new(p1, manifest)
    local self = BaseObject.new(p1)

    setmetatable(self, NetworkOwned)
    self.manifest = manifest

    return self
end

function NetworkOwned.GetOwner(self)
    local Value = self.manifest.networkOwnerIdObj.Value

    return (Players:GetPlayerByUserId(Value))
end

function NetworkOwned.GetOwnerChangedSignal(self)
    return self.manifest.networkOwnerIdObj.Changed
end

return ManifestBinder.new("NetworkOwned", {
    networkOwnerIdObj = NetworkOwnedConsts.NETWORK_OWNER_ID_OBJ_NAME
}, NetworkOwned)
