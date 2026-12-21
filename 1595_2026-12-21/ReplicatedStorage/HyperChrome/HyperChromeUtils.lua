local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local HyperChromeUtils = {}

function HyperChromeUtils.getName(key, i)
    return HyperChromeConsts.HYPERCHROME_PREFIX .. key .. HyperChromeConsts.LEVEL_PREFIX .. i
end

function HyperChromeUtils.getItemGroupName(p1)
    return HyperChromeConsts.HYPERCHROME_PREFIX .. p1
end

function HyperChromeUtils.getLevelFromName(name)
    return (tonumber(string.match(name, HyperChromeConsts.LEVEL_PREFIX .. "(.*)")))
end

function HyperChromeUtils.getColorFromName(name)
    return string.match(name, HyperChromeConsts.HYPERCHROME_PREFIX .. "(.*)" .. HyperChromeConsts.LEVEL_PREFIX)
end

local t1 = {}
local COLOR_TO_INFO_MAP = HyperChromeConsts.COLOR_TO_INFO_MAP
local MAX_LEVEL = HyperChromeConsts.MAX_LEVEL
local seen = {}
local key_2s = {}

for key, _ in COLOR_TO_INFO_MAP do
    for i = 1, MAX_LEVEL do
        table.insert(t1, (HyperChromeUtils.getName(key, i)))
        seen[key] = true
    end
end

for key2, _ in seen do
    table.insert(key_2s, key2)
end

function HyperChromeUtils.getListOfHyperChromeNames()
    return t1
end

local t2 = {
    [HyperChromeConsts.COLOR_SHIFT_NAME] = true
}

for _, value in t1 do
    t2[value] = true
end

function HyperChromeUtils.isHyperChromeName(itemName)
    return t2[itemName] == true
end

function HyperChromeUtils.isHyperChromeItem(item)
    if item.ItemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
        and item.CategoryName == "Color"
        and HyperChromeUtils.isHyperChromeName(item.ItemName) then
        return true
    end

    return false
end

function HyperChromeUtils.getColors()
    return key_2s
end

return HyperChromeUtils
