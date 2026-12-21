local EzUi = script:FindFirstAncestor("EzUi")
local Dictionary = require(EzUi.Dictionary)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement

local function horizontalSquareGrid(props)
    local t1 = {}
    local numItems = props.numItems or #props.items
    local aspectRatio = props.aspectRatio
    local v1 = 1 / props.verticalPaddingRatio / aspectRatio

    for i = 1, numItems do
        local v2 = i - 1 - numItems / 2
        local item = props.items[i] or {}

        t1[item.id or item.name or #t1 + 1] = createElement(
            props.component,
            Dictionary.merge(props.items[i], {
                size = UDim2.fromScale(1 / aspectRatio, 1),
                position = UDim2.fromScale(0.5 + v2 / aspectRatio + v2 * v1, 0)
            })
        )
    end

    return Roact.createFragment(t1)
end

return horizontalSquareGrid
