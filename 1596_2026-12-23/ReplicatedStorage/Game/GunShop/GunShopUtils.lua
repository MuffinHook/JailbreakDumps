local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemDataUtils = require(ReplicatedStorage.App.ItemDataUtils)
local Localization = require(ReplicatedStorage.Module.Localization)
local Data = script.Parent.Data
local GunShopUtils = {}

GunShopUtils.mapCategoryData = {}
GunShopUtils.allData = {}
GunShopUtils.takesAmmo = {}

for _, child in ipairs(Data:GetChildren()) do
    GunShopUtils.mapCategoryData[child.Name] = require(child)
end

for _, value in pairs(GunShopUtils.mapCategoryData) do
    for _, v1 in ipairs(value) do
        table.insert(GunShopUtils.allData, v1)

        if v1.For then
            GunShopUtils.takesAmmo[v1.For] = true
        end
    end
end

function GunShopUtils.getCategoryData(category)
    local categoryData = GunShopUtils.mapCategoryData[category]

    if not categoryData then
        error(("No data exists for category: %s"):format(category))
    end

    return categoryData
end

function GunShopUtils.getAllData()
    return GunShopUtils.allData
end

function GunShopUtils.doesTakeAmmo(item)
    return GunShopUtils.takesAmmo[item]
end

function GunShopUtils.getDamage(p1: string, p2: number)
    local config = ItemDataUtils.getConfig(p1)

    if not config then
        return nil
    end

    if config.DamageFun then
        return (config.DamageFun(p2))
    end

    return (assert(config.Damage))
end

function GunShopUtils.getMaxTotalAmmoForItem(item)
    return if GunShopUtils.doesTakeAmmo(item) then ItemDataUtils.getConfig(item).MagSize else nil
end

function GunShopUtils.getTranslatedTitleFromName(name)
    local v2, v3 = Localization:AttemptFormatByKey("Item2." .. name)

    return v2 and v3 or name
end

return GunShopUtils
