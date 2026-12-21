local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local InventoryItemBinder = require(script.Parent.InventoryItemBinder)
local InventoryItemUtils = require(script.Parent.InventoryItemUtils)
local InventoryItemOwnerBinder = require(script.Parent.InventoryItemOwnerBinder)
local InventoryItemSystem = {}

InventoryItemSystem.onInventoryItemEquipped = Signal.new()
InventoryItemSystem.onInventoryItemUnequipped = Signal.new()
InventoryItemSystem._equipConditions = {}
InventoryItemSystem._unequipConditions = {}

function InventoryItemSystem.init()
    local function handleInventoryItemAdded(inventoryItem)
        local equipped

        local function handleEquipped()
            local v1 = inventoryItem:GetOwner() or false
            local equipped2 = InventoryItemUtils.getEquipped(inventoryItem.obj)

            if not v1 or equipped2 == equipped then
                return
            end

            equipped = equipped2

            if equipped2 then
                InventoryItemSystem.onInventoryItemEquipped:Fire(inventoryItem)
            else
                InventoryItemSystem.onInventoryItemUnequipped:Fire(inventoryItem)
            end
        end

        handleEquipped()
        inventoryItem._maid:GiveTask(InventoryItemUtils.getEquippedSignal(inventoryItem.obj):Connect(handleEquipped))

        if not inventoryItem:GetOwner() then
            inventoryItem._maid:GivePromise(inventoryItem:PromiseOwner():andThen(handleEquipped))
        end
    end

    InventoryItemBinder:GetClassAddedSignal():Connect(handleInventoryItemAdded)

    local function handleInventoryItemRemoved(inventoryItem)
        if InventoryItemUtils.getEquipped(inventoryItem.obj) then
            InventoryItemSystem.onInventoryItemUnequipped:Fire(inventoryItem)
        end
    end

    InventoryItemBinder:GetClassRemovingSignal():Connect(handleInventoryItemRemoved)
    InventoryItemBinder:GetClassAddedSignal():Connect(function(inventoryItem)
        inventoryItem._maid:GiveTask(inventoryItem.onAttemptSelect:Connect(function()
            local equipped = InventoryItemUtils.getEquipped(inventoryItem.obj)

            if InventoryItemSystem.unequipAll() and not equipped then
                InventoryItemSystem.toggleEquip(inventoryItem)
            end
        end))
    end)
    InventoryItemBinder:Start()
    InventoryItemOwnerBinder:Start()
    InventoryItemSystem.addUnequipCondition(function(p1)
        if InventoryItemUtils.getLocked(p1.obj) then
            return false
        end

        return true
    end)
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            return
        end

        if (input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1)
            and ActionButtonKeybindService.matchesInput("drop", input.KeyCode) then
            local equippedFor = InventoryItemSystem.getEquippedFor(Players.LocalPlayer)

            for _, value in ipairs(equippedFor) do
                value:AttemptDrop()
            end
        end
    end)
end

function InventoryItemSystem.addEquipCondition(equipCondition)
    table.insert(InventoryItemSystem._equipConditions, equipCondition)
end

function InventoryItemSystem.addUnequipCondition(unequipCondition)
    table.insert(InventoryItemSystem._unequipConditions, unequipCondition)
end

function InventoryItemSystem.unequipAll()
    local inventoryItemsFor = InventoryItemSystem.getInventoryItemsFor(Players.LocalPlayer)

    for _, value in ipairs(inventoryItemsFor) do
        if InventoryItemUtils.getEquipped(value.obj) then
            for _, unequipCondition in ipairs(InventoryItemSystem._unequipConditions) do
                if not unequipCondition(value) then
                    return false
                end
            end

            value:AttemptSetEquipped(false)
        end
    end

    return true
end

function InventoryItemSystem.toggleEquip(inventoryItem)
    if not InventoryItemUtils.getEquipped(inventoryItem.obj) then
        for _, equipCondition in ipairs(InventoryItemSystem._equipConditions) do
            if not equipCondition(inventoryItem) then
                return
            end
        end

        inventoryItem:AttemptSetEquipped(true)
    else
        for _, unequipCondition in ipairs(InventoryItemSystem._unequipConditions) do
            if not unequipCondition(inventoryItem) then
                return
            end
        end

        inventoryItem:AttemptSetEquipped(false)
    end

    return true
end

function InventoryItemSystem.getInventoryItemsFor(p2)
    return TableUtils.filter(InventoryItemBinder:GetAll(), function(p3)
        return p3:GetOwner() == p2
    end)
end

function InventoryItemSystem.getInventoryItemsOfInventoryValue(p4)
    return BinderUtils.getChildren(InventoryItemBinder, p4)
end

function InventoryItemSystem.getEquipped()
    return TableUtils.filter(InventoryItemBinder:GetAll(), function(p5)
        return InventoryItemUtils.getEquipped(p5.obj)
    end)
end

function InventoryItemSystem.getEquippedFor(player)
    return TableUtils.filter(InventoryItemSystem.getEquipped(), function(p6)
        return p6:GetOwner() == player
    end)
end

function InventoryItemSystem.playerHasItem(p7, p8)
    for _, value in ipairs(InventoryItemSystem.getInventoryItemsFor(p7)) do
        if value:GetName() == p8 then
            return true
        end
    end

    return false
end

return InventoryItemSystem
