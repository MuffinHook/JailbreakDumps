local PopularSort = {}

PopularSort._value = require(script.Parent.fallbackPopularSortData)

function PopularSort.setRaw(value)
    PopularSort._value = value
end

function PopularSort.getRaw()
    return PopularSort._value
end

return PopularSort
