local EzUi = script:FindFirstAncestor("EzUi")
local Dictionary = require(EzUi.Dictionary)
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local PaddedContainer = Roact.PureComponent:extend("PaddedContainer")

PaddedContainer.defaultProps = {
    backgroundTransparency = 0,
    paddingLeft = 1,
    paddingRight = 1,
    paddingTop = 1,
    paddingBottom = 1,
    zIndex = nil,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0),
    anchorPoint = Vector2.new(0, 0)
}

local h = math.random()

function PaddedContainer.render(self)
    local backgroundColor = self.props.backgroundColor

    if not backgroundColor and self.props.backgroundTransparency < 1 then
        h += 0.07725424859373685
        h %= 1
        backgroundColor = Color3.fromHSV(h, 0.8, 0.8)
    end

    local verticalPaddingRatio = self.props.verticalPaddingRatio
    local v1 = verticalPaddingRatio * self.props.aspectRatio
    local paddingLeft = self.props.paddingLeft
    local paddingRight = self.props.paddingRight
    local paddingTop = self.props.paddingTop
    local paddingBottom = self.props.paddingBottom

    if self.props.paddingNone then
        paddingLeft = 0
        paddingRight = 0
        paddingTop = 0
        paddingBottom = 0
    end

    local xScale = self.props.size.X.Scale - paddingLeft / v1 - paddingRight / v1

    if xScale < 0 then
        warn("PaddedContainer: innerScaleX < 0: " .. tostring(xScale))
    end

    local yScale = self.props.size.Y.Scale - paddingTop / verticalPaddingRatio - paddingBottom / verticalPaddingRatio

    if yScale < 0 then
        warn("PaddedContainer: innerScaleY < 0: " .. tostring(yScale))
    end

    local aspectRatio = xScale / yScale

    local function propagate(self, p3: number, p4: number)
        local prop = self.props[Roact.Children]

        if not prop then
            return
        end

        if self.props.Size and typeof(self.props.Size) == "UDim2" then
            p3 *= self.props.Size.X.Scale / self.props.Size.Y.Scale
            p4 *= self.props.Size.Y.Scale
        end

        for _, value in prop do
            if typeof(value) == "table" and value.props then
                if value.component == PaddedContainer
                    or value.props.exposePaddedContainerProps
                    or value.props.injectPaddedContainerProps then
                    value.props.aspectRatio = p3 * aspectRatio
                    value.props.verticalPaddingRatio = p4 * yScale
                end

                if value.props[Roact.Children] then
                    propagate(value, p3, p4)
                end
            end
        end
    end

    propagate(self, self.props.aspectRatio, verticalPaddingRatio)

    local size = UDim2.new(xScale, 0, yScale, 0)
    local position = self.props.position + UDim2.new(paddingLeft / v1, 0, paddingTop / verticalPaddingRatio, 0)

    if self.props.component then
        return createElement(
            self.props.component,
            Dictionary.merge(self.props.props, {
                size = size,
                position = position,
                aspectRatio = aspectRatio,
                [Roact.Children] = self.props[Roact.Children],
                [Roact.Ref] = self.props[Roact.Ref]
            })
        )
    end

    return createElement("Frame", {
        BackgroundTransparency = self.props.backgroundTransparency,
        BackgroundColor3 = backgroundColor,
        BorderSizePixel = 0,
        ZIndex = self.props.zIndex,
        Size = size,
        Position = position,
        AnchorPoint = self.props.anchorPoint,
        Visible = self.props.visible,
        [Roact.Children] = self.props[Roact.Children],
        [Roact.Ref] = self.props[Roact.Ref]
    })
end

return PaddedContainer
