local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local Dictionary = require(EzUi.Dictionary)
local Grid = require(EzUi.Grid)
local createElement = Roact.createElement
local ScrollingGrid = Roact.PureComponent:extend("ScrollingGrid")

ScrollingGrid.defaultProps = {
    rowsPerPage = 3,
    colsPerRow = 9
}

function ScrollingGrid.init(_)
end

function ScrollingGrid.render(self)
    local aspectRatio = self.props.aspectRatio

    if self.props.paddingRatio then
        assert(aspectRatio, "aspectRatio is required when using paddingRatio.")
        assert(self.props.verticalPaddingRatio == nil, "cannot use paddingRatio & verticalPaddingRatio simultaneously.")
        self.props.verticalPaddingRatio = self.props.paddingRatio / aspectRatio
        self.props.paddingRatio = nil
    end

    local colsPerRow = self.props.colsPerRow

    if self.props.itemAspectRatio then
        self.props.rowsPerPage = colsPerRow / aspectRatio * self.props.itemAspectRatio
    end

    local v1 = self.props.verticalPaddingRatio * aspectRatio
    local v2 = (math.floor((#self.props.items - 1) / self.props.colsPerRow) + 1) / self.props.rowsPerPage
    local canvasHeight = math.max(1, v2 - aspectRatio / v1 * (v2 - 1))

    return createElement(
        "ScrollingFrame",
        {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 4,
            Selectable = false,
            BackgroundColor3 = Color3.new(1, 1, 1),
            ScrollBarImageColor3 = Color3.new(1, 1, 1),
            CanvasSize = UDim2.new(0, 0, canvasHeight - 0.0001, 0),
            Size = UDim2.new(1, 0, 1, 0),
            ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
            ScrollingDirection = Enum.ScrollingDirection.Y
        },
        createElement(
            Grid,
            Dictionary.merge({
                canvasHeight = canvasHeight
            }, self.props)
        )
    )
end

return ScrollingGrid
