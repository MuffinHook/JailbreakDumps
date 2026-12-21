local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Signal = require(ReplicatedStorage.Std.Signal)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
require(ReplicatedStorage.Std.Maid)
local InventoryItemOwner = {}

InventoryItemOwner.__index = InventoryItemOwner
setmetatable(InventoryItemOwner, BaseObject)

function InventoryItemOwner.new(p1)
    local self = BaseObject.new(p1)

    setmetatable(self, InventoryItemOwner)
    self.Name = p1.Name
    self._onCharacterChanged = Signal.new()

    local function update()
        if p1.Value then
            self.maid.observeChar = RxInstanceUtils.observeProperty(p1.Value, "PrimaryPart", function(p2)
                task.wait()

                if p2 then
                    self.Character = p1.Value
                else
                    self.Character = nil
                end

                self._onCharacterChanged:Fire(self.Character)
            end)
        end
    end

    if p1.Value then
        self.maid.observeChar = RxInstanceUtils.observeProperty(p1.Value, "PrimaryPart", function(p2)
            task.wait()

            if p2 then
                self.Character = p1.Value
            else
                self.Character = nil
            end

            self._onCharacterChanged:Fire(self.Character)
        end)
    end

    self.maid:GiveTask(p1.Changed:Connect(update))

    return self
end

function InventoryItemOwner.GetAttribute(self, p4)
    return self["attr" .. tostring(p4)]
end

function InventoryItemOwner.SetAttribute(self, p6, p7)
    self["attr" .. tostring(p6)] = p7
end

return Binder.new("InventoryItemOwner", InventoryItemOwner)
