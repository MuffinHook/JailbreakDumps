local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local ActionButtonKeybindDefaults = require(ReplicatedStorage.GameSettings.ActionButtonKeybindDefaults)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local HotbarItemConsts = require(script.Parent.HotbarItemConsts)
local HotbarItemBinder = require(script.Parent.HotbarItemBinder)
local HotbarItemUtils = require(script.Parent.HotbarItemUtils)
local HotbarItemRes = require(script.Parent.HotbarItemRes)
local HotbarItemSystem = {}

HotbarItemSystem.isDragging = false

function HotbarItemSystem.init()
    HotbarItemRes.init()

    local function updateDisplayOrder()
        if HotbarItemSystem.isDragging then
            return
        end

        local sortedHotbarItemsFor = HotbarItemSystem.getSortedHotbarItemsFor(Players.LocalPlayer)
        local ITEM_SLOT_COUNT = ActionButtonKeybindDefaults.ITEM_SLOT_COUNT

        for i = 1, #sortedHotbarItemsFor do
            local v1 = sortedHotbarItemsFor[i]

            if i <= ITEM_SLOT_COUNT then
                local itemSlotName = ActionButtonKeybindDefaults.getItemSlotName(i)
                local effectiveKeyCode = ActionButtonKeybindService.getEffectiveKeyCodeForInput(itemSlotName, false)

                v1:SetKeyCode(effectiveKeyCode)
                v1:SetBindText(InputUtils.formatKeyCodeLabel(effectiveKeyCode))
            else
                v1:SetKeyCode(nil)
                v1:SetBindText(nil)
            end
        end
    end

    ActionButtonKeybindService.onChanged:Connect(updateDisplayOrder)
    HotbarItemBinder:GetClassAddedSignal():Connect(function(hotbarItem)
        if hotbarItem:GetOwner() ~= Players.LocalPlayer then
            return
        end

        local v2 = math.max(unpack(TableUtils.map(HotbarItemSystem.getHotbarItemsFor(hotbarItem:GetOwner()), function(p1)
            local v3 = HotbarItemUtils.getDisplayOrder(p1.obj) or 0

            if v3 > 50 then
                v3 = 0
            end

            return v3
        end)))

        if not HotbarItemUtils.getDisplayOrder(hotbarItem.obj) then
            HotbarItemUtils.setDisplayOrder(hotbarItem.obj, v2 + 1)
        end

        updateDisplayOrder()
        hotbarItem._maid:GiveTask(hotbarItem.obj:GetAttributeChangedSignal(HotbarItemConsts.DISPLAY_ORDER_ATTR_NAME):Connect(updateDisplayOrder))
        hotbarItem._maid:GiveTask(hotbarItem.onDragStarted:Connect(function()
            assert(not HotbarItemSystem.isDragging, "somehow hotbar is already dragging")
            HotbarItemSystem.isDragging = true

            local maid = Maid.new()

            maid:GiveTask(function()
                HotbarItemSystem.isDragging = false
            end)
            hotbarItem._maid._dragMaid = maid

            local sortedHotbarItemsFor = HotbarItemSystem.getSortedHotbarItemsFor(hotbarItem:GetOwner())
            local v4 = #sortedHotbarItemsFor

            hotbarItem:SetSize(HotbarItemRes.getDragSize())
            maid:GiveTask(function()
                local InventoryItem = hotbarItem:GetInventoryItem()

                hotbarItem:SetSize(if InventoryItem then if InventoryItem:GetEquipped() then HotbarItemRes.getEquippedSize() else HotbarItemRes.getIdleSize() else HotbarItemRes.getIdleSize())
                hotbarItem:Spin()
            end)

            local index = table.find(sortedHotbarItemsFor, hotbarItem)
            local v5 = index
            local Parent = hotbarItem._frame.Parent
            local UIListLayout = Parent.UIListLayout
            local v6 = math.max(v4, 1)
            local shouldUseVertical = HotbarItemRes.shouldUseVertical()
            local v7 = if shouldUseVertical then UIListLayout.AbsoluteContentSize.Y else UIListLayout.AbsoluteContentSize.X
            local v8 = if shouldUseVertical then Parent.AbsoluteSize.Y else Parent.AbsoluteSize.X
            local v9 = (if shouldUseVertical then Parent.AbsolutePosition.Y else Parent.AbsolutePosition.X) + v8 * 0.5 - v7 * 0.5
            local v10 = v7 / v6

            maid:GiveTask(RunService.Heartbeat:Connect(function()
                local v11 = UserInputService:GetMouseLocation() - GuiService:GetGuiInset()

                v5 = math.floor(((if shouldUseVertical then v11.Y else v11.X) - v9) / v10) + 1

                if v5 < 1 then
                    v5 = 1
                elseif v4 < v5 then
                    v5 = v4
                end

                for i, value in ipairs(sortedHotbarItemsFor) do
                    HotbarItemUtils.setDisplayOrder(value.obj, HotbarItemUtils.calculateNewIndex(i, index, v5))
                end
            end))
            maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch
                    or input.UserInputType == Enum.UserInputType.Gamepad1 then
                    hotbarItem._maid._dragMaid = nil
                    updateDisplayOrder()
                end
            end))
        end))
        hotbarItem._maid:GivePromise(InventoryItemBinder:Promise(hotbarItem.obj):andThen(function(p2)
            if not p2 then
                return
            end

            hotbarItem._maid:GiveTask(p2:GetEquippedSignal():Connect(function()
                hotbarItem:SetDropVisible(p2:GetEquipped() == true)
            end))

            if p2:GetEquipped() then
                hotbarItem:SetDropVisible(true)
            end
        end))
    end)
    HotbarItemBinder:GetClassRemovingSignal():Connect(function(hotbarItem)
        if hotbarItem:GetOwner() == Players.LocalPlayer then
            task.defer(updateDisplayOrder)
        end
    end)
    HotbarItemBinder:Start()
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            local sortedHotbarItemsFor = HotbarItemSystem.getSortedHotbarItemsFor(Players.LocalPlayer)

            for i = 1, math.min(#sortedHotbarItemsFor, ActionButtonKeybindDefaults.ITEM_SLOT_COUNT) do
                local itemSlotName = ActionButtonKeybindDefaults.getItemSlotName(i)

                if ActionButtonKeybindService.matchesInput(itemSlotName, input.KeyCode) then
                    local hotbarItem = InventoryItemBinder:Get(sortedHotbarItemsFor[i].obj)

                    assert(hotbarItem, "hotbarItem is somehow not simultaneously inventoryItem")
                    hotbarItem:AttemptSelect()

                    return
                end
            end
        end
    end)
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return false
        end

        if input.UserInputType == Enum.UserInputType.Gamepad1 then
            local v12 = if input.KeyCode == Enum.KeyCode.ButtonL1 then -1 elseif input.KeyCode == Enum.KeyCode.ButtonR1 then 1 else nil

            if v12 then
                local equippedFor = InventoryItemSystem.getEquippedFor(Players.LocalPlayer)
                local sortedHotbarItemsFor = HotbarItemSystem.getSortedHotbarItemsFor(Players.LocalPlayer)
                local v13 = equippedFor[1]
                local v14 = if v12 < 0 then #sortedHotbarItemsFor else 1

                if v13 then
                    for i = 1, #sortedHotbarItemsFor do
                        if sortedHotbarItemsFor[i].obj == v13.obj then
                            v14 = i
                            break
                        end
                    end

                    v14 += v12

                    if v14 <= 0 then
                        v14 = 0
                    elseif #sortedHotbarItemsFor + 1 <= v14 then
                        v14 = #sortedHotbarItemsFor + 1
                    end

                    InventoryItemSystem.unequipAll()
                end

                if sortedHotbarItemsFor[v14] then
                    InventoryItemSystem.toggleEquip(sortedHotbarItemsFor[v14]:GetInventoryItem())
                end
            end
        end
    end)
end

function HotbarItemSystem.getHotbarItemsFor(p3)
    return TableUtils.filter(HotbarItemBinder:GetAll(), function(p4)
        return p4:GetOwner() == p3
    end)
end

function HotbarItemSystem.getSortedHotbarItemsFor(p5)
    local hotbarItemsFor = HotbarItemSystem.getHotbarItemsFor(p5)

    table.sort(hotbarItemsFor, function(a, b)
        return (HotbarItemUtils.getDisplayOrder(a.obj) or 0) < (HotbarItemUtils.getDisplayOrder(b.obj) or 0)
    end)

    return hotbarItemsFor
end

return HotbarItemSystem
