local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement

return function(props)
    local aspectRatio = props.aspectRatio
    local width = props.width
    local lineColor = props.lineColor
    local v1 = Roact.joinBindings({
        pos0 = props.pos0Binding,
        pos1 = props.pos1Binding
    })

    return createElement("Frame", {
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = lineColor or Color3.new(1, 1, 1),
        Size = v1:map(function(p1: table)
            local X = p1.pos0.X
            local Y = p1.pos0.Y
            local X2 = p1.pos1.X
            local Y2 = p1.pos1.Y
            local v2 = X2 - X
            local v3 = Y2 - Y
            local xScale = math.sqrt(v3 * v3 / aspectRatio / aspectRatio + v2 * v2)

            return UDim2.new(xScale, 0, 0, width)
        end),
        Rotation = v1:map(function(p2: table)
            local X = p2.pos0.X
            local Y = p2.pos0.Y
            local X2 = p2.pos1.X
            local Y2 = p2.pos1.Y
            local v4 = X2 - X

            return (math.deg(-math.atan2((Y2 - Y) / aspectRatio, v4)))
        end),
        Position = v1:map(function(p3: table)
            local X = p3.pos0.X
            local Y = p3.pos0.Y
            local X2 = p3.pos1.X
            local Y2 = p3.pos1.Y
            local xScale = (X + X2) * 0.5
            local v5: Vector2 = (Y + Y2) * 0.5

            return UDim2.fromScale(xScale, 1 - v5)
        end)
    })
end
