local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local CategoryItem = require(script.Parent.CategoryItem)
local Categories = Roact.PureComponent:extend("Categories")

Categories.defaultProps = {
    categoriesPerPage = 10
}

function Categories.init(_)
end

function Categories.render(self)
    local mainRatio = self.props.mainRatio
    local paddingRatio = self.props.paddingRatio
    local cornerPixel = self.props.cornerPixel
    local numCategories = #self.props.categories
    local categoriesPerPage = self.props.categoriesPerPage
    local v1 = 1 / (1 / (mainRatio * categoriesPerPage) - 1 / paddingRatio + 1 / paddingRatio / categoriesPerPage)
    local t1 = {}

    for key, category in pairs(self.props.categories) do
        table.insert(
            t1,
            (createElement(CategoryItem, {
                layoutOrder = 2 * key,
                mainRatio = v1,
                paddingRatio = paddingRatio,
                cornerPixel = cornerPixel,
                title = category.title,
                selected = self.props.selectedCategory == category.name,
                onSelect = function()
                    self.props.setCategory(category.name, self.props.sortId)
                end
            }))
        )
        table.insert(
            t1,
            (createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 0.6,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                LayoutOrder = 2 * key + 1
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = paddingRatio
                })
            }))
        )
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = UDim2.new(1, 0, 1, 0),
        LayoutOrder = self.props.layoutOrder
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = mainRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        ScrollingFrame = createElement(
            "ScrollingFrame",
            {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 4,
                BackgroundColor3 = Color3.new(1, 1, 1),
                ScrollBarImageColor3 = Color3.new(1, 1, 1),
                CanvasSize = UDim2.new(
                    0,
                    0,
                    (1 + mainRatio / paddingRatio) * numCategories / categoriesPerPage - mainRatio / paddingRatio,
                    0
                ),
                Size = UDim2.new(1, 0, 1, 0),
                ElasticBehavior = Enum.ElasticBehavior.Always,
                VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Left,
                VerticalScrollBarInset = Enum.ScrollBarInset.None,
                ScrollingDirection = Enum.ScrollingDirection.Y
            },
            Dictionary.merge({
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Vertical
                })
            }, t1)
        )
    })
end

return RoactRodux.connect(function(state, _)
    return {
        categories = state.garageCategories,
        selectedCategory = state.garageCategory,
        sortId = state.garageSort
    }
end, function(dispatch)
    return {
        setCategory = function(categoryName, sortId)
            dispatch({
                type = "setCategory",
                categoryName = categoryName,
                sortId = sortId
            })
        end
    }
end)(Categories)
