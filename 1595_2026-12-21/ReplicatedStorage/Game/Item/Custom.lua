local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Parent = script.Parent
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Basic = require(Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local Custom = {}

Custom.__ClassName = "Custom"
Custom.__index = Custom
setmetatable(Custom, Basic)

function Custom.new(p1, p2, p3)
    local v1 = TableUtils.deepCopy(t1)
    local ItemOffset = InventoryItemUtils.getAttr(p2, "ItemOffset")

    if ItemOffset then
        v1.Motion.Hip.Springs.ItemOffset = ItemOffset
    end

    local self = Basic.new(p1, p2, v1, p3)

    self.__ClassName = InventoryItemUtils.getName(p2)
    setmetatable(self, Custom)
    self:DefaultDisableCamLock()

    return self
end

function Custom.GetLeftArmPosition(_)
    return nil
end

function Custom.InputBegan(self, input, p6)
    Basic.InputBegan(self, input, p6)

    if (input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2) and self.Local then
        self:BroadcastInputBegan(input)
    end
end

function Custom.InputEnded(_)
end

return Custom
