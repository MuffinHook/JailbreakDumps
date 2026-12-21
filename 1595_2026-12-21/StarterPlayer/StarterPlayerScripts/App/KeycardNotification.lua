local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Notification = require(ReplicatedStorage.Game.Notification)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local connection
local v1 = false
local v2 = false

connection = InventoryItemBinder:GetClassAddedSignal():Connect(function(inventoryItem)
    if not v1 and inventoryItem:GetOwner() == Players.LocalPlayer and inventoryItem:GetName() == "Key" then
        Notification.new({
            Text = "This keycard grants you access into Police doors and Bank vaults!"
        })
        v1 = true
    elseif not v2 then
        if inventoryItem:GetOwner() == Players.LocalPlayer and inventoryItem:GetName() == "CrimeKey" then
            Notification.new({
                Text = "This crime card grants you access into Criminal Bases!"
            })
            v2 = true
        end
    end

    if v1 and v2 then
        connection:Disconnect()
    end
end)
