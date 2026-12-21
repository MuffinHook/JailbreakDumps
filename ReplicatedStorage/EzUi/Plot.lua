local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local Plot = Roact.Component:extend("Plot")

function Plot.init(self)
    self:setState({
        aspectRatio = 1
    })
end

function Plot.CalculateAspectRatio(self, gui)
    self:setState({
        aspectRatio = gui.AbsoluteSize.Y / gui.AbsoluteSize.X
    })
end

function Plot.render(self)
    local window = self.props.window
    local v1 = window[1]
    local v2 = window[2]
    local v3 = window[3] - v1
    local v4 = window[4] - v2
    local children = {}

    if self.props.lines then
        local lineWidth = self.props.lineWidth or 2

        for _, line in ipairs(self.props.lines) do
            local v5 = (line[1] - v1) / v3
            local v6 = (line[2] - v2) / v4
            local v7 = (line[3] - v1) / v3
            local v8 = (line[4] - v2) / v4
            local xScale = (v5 + v7) * 0.5
            local v9 = (v6 + v8) * 0.5
            local v10 = v7 - v5
            local v11 = v8 - v6
            local v12 = math.sqrt(v11 * v11 * self.state.aspectRatio * self.state.aspectRatio + v10 * v10)
            local angle = math.atan2(v11 * self.state.aspectRatio, v10)

            table.insert(
                children,
                createElement("Frame", {
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = self.props.lineColor or Color3.new(1, 1, 1),
                    Size = UDim2.new(v12, 0, 0, lineWidth),
                    Rotation = math.deg(-angle),
                    Position = UDim2.new(xScale, 0, 1 - v9, 0)
                })
            )
        end
    end

    if self.props.points then
        local pointRadius = self.props.pointRadius or 3

        for _, point in ipairs(self.props.points) do
            local xScale = (point[1] - v1) / v3
            local v13 = (point[2] - v2) / v4

            table.insert(
                children,
                createElement("Frame", {
                    BorderSizePixel = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = self.props.pointColor or Color3.new(1, 1, 1),
                    Size = UDim2.new(0, pointRadius * 2, 0, pointRadius * 2),
                    Position = UDim2.new(xScale, 0, 1 - v13, 0)
                })
            )
        end
    end

    if self.props.labels then
        for _, label in ipairs(self.props.labels) do
            local text = label[1]
            local xScale = (label[2] - v1) / v3
            local v14 = (label[3] - v2) / v4

            table.insert(
                children,
                createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = text,
                    TextColor3 = self.props.labelColor or Color3.new(1, 1, 1),
                    Position = UDim2.new(xScale, 0, 1 - v14, 0)
                })
            )
        end
    end

    return createElement("Frame", {
        BorderSizePixel = 1,
        BorderColor3 = Color3.new(1, 1, 1),
        BackgroundColor3 = Color3.fromRGB(20, 20, 20),
        BackgroundTransparency = self.props.backgroundTransparency,
        Size = self.props.size,
        Position = self.props.position,
        ZIndex = self.props.zIndex,
        [Roact.Change.AbsoluteSize] = function(gui)
            self:CalculateAspectRatio(gui)
        end
    }, children)
end

return Plot
