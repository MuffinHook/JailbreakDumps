local EnumSort = require(script.Parent.EnumSort)
local SortUtils = {}

function SortUtils.getSortFunc(p1)
    if p1 == EnumSort.Alphabetical then
        return function(a, b)
            local title = a.title
            local title2 = b.title

            if a.isNone then
                title = "\0"
            end

            if b.isNone then
                title2 = "\0"
            end

            return title < title2
        end
    end

    if p1 == EnumSort.Price then
        return function(a, b)
            local priceSortMetric = a.priceSortMetric or a.price or 0

            if a.hidden then
                priceSortMetric = 0
            end

            local priceSortMetric2 = b.priceSortMetric or b.price or 0

            if b.hidden then
                priceSortMetric2 = 0
            end

            if a.isNone or a.limited then
                priceSortMetric = -1
            end

            if b.isNone or b.limited then
                priceSortMetric2 = -1
            end

            return priceSortMetric2 < priceSortMetric
        end
    end

    if p1 == EnumSort.PriceLow then
        return function(a, b)
            local priceSortMetric = a.priceSortMetric or a.price or 0

            if a.hidden then
                priceSortMetric = 0
            end

            local priceSortMetric2 = b.priceSortMetric or b.price or 0

            if b.hidden then
                priceSortMetric2 = 0
            end

            if a.isNone or a.limited then
                priceSortMetric = (1/0)
            end

            if b.isNone or b.limited then
                priceSortMetric2 = (1/0)
            end

            return priceSortMetric < priceSortMetric2
        end
    end

    if p1 == EnumSort.Newest then
        return function(a, b)
            local timeSortMetric = a.timeSortMetric or a.primaryIndex
            local timeSortMetric2 = b.timeSortMetric or b.primaryIndex

            if a.isNone then
                timeSortMetric = (-1/0)
            end

            if b.isNone then
                timeSortMetric2 = (-1/0)
            end

            return timeSortMetric < timeSortMetric2
        end
    end

    if p1 == EnumSort.Popular then
        return function(a, b)
            local salesIndex = a.salesIndex or a.primaryIndex + 9999
            local salesIndex2 = b.salesIndex or b.primaryIndex + 9999

            if a.isNone then
                salesIndex = 0
            end

            if b.isNone then
                salesIndex2 = 0
            end

            return salesIndex < salesIndex2
        end
    end

    error("invalid sort enum passed", p1)
end

function SortUtils.getTradeSortFunc(p2)
    if p2 == EnumSort.Popular then
        return function(a, b)
            local tradePopularMetric = a.tradePopularMetric or 0
            local tradePopularMetric2 = b.tradePopularMetric or 0

            if a.isNone then
                tradePopularMetric = (-1/0)
            end

            if b.isNone then
                tradePopularMetric2 = (-1/0)
            end

            return tradePopularMetric2 < tradePopularMetric
        end
    end

    return SortUtils.getSortFunc(p2)
end

return SortUtils
