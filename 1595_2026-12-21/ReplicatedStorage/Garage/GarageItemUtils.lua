local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local GarageItemUtils = {}

function GarageItemUtils.getVehicleCustomizationItemOwned(p1, p2)
    local itemOwnedCategoryName = GarageItemUtils.translateToItemOwnedCategoryName(p1)

    return ItemUtils.createVehicleCustomizationItemTable(itemOwnedCategoryName, p2)
end

function GarageItemUtils.translateToItemOwnedCategoryName(p3)
    if OwnershipConsts.COLOR_CATEGORY_TYPES[p3] then
        return "Color"
    end

    if OwnershipConsts.TEXTURE_CATEGORY_TYPES[p3] then
        return "Texture"
    end

    return p3
end

return GarageItemUtils
