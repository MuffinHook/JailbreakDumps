local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local NetObjPoolItemConsts = require(ReplicatedStorage.NetObjPool.NetObjPoolItemConsts)
local NetObjPoolItem = {}

NetObjPoolItem.__index = NetObjPoolItem
setmetatable(NetObjPoolItem, BaseObject)

function NetObjPoolItem.new(p1, manifest)
    local self = BaseObject.new(p1)

    setmetatable(self, NetObjPoolItem)
    self.manifest = manifest
    self.runMaid = Maid.new()
    self.maid:GiveTask(self.runMaid)

    local function update()
        if self:GetActive() then
            self:_run()
        else
            self.runMaid:DoCleaning()
        end
    end

    if self:GetActive() then
        self:_run()
    else
        self.runMaid:DoCleaning()
    end

    self.maid:GiveTask(manifest.activeObj.Changed:Connect(update))

    return self
end

function NetObjPoolItem.GetPoolObj(self)
    return self.manifest.poolObjPtr.Value
end

function NetObjPoolItem.GetActive(self)
    return self.manifest.activeObj.Value
end

function NetObjPoolItem.SetActive(self, value)
    self.manifest.activeObj.Value = value
end

function NetObjPoolItem._run(self)
    self.runMaid:DoCleaning()
    self._mapTransparency = {}

    local function hideObj(instance)
        if instance:IsA("BasePart") then
            self._mapTransparency[instance] = instance.Transparency
            instance.Transparency = 1
        end
    end

    local obj = self.obj

    if obj:IsA("BasePart") then
        self._mapTransparency[obj] = obj.Transparency
        obj.Transparency = 1
    end

    self.runMaid:GiveTask(RxInstanceUtils.observeDescendants(obj, hideObj))

    if obj:IsA("BasePart") then
        obj.Anchored = true
        self.runMaid:GiveTask(function()
            obj.Anchored = false
        end)
        obj.CFrame = CFrame.new(0, -200, 0)
    elseif obj:IsA("Model") then
        self.runMaid:GiveTask(RxInstanceUtils.observeProperty(obj, "PrimaryPart", function(part, maid)
            if part then
                part.Anchored = true
                maid:GiveTask(function()
                    part.Anchored = false
                end)
                part.CFrame = CFrame.new(0, -200, 0)
            end
        end))
    end

    self.runMaid:GiveTask(function()
        for key, transparency in self._mapTransparency do
            key.Transparency = transparency
        end

        self._mapTransparency = nil
    end)
end

return ManifestBinder.new("NetObjPoolItem", {
    poolObjPtr = NetObjPoolItemConsts.POOL_OBJ_PTR_NAME,
    activeObj = NetObjPoolItemConsts.ACTIVE_OBJ_NAME
}, NetObjPoolItem)
