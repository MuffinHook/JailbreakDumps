local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Spring = require(ReplicatedStorage.Std.Spring)
local HotbarItemConsts = require(script.Parent.HotbarItemConsts)
local HotbarItemRes = require(script.Parent.HotbarItemRes)
local HotbarItemUtils = require(script.Parent.HotbarItemUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local HotbarItem = {}

HotbarItem.__index = HotbarItem

function HotbarItem.new(obj)
    local self = {}

    setmetatable(self, HotbarItem)
    self.obj = obj
    self._maid = Maid.new()

    if self:GetOwner() == Players.LocalPlayer then
        self:_setupLocal()
    end

    self.lastDroppedAt = 0

    return self
end

function HotbarItem.GetOwner(self)
    local ParentParent = self.obj.Parent.Parent

    assert(ParentParent.Parent == game:GetService("Players"), "this hotbarItem is not a valid descendant of a player")

    return ParentParent
end

function HotbarItem.SetKeyCode(self, keyCode)
    self.keyCode = keyCode
end

function HotbarItem.SetBindText(self, text)
    self._button.Index.Visible = text ~= nil

    if text then
        self._button.Index.Text = text
    end
end

function HotbarItem.SetDropVisible(self, value)
    assert(typeof(value) == "boolean", "value must be a boolean")
    self._button.Drop.Visible = value
end

function HotbarItem._setupLocal(self)
    local clone = HotbarItemRes.presetFrame:Clone()

    clone.Parent = HotbarItemRes.gui.Container
    self._frame = clone
    self._button = clone.Button
    self._maid:GiveTask(self._frame)
    self:_setupDisplayOrder()
    self:_setupImageSrc()
    self:_setupDragging()
    self.onDragStarted = Signal.new()
    self._maid:GiveTask(self.onDragStarted)
    self.sizeSpring = Spring.new(1, 0, 0.5, 50)
    self.spinSpring = Spring.new(0, 0, 0.8, 20)

    local function handleEquipped()
        local equipped = InventoryItemUtils.getEquipped(self.obj)

        self._button.BackgroundTransparency = if equipped then 0.6 else 0.4
        self:SetSize(if equipped then HotbarItemRes.getEquippedSize() else HotbarItemRes.getIdleSize())
    end

    self._maid:GiveTask(InventoryItemUtils.getEquippedSignal(self.obj):Connect(handleEquipped))
    self._maid:GiveTask(HotbarItemRes.onLayoutChanged:Connect(handleEquipped))

    local equipped = InventoryItemUtils.getEquipped(self.obj)

    self._button.BackgroundTransparency = if equipped then 0.6 else 0.4
    self:SetSize(if equipped then HotbarItemRes.getEquippedSize() else HotbarItemRes.getIdleSize())
    self._maid:GiveTask(self._button.Drop.MouseButton1Down:Connect(function()
        self:GetInventoryItem():AttemptDrop()
        self.lastDroppedAt = os.clock()
    end))
end

function HotbarItem._setupDisplayOrder(self)
    local function update()
        local layoutOrder = HotbarItemUtils.getDisplayOrder(self.obj) or 0

        self._frame.LayoutOrder = layoutOrder
    end

    local layoutOrder = HotbarItemUtils.getDisplayOrder(self.obj) or 0

    self._frame.LayoutOrder = layoutOrder
    self._maid:GiveTask(self.obj:GetAttributeChangedSignal(HotbarItemConsts.DISPLAY_ORDER_ATTR_NAME):Connect(update))
end

function HotbarItem._setupImageSrc(self)
    local function update()
        local image = HotbarItemUtils.getImageSrc(self.obj) or ""

        self._button.Icon.Image = image
    end

    local image = HotbarItemUtils.getImageSrc(self.obj) or ""

    self._button.Icon.Image = image
    self._maid:GiveTask(self.obj:GetAttributeChangedSignal(HotbarItemConsts.IMAGE_SRC_ATTR_NAME):Connect(update))
end

function HotbarItem._setupDragging(self)
    self._maid:GiveTask(self._button.MouseButton1Down:Connect(function()
        self:_onPressStarted()
    end))
    self._maid:GiveTask(self._button.MouseButton1Up:Connect(function()
        self:_onPressEnded()
    end))
    self._maid:GiveTask(self._button.MouseLeave:Connect(function()
        local _dragDelayTask = self._dragDelayTask

        if _dragDelayTask and coroutine.status(_dragDelayTask) ~= "dead" then
            task.cancel(_dragDelayTask)
        end
    end))
end

function HotbarItem._onPressStarted(self)
    local pressCounter = (self._pressCounter or 0) + 1

    self._pressCounter = pressCounter
    self._pressCounterAtStart = self._pressCounter
    self._dragDelayTask = task.delay(HotbarItemConsts.MIN_DRAG_DURATION, function()
        if self._pressCounter ~= pressCounter then
            return
        end

        self._pressCounter += 1
        self.onDragStarted:Fire()
    end)
end

function HotbarItem._onPressEnded(self)
    if os.clock() - self.lastDroppedAt < 0.1 or self._pressCounter ~= self._pressCounterAtStart then
        return
    end

    self._pressCounter = (self._pressCounter or 0) + 1
    self:GetInventoryItem():AttemptSelect()
end

function HotbarItem.GetInventoryItem(self)
    return InventoryItemBinder:Get(self.obj)
end

function HotbarItem.SetSize(self, size)
    self.sizeSpring:SetTarget(size)
    self._maid.springHeartbeat = RunService.Heartbeat:Connect(function()
        local v1, v2 = self.sizeSpring:Update()

        if math.abs(size - v1) < 0.001 and math.abs(v2) < 0.001 then
            self._maid.springHeartbeat = nil
            v1 = size
        end

        self._frame.Size = UDim2.new(v1, 0, v1, 0)

        local n1 = 0
        local n2 = 0
        local idleSize = HotbarItemRes.getIdleSize()

        if HotbarItemRes.shouldUseVertical() then
            n1 = math.floor(-(v1 - idleSize) * 20 + 0.5)
        elseif HotbarItemRes.isPcHorizontal() then
            n2 = math.floor(-(v1 - idleSize) * 30 + 0.5)
        end

        self._button.Position = UDim2.new(0, n1, 0, n2)
    end)
end

function HotbarItem.Spin(self)
    self.spinSpring:SetTarget(360)
    self.spinSpring.p = 0
    self._maid.spinHeartbeat = RunService.Heartbeat:Connect(function()
        local rotation, v3 = self.spinSpring:Update()

        if math.abs(360 - rotation) < 0.001 and math.abs(v3) < 0.001 then
            self._maid.spinHeartbeat = nil
            rotation = 0
        end

        self._button.Icon.Rotation = rotation
    end)
end

function HotbarItem.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

return HotbarItem
