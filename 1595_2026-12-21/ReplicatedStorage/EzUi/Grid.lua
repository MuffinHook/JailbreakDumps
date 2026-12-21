local EzUi = script:FindFirstAncestor("EzUi")
local Dictionary = require(EzUi.Dictionary)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local GridUtils = require(script.Parent.GridUtils)
local Grid = Roact.PureComponent:extend("Grid")

Grid.defaultProps = {
    rowsPerPage = 3,
    colsPerRow = 9,
    itemAspectRatio = nil,
    canvasHeight = 1,
    infHorizontal = false,
    reverseY = false
}

function Grid.init(_)
end

function Grid.render(self)
    local aspectRatio = self.props.aspectRatio

    if self.props.paddingRatio then
        assert(aspectRatio, "aspectRatio is required when using paddingRatio.")
        assert(self.props.verticalPaddingRatio == nil, "cannot use paddingRatio & verticalPaddingRatio simultaneously.")
        self.props.verticalPaddingRatio = self.props.paddingRatio / aspectRatio
        self.props.paddingRatio = nil
    end

    local v1 = self.props.verticalPaddingRatio * aspectRatio
    local colsPerRow = self.props.colsPerRow
    local rowsPerPage = self.props.rowsPerPage

    if self.props.itemAspectRatio then
        rowsPerPage = colsPerRow / aspectRatio * self.props.itemAspectRatio
        self.props.rowsPerPage = rowsPerPage
    end

    local rowRatio = GridUtils.getRowRatio(self.props)
    local colRatio = GridUtils.getColRatio(self.props, rowRatio)
    local itemDefaults = self.props.itemDefaults or {}
    local count = #self.props.items
    local canvasHeight = self.props.canvasHeight
    local t1 = {}

    for i = 1, count do
        local infHorizontal = self.props.infHorizontal
        local rowIndex, colIndex

        if infHorizontal then
            rowIndex = 1
            colIndex = i
        else
            rowIndex = math.floor((i - 1) / colsPerRow) + 1
            colIndex = (i - 1) % colsPerRow + 1
        end

        if self.props.reverseY then
            rowIndex = rowsPerPage - rowIndex + 1
        end

        local size = UDim2.new(colRatio / rowRatio, 0, aspectRatio * 1 / rowRatio / canvasHeight, 0)
        local position = UDim2.new(
            colRatio / rowRatio * (colIndex - 1) + 1 / v1 * colIndex,
            0,
            aspectRatio / canvasHeight * ((rowIndex - 1) * 1 / rowRatio + rowIndex * 1 / v1),
            0
        )
        local items = self.props.items and self.props.items[i] or {}
        local metadata = self.props.metadata and self.props.metadata[i] or {}
        local v2 = Dictionary.merge(items, metadata, itemDefaults)
        local id = v2.id or v2.name or #t1 + 1
        local element = createElement(
            self.props.component,
            Dictionary.merge({
                cornerPixel = 4,
                size = size,
                position = position,
                aspectRatio = colRatio,
                paddingRatio = rowRatio / v1,
                verticalPaddingRatio = v1 / rowRatio,
                parentAspectRatio = aspectRatio,
                parentVerticalPaddingRatio = v1 / aspectRatio,
                layoutOrder = 2 * colIndex,
                index = i,
                rowIndex = rowIndex,
                colIndex = colIndex
            }, v2)
        )

        if t1[id] then
            warn("An item already exists in grid by key: " .. id)
        end

        t1[id] = element
    end

    return Roact.createFragment(t1)
end

return Grid
