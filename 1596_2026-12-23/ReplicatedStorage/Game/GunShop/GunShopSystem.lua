local LocalPlayer = game:GetService("Players").LocalPlayer
game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local Signal = require(ReplicatedStorage.Std.Signal)
local Region = require(ReplicatedStorage.Std.Region)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local GunShopConsts = require(script.Parent.GunShopConsts)
local GunShopSystem = {}

GunShopSystem.onAnyOwned = Signal.new()
GunShopSystem.itemsValue = nil

function GunShopSystem.init()
    waitForChild(LocalPlayer, GunShopConsts.ITEMS_VALUE_NAME):andThen(function(itemsValue)
        GunShopSystem.itemsValue = itemsValue
        itemsValue.ChildAdded:Connect(function(child)
            local Name = child.Name

            GunShopSystem.onAnyOwned:Fire(Name)
        end)
    end):catch(warn)

    local GunShopUI = require(script.Parent.GunShopUI)
    local region = Region.new(RegionUtils.ConditionPlayer)
    local region2 = Region.new(RegionUtils.ConditionPlayer)

    region.OnObjAdded:Connect(function()
        if not GunShopUI.isOpen() then
            GunShopUI.open()
        end
    end)
    region.OnObjRemoved:Connect(function()
        if GunShopUI.isOpen() then
            GunShopUI.close()
        end
    end)
    region2.OnObjAdded:Connect(function()
        if not GunShopUI.isOpen() then
            GunShopUI.open("Train")
        end
    end)
    region2.OnObjRemoved:Connect(function()
        if GunShopUI.isOpen() then
            GunShopUI.close()
        end
    end)

    local function updatePrisms()
        region.Prisms = {}

        for _, gunShopRegion in ipairs(CollectionService:GetTagged("GunShopRegion")) do
            region:AddPart(gunShopRegion)
        end
    end

    updatePrisms()
    CollectionService:GetInstanceAddedSignal("GunShopRegion"):Connect(updatePrisms)
    CollectionService:GetInstanceRemovedSignal("GunShopRegion"):Connect(updatePrisms)
    Interval.every(0.5):Connect(function()
        region2.Prisms = {}

        for _, trainGunShopRegion in ipairs(CollectionService:GetTagged("TrainGunShopRegion")) do
            region2:AddPart(trainGunShopRegion)
        end

        region:Update({ LocalPlayer }, true)
        region2:Update({ LocalPlayer }, true)
    end)
end

function GunShopSystem.doesPlayerOwn(name)
    return LocalPlayer:WaitForChild(GunShopConsts.ITEMS_VALUE_NAME):FindFirstChild(name) ~= nil
end

return GunShopSystem
