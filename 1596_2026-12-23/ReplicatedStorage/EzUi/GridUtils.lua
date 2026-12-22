local GridUtils = {}

function GridUtils.getRowRatio(p1)
    local v1 = p1.verticalPaddingRatio * p1.aspectRatio

    return 1 / (1 / (p1.aspectRatio * p1.rowsPerPage) - 1 / v1 - 1 / (v1 * p1.rowsPerPage))
end

function GridUtils.getColRatio(p2, rowRatio)
    local v2 = p2.verticalPaddingRatio * p2.aspectRatio

    rowRatio = rowRatio or GridUtils.getRowRatio(p2)

    return rowRatio / p2.colsPerRow - rowRatio / v2 - rowRatio / v2 / p2.colsPerRow
end

function GridUtils.getScaleX(p3)
    local v3 = p3.verticalPaddingRatio * p3.aspectRatio

    return 1 / p3.colsPerRow - 1 / v3 - 1 / v3 / p3.colsPerRow
end

return GridUtils
