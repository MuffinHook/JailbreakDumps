local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
require(ReplicatedStorage.Inventory.InventoryItemSystem)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local HoldEService = {}

function HoldEService.init()
    HoldEService._button = {
        name = "holdE",
        primary = true,
        priority = 1050,
        noSink = true,
        saturateTo = 0,
        image = "rbxassetid://10770151584",
        keyCodes = { Enum.KeyCode.E, Enum.KeyCode.ButtonY },
        onPressed = function()
            CircleAction.Press()
        end,
        onReleased = function()
            HoldEService._suppressAutoPress = false
            CircleAction.Release()
        end
    }
    ActionButtonService.add(HoldEService._button)
    CircleAction.onVisibilityChanged:Connect(function(p1, p2)
        local _button = HoldEService._button

        if not _button._pressed then
            return
        end

        if p2 and not InputUtils.isTouch() then
            HoldEService._suppressAutoPress = true
        end

        if p1 and not HoldEService._suppressAutoPress then
            local Spec = CircleAction.Spec

            if not Spec or not Spec.Mash then
                _button.onPressed()
            end
        end
    end)

    local function updateVisibility(p3)
        local Equipped = ItemSystem.GetEquipped(Players.LocalPlayer)
        local v1 = not VehicleUtils.GetLocalVehiclePacket()
        local v2 = not Equipped or Equipped.ShootBegin == nil
        local v3 = if v2 or Equipped == nil then 1050 else 775

        if HoldEService._button.disabled == v1 or p3 then
            ActionButtonService.setButtonEnabled(HoldEService._button, v1)
        end

        ActionButtonService.setButtonPrimary(HoldEService._button, v2)
        ActionButtonService.setButtonPriority(HoldEService._button, v3)
    end

    updateVisibility(true)

    local function handleItem(inventoryItem)
        inventoryItem._maid:GiveTask(inventoryItem:GetEquippedSignal():Connect(function()
            if inventoryItem:GetOwner() == Players.LocalPlayer then
                updateVisibility()
            end
        end))

        if inventoryItem:GetOwner() == Players.LocalPlayer then
            inventoryItem._maid:GiveTask(function()
                updateVisibility()
            end)
        end
    end

    for _, inventoryItem in InventoryItemBinder:GetAll() do
        handleItem(inventoryItem)
    end

    InventoryItemBinder:GetClassAddedSignal():Connect(handleItem)
    VehicleUtils.OnVehicleEntered:Connect(function(_)
        updateVisibility()
    end)
    VehicleUtils.OnVehicleExited:Connect(function(_)
        updateVisibility()
    end)
end

return HoldEService
