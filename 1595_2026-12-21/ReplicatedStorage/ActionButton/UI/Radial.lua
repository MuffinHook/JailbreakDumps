local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local makeButton = require(script.Parent.makeButton)

local function calculateRadial(p1, p2)
    local count = p1.count
    local maxSweepAngle = p1.maxSweepAngle or 3.141592653589793
    local centerAngle = p1.centerAngle or -2.356194490192345
    local angleBetween = p1.angleBetween or 0.59839860068377
    local v1 = math.floor(maxSweepAngle / angleBetween)
    local v2 = math.ceil(p2 / v1)

    if v1 < count then
        count = math.min(v1, v1 - (v2 * v1 - count))
    end

    local v3 = (p2 - 1) % v1 + 1
    local heavy = p1.heavy
    local center = p1.center
    local v4 = count

    if v4 % 2 == 0 then
        v4 += 1
    end

    local v5 = count

    if v5 % 2 == 0 then
        v5 -= 1
    end

    local v6 = centerAngle - angleBetween * ((center and count or heavy and v4 or v5) - 1) * 0.5
    local v7 = (heavy and v4 - 1 or v5) - 2 * (v3 - 1)

    if v7 < 1 then
        v7 = -v7 + 1
    end

    local v8 = v7 + (v2 - 1) * v1

    return v6 + angleBetween * (v3 - 1), v8, v2, centerAngle
end

local Radial = Roact.PureComponent:extend("Radial")

Radial.defaultProps = {
    enabled = true,
    countOuter = 5,
    buttonRadiusOuter = 0.1,
    radiusOuter = 0.4,
    angleBetweenOuter = 0.59839860068377,
    maxSweepAngleOuter = 4.1887902047863905,
    countInner = 2,
    buttonRadiusInner = 0.12,
    radiusInner = 0.58,
    angleBetweenInner = 0.48,
    size = UDim2.new(1, 0, 1, 0)
}

function Radial._makeButton(self, p4, p5, p6, p7, p8, p9)
    local v9: string = ("%s_%d_hidden"):format(p4, p5)
    local v10 = ("%s_%d_%s"):format(p4, p5, "button")

    if self.props[v9] or not self.props[v10] then
        return nil
    end

    local v11 = 100 - p5 + 500 * p6
    local udim2 = UDim2.new(p9 * 2, 0, p9 * 2, 0)
    local v12 = UDim2.new(0.5 + p7, 0, 0.5 + p8, 0)

    return makeButton(self.props, p4, p5, v11, udim2, v12)
end

function Radial.render(self)
    local buttonRadiusOuter = self.props.buttonRadiusOuter
    local radiusOuter = self.props.radiusOuter
    local t1 = {
        heavy = true,
        center = false,
        count = self.props.countOuter,
        maxSweepAngle = self.props.maxSweepAngleOuter,
        angleBetween = self.props.angleBetweenOuter
    }
    local radiusInner = self.props.radiusInner
    local buttonRadiusInner = self.props.buttonRadiusInner
    local t2 = {
        heavy = true,
        center = true,
        count = self.props.countInner,
        angleBetween = self.props.angleBetweenInner
    }
    local t3 = {}

    for i = 1, t1.count do
        local v13 = buttonRadiusOuter
        local v14, v19, v20 = calculateRadial(t1, i)

        v14 += t1.angleBetween * ((v20 - 1) % 2) * 0.5

        local v15 = radiusOuter
        local v16 = 2 * v15 * math.sin(t1.angleBetween / 2) * 0.5 - v13

        for _ = 1, v20 - 1 do
            local v21 = 2 * v15 * math.sin(t1.angleBetween / 2)
            local v22 = v15 * (1 - math.cos(t1.angleBetween / 2))

            v15 += math.sqrt((2 * v13 + 2 * v16) ^ 2 - (v21 / 2) ^ 2) - v22
        end

        local v17 = v15 * math.cos(v14)
        local v18 = v15 * math.sin(v14)

        if v19 == 1 then
            v13 *= 1.2
        end

        local button = self:_makeButton("outer", v19, v20, v17, v18, v13)

        if button then
            t3[v19] = button
        end
    end

    local centerChildren = {}

    for i = 1, t2.count do
        local v23, v27, v28, v29 = calculateRadial(t2, i)
        local v24 = radiusInner * math.cos(v23) - radiusInner * math.cos(v29)
        local v25 = radiusInner * math.sin(v23) - radiusInner * math.sin(v29)
        local v26 = buttonRadiusInner

        if v27 == 1 then
            v26 *= 1.2
        end

        local button = self:_makeButton("inner", v27, v28, v24, v25, v26)

        if button then
            centerChildren[v27] = button
        end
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
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            }),
            Center = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0)
            }, centerChildren)
        }, t3)
    )
end

return Radial
