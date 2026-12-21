local SaleConsts = require(script.Parent.SaleConsts)
local SaleUtils = {}

function SaleUtils.getNumSalesPassed()
    return (math.floor((workspace:GetServerTimeNow() - SaleConsts.FIRST_SALE_START_TIMESTAMP) / SaleConsts.SALE_DURATION_SECONDS))
end

function SaleUtils.getNextSaleTime()
    local numSalesPassed = SaleUtils.getNumSalesPassed()

    return SaleConsts.FIRST_SALE_START_TIMESTAMP + (numSalesPassed + 1) * SaleConsts.SALE_DURATION_SECONDS
end

function SaleUtils.getTimeToNextSale()
    return SaleUtils.getNextSaleTime() - workspace:GetServerTimeNow()
end

function SaleUtils.formatRemaining(p1)
    p1 = math.max(0, p1)

    local v1 = math.floor(p1 / 86400)
    local v2 = math.floor(p1 % 86400 / 3600)
    local v3 = math.floor(p1 % 3600 / 60)
    local v4 = math.floor(p1 % 60)

    if v1 > 0 then
        return ("%dd %dh %dm %ds"):format(v1, v2, v3, v4)
    end

    if v2 > 0 then
        return ("%dh %dm %ds"):format(v2, v3, v4)
    end

    if v3 > 0 then
        return ("%dm %ds"):format(v3, v4)
    end

    return ("%ds"):format(v4)
end

return SaleUtils
