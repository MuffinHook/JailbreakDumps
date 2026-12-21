local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Promise = require(ReplicatedStorage.Std.Promise)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local InventoryItemConsts = require(script.Parent.InventoryItemConsts)
local InventoryItemUtils = require(script.Parent.InventoryItemUtils)
local InventoryItemOwnerBinder = require(script.Parent.InventoryItemOwnerBinder)
local InventoryItem = {}

InventoryItem.__index = InventoryItem

function InventoryItem.new(obj)
    local self = {}

    setmetatable(self, InventoryItem)
    self.obj = obj
    self._maid = Maid.new()
    self.onAttemptSelect = Signal.new()
    self._maid:GiveTask(self.onAttemptSelect)
    self.onAttemptDrop = Signal.new()
    self._maid:GiveTask(self.onAttemptDrop)
    self._maid:GiveTask(function()
        InventoryItemUtils.setEquipped(self.obj, false)
    end)
    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, InventoryItemConsts.EQUIP_REMOTE_NAME, function(remote, maid)
        maid:GiveTask(remote.OnClientEvent:Connect(function()
            self:AttemptSelect()
        end))
    end))

    local function update()
        local equipped = obj:GetAttribute(InventoryItemConsts.EQUIPPED_ATTR_NAME) or 0

        if (obj:GetAttribute(InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME) or 0) < equipped then
            obj:SetAttribute(InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME, equipped)
        end
    end

    self._maid:GiveTask(obj:GetAttributeChangedSignal(InventoryItemConsts.EQUIPPED_ATTR_NAME):Connect(update))

    local equipped = obj:GetAttribute(InventoryItemConsts.EQUIPPED_ATTR_NAME) or 0

    if (obj:GetAttribute(InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME) or 0) < equipped then
        obj:SetAttribute(InventoryItemConsts.EQUIPPED_LOCAL_ATTR_NAME, equipped)
    end

    self._overriddenOwner = nil

    return self
end

function InventoryItem.GetName(self)
    return InventoryItemUtils.getName(self.obj)
end

function InventoryItem.GetOwner(self)
    local ParentParent = self.obj.Parent.Parent

    if not ParentParent then
        return
    end

    local inventoryItemOwnerBinder = InventoryItemOwnerBinder:Get(ParentParent)

    if inventoryItemOwnerBinder then
        return inventoryItemOwnerBinder
    end

    if ParentParent.Parent == game:GetService("Players") then
        return ParentParent
    end
end

function InventoryItem.PromiseOwner(self)
    local ParentParent = self.obj.Parent.Parent

    if not ParentParent then
        return
    end

    if ParentParent.Parent == game:GetService("Players") then
        return Promise.resolve(ParentParent)
    end

    return InventoryItemOwnerBinder:Promise(ParentParent)
end

function InventoryItem.GetAttr(self, ...)
    return InventoryItemUtils.getAttr(self.obj, ...)
end

function InventoryItem.SetAttr(self, ...)
    InventoryItemUtils.setAttr(self.obj, ...)
end

function InventoryItem.GetEquipped(self, ...)
    return InventoryItemUtils.getEquipped(self.obj, ...)
end

function InventoryItem.SetEquipped(self, ...)
    InventoryItemUtils.setEquipped(self.obj, ...)
end

function InventoryItem.GetEquippedSignal(self)
    return InventoryItemUtils.getEquippedSignal(self.obj)
end

function InventoryItem.AttemptSetEquipped(self, value)
    assert(value ~= nil, "missing value")
    InventoryItemUtils.setEquipped(self.obj, value)
    self.obj:FindFirstChild(InventoryItemConsts.EQUIP_REMOTE_NAME):FireServer(value)
end

function InventoryItem.AttemptSelect(self)
    self.onAttemptSelect:Fire()
end

function InventoryItem.AttemptDrop(self)
    self.onAttemptDrop:Fire()
end

function InventoryItem.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

return InventoryItem
