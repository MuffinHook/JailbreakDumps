local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local makeButton = require(script.Parent.makeButton)
local Grid = Roact.PureComponent:extend("Grid")

Grid.defaultProps = {
    color = Color3.new(1, 0, 0)
}

function Grid._makeButton(self, p2, p3, layoutOrder)
    local udim2 = UDim2.new(0.9, 0, 0.9, 0)
    local v1 = UDim2.new(0.5, 0, 0.5, 0)

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 1, 1),
        LayoutOrder = layoutOrder
    }, {
        Button = makeButton(self.props, p2, p3, 1, udim2, v1)
    })
end

function Grid.render(self)
    local t1 = {}

    for i = 1, self.props.countInner do
        t1[("%s_%d"):format("inner", i)] = self:_makeButton("inner", i, i)
    end

    for i = 1, self.props.countOuter do
        local v2 = ("%s_%d"):format("outer", i)
        local layoutOrder = i + self.props.countInner

        t1[v2] = self:_makeButton("outer", i, layoutOrder)
    end

    return createElement(
        "Frame",
        {
            BackgroundTransparency = 1,
            Visible = self.props.enabled,
            Size = self.props.size,
            Position = self.props.position,
            AnchorPoint = self.props.anchorPoint
        },
        Dictionary.merge({
            GridLayout = createElement("UIGridLayout", {
                CellSize = UDim2.new(0.5, 0, 1, 0),
                CellPadding = UDim2.new(0, 0, 0, 0),
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                StartCorner = Enum.StartCorner.BottomRight,
                SortOrder = Enum.SortOrder.LayoutOrder
            }),
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 2
            })
        }, t1)
    )
end

return Grid
