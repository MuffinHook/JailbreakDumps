local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local NetObjPoolItemBinder = require(ReplicatedStorage.NetObjPool.NetObjPoolItemBinder)
local NetObjPool = {}

NetObjPool.__index = NetObjPool
setmetatable(NetObjPool, BaseObject)

function NetObjPool.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, NetObjPool)

    return self
end

function NetObjPool.Get(self)
    local v1

    for _, v2 in NetObjPoolItemBinder:GetAll() do
        if v2:GetPoolObj() == self.obj and v2:GetActive() == true then
            v1 = v2
            break
        end
    end

    if not v1 then
        error("Nothing exists in this pool...")
    end

    return v1
end

return Binder.new("NetObjPool", NetObjPool)
