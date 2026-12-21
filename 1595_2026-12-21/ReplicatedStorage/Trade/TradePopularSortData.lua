local TradePopularSortData = {}

function TradePopularSortData.setPopularTradeItemData(popularTradeItemData)
    TradePopularSortData._popularTradeItemData = popularTradeItemData
end

function TradePopularSortData.getPopularTradeItemData()
    return TradePopularSortData._popularTradeItemData
end

return TradePopularSortData
