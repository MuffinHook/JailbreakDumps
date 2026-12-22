local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Dictionary = require(ReplicatedStorage.Std.Dictionary)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)

local function horizontalSquareGridItem(props)
    local aspectRatio = 1 / (1 / props.aspectRatio + 1 / props.verticalPaddingRatio / props.aspectRatio)

    return createElement(PaddedContainer, {
        paddingTop = 0,
        paddingBottom = 0,
        paddingRight = 0.5,
        paddingLeft = 0.5,
        component = props.component,
        props = props.props,
        aspectRatio = aspectRatio,
        verticalPaddingRatio = props.verticalPaddingRatio,
        size = UDim2.fromScale(1 / aspectRatio, 1),
        position = UDim2.fromScale(0.5 + (props.index - 1 - props.numItems / 2) / aspectRatio, 0)
    })
end

local function horizontalSquareGrid(props)
    local children = {}
    local numItems = props.numItems or #props.items

    for i = 1, numItems do
        children[i] = createElement(horizontalSquareGridItem, {
            exposePaddedContainerProps = true,
            index = i,
            numItems = numItems,
            component = props.component,
            props = Dictionary.merge(props.items[i], props.itemMetadata)
        })
    end

    return createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.new(0, 0, 0),
        aspectRatio = props.aspectRatio,
        verticalPaddingRatio = props.verticalPaddingRatio,
        size = UDim2.fromScale(1, 1)
    }, children)
end

return horizontalSquareGrid
