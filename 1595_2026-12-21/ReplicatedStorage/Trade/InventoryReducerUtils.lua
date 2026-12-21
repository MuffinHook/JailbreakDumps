local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TradeReducerUtils = require(ReplicatedStorage.Trade.TradeReducerUtils)
local InventoryReducerUtils = {}

function InventoryReducerUtils.setItemsOwned(_, p2)
    assert(p2.itemsOwned ~= nil, "missing itemsOwned")

    local t1 = {}
    local t2 = {}

    for i = 1, #p2.itemsOwned do
        local v1 = p2.itemsOwned[i]
        local itemProps = TradeReducerUtils.buildItemProps(v1)

        if itemProps then
            itemProps.timeSortMetric = -i
            itemProps.primaryIndex = i

            local number = (t2[itemProps.getInstCompare] or 0) + 1

            t2[itemProps.getInstCompare] = number
            itemProps.number = number
            table.insert(t1, itemProps)
        end
    end

    for i = 1, #t1 do
        local v2 = t1[i]

        if t2[v2.getInstCompare] <= 1 then
            v2.number = nil
        end
    end

    return t1
end

return InventoryReducerUtils
