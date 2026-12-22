local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local OwnershipConsts = require(ReplicatedStorage.Ownership.OwnershipConsts)
local Players = game:GetService("Players")
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local TradeTranslationUtils = require(script.Parent.TradeTranslationUtils)
local TradeUtils = {}

function TradeUtils.setPlayerTradeRequestsEnabled(player, value)
    assert(player.Parent == Players, "Incorrect player passed")
    assert(typeof(value) == "boolean", "Incorrect value passed")
    player:SetAttribute(TradeConsts.ARE_TRADE_REQUESTS_ENABLED_ATTR_NAME, value)

    return true
end

function TradeUtils.getPlayerTradeRequestsEnabled(player)
    assert(player.Parent == Players, "Incorrect player passed")

    return player:GetAttribute(TradeConsts.ARE_TRADE_REQUESTS_ENABLED_ATTR_NAME)
end

function TradeUtils.getCategories()
    local categories = {}

    for key in pairs(PlayerDataConsts.ITEM_TYPE_SET) do
        local n1 = (1/0)

        if key == PlayerDataConsts.VEHICLE_ITEM_TYPE then
            n1 = 100
        elseif key == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then
            n1 = 200
        elseif key == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then
            n1 = 300
        elseif key == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
            n1 = 400
        end

        if key == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then
            for _, categoryName in ipairs(OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAMES) do
                if not TradeConsts.MAP_CATEGORY_IGNORE[categoryName] then
                    table.insert(categories, {
                        categoryName = categoryName,
                        categoryTitle = TradeTranslationUtils.getCategoryTitle(categoryName),
                        match = {
                            itemType = key,
                            categoryName = categoryName
                        },
                        sortOrder = n1
                    })
                    n1 += 1
                end
            end
        elseif not TradeConsts.MAP_CATEGORY_IGNORE[key] then
            table.insert(categories, {
                categoryName = key,
                categoryTitle = TradeTranslationUtils.getCategoryTitle(key),
                match = {
                    itemType = key
                },
                sortOrder = n1
            })
        end
    end

    table.sort(categories, function(a, b)
        return a.sortOrder < b.sortOrder
    end)

    return categories
end

return TradeUtils
