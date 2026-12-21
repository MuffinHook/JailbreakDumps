require(script.Parent.Parent.Types)

return function(Iris, widgets)
    Iris.WidgetConstructor("ProgressBar", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            Format = 2
        },
        Events = {
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end),
            changed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastChangedTick == Iris._cycleTick
                end
            }
        },
        Generate = function(_)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_ProgressBar"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Bar"
            Frame2.AutomaticSize = Enum.AutomaticSize.Y
            Frame2.Size = UDim2.new(Iris._config.ContentWidth, Iris._config.ContentHeight)
            Frame2.BackgroundColor3 = Iris._config.FrameBgColor
            Frame2.BackgroundTransparency = Iris._config.FrameBgTransparency
            Frame2.BorderSizePixel = 0
            Frame2.ClipsDescendants = true
            widgets.applyFrameStyle(Frame2, true)
            Frame2.Parent = Frame

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "Progress"
            TextLabel.AutomaticSize = Enum.AutomaticSize.Y
            TextLabel.Size = UDim2.new(UDim.new(0, 0), Iris._config.ContentHeight)
            TextLabel.BackgroundColor3 = Iris._config.PlotHistogramColor
            TextLabel.BackgroundTransparency = Iris._config.PlotHistogramTransparency
            TextLabel.BorderSizePixel = 0
            widgets.applyTextStyle(TextLabel)
            widgets.UIPadding(TextLabel, Iris._config.FramePadding)
            widgets.UICorner(TextLabel, Iris._config.FrameRounding)
            TextLabel.Text = ""
            TextLabel.Parent = Frame2

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "Value"
            TextLabel2.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel2.Size = UDim2.new(UDim.new(0, 0), Iris._config.ContentHeight)
            TextLabel2.BackgroundTransparency = 1
            TextLabel2.BorderSizePixel = 0
            TextLabel2.ZIndex = 1
            widgets.applyTextStyle(TextLabel2)
            widgets.UIPadding(TextLabel2, Iris._config.FramePadding)
            TextLabel2.Parent = Frame2

            local TextLabel3 = Instance.new("TextLabel")

            TextLabel3.Name = "TextLabel"
            TextLabel3.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel3.AnchorPoint = Vector2.new(0, 0.5)
            TextLabel3.BackgroundTransparency = 1
            TextLabel3.BorderSizePixel = 0
            TextLabel3.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel3)
            widgets.UIPadding(TextLabel2, Iris._config.FramePadding)
            TextLabel3.Parent = Frame

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.progress == nil then
                thisWidget.state.progress = Iris._widgetState(thisWidget, "Progress", 0)
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local Value = Instance.Bar.Value

            if thisWidget.arguments.Format ~= nil and typeof(thisWidget.arguments.Format) == "string" then
                Value.Text = thisWidget.arguments.Format
            end

            TextLabel.Text = thisWidget.arguments.Text or "Progress Bar"
        end,
        UpdateState = function(thisWidget)
            local Bar = thisWidget.Instance.Bar
            local Progress = Bar.Progress
            local Value = Bar.Value
            local xScale = math.clamp(thisWidget.state.progress.value, 0, 1)
            local X = Bar.AbsoluteSize.X

            if Value.AbsoluteSize.X > X * (1 - xScale) then
                Value.AnchorPoint = Vector2.xAxis
                Value.Position = UDim2.fromScale(1, 0)
            else
                Value.AnchorPoint = Vector2.zero
                Value.Position = UDim2.fromScale(xScale, 0)
            end

            Progress.Size = UDim2.new(UDim.new(xScale, 0), Progress.Size.Height)

            if thisWidget.arguments.Format ~= nil and typeof(thisWidget.arguments.Format) == "string" then
                Value.Text = thisWidget.arguments.Format
            else
                Value.Text = string.format("%d%%", xScale * 100)
            end

            thisWidget.lastChangedTick = Iris._cycleTick + 1
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end
    })

    local function createLine(parent, p4: number)
        local Frame = Instance.new("Frame")

        Frame.Name = tostring(p4)
        Frame.AnchorPoint = Vector2.new(0.5, 0.5)
        Frame.BackgroundColor3 = Iris._config.PlotLinesColor
        Frame.BackgroundTransparency = Iris._config.PlotLinesTransparency
        Frame.BorderSizePixel = 0
        Frame.Parent = parent

        return Frame
    end

    local function clearLine(thisWidget)
        if thisWidget.HoveredLine then
            thisWidget.HoveredLine.BackgroundColor3 = Iris._config.PlotLinesColor
            thisWidget.HoveredLine.BackgroundTransparency = Iris._config.PlotLinesTransparency
            thisWidget.HoveredLine = false
            thisWidget.state.hovered:set(nil)
        end
    end

    local function updateLine(thisWidget, p5: boolean?)
        local Plot = thisWidget.Instance.Background.Plot
        local mouseLocation = widgets.getMouseLocation()
        local v1 = Plot.AbsolutePosition - widgets.GuiOffset
        local v2 = math.ceil((mouseLocation.X - v1.X) / Plot.AbsoluteSize.X * #thisWidget.Lines)
        local line = thisWidget.Lines[v2]

        if line then
            if line ~= thisWidget.HoveredLine and not p5 and thisWidget.HoveredLine then
                thisWidget.HoveredLine.BackgroundColor3 = Iris._config.PlotLinesColor
                thisWidget.HoveredLine.BackgroundTransparency = Iris._config.PlotLinesTransparency
                thisWidget.HoveredLine = false
                thisWidget.state.hovered:set(nil)
            end

            local v3 = thisWidget.state.values.value[v2]
            local v4 = thisWidget.state.values.value[v2 + 1]

            if v3 and v4 then
                if math.floor(v3) == v3 and math.floor(v4) == v4 then
                    thisWidget.Tooltip.Text = ("%d: %d\n%d: %d"):format(v2, v3, v2 + 1, v4)
                else
                    thisWidget.Tooltip.Text = ("%d: %.3f\n%d: %.3f"):format(v2, v3, v2 + 1, v4)
                end
            end

            thisWidget.HoveredLine = line
            line.BackgroundColor3 = Iris._config.PlotLinesHoveredColor
            line.BackgroundTransparency = Iris._config.PlotLinesHoveredTransparency

            if p5 then
                thisWidget.state.hovered.value = { v3, v4 }
            else
                thisWidget.state.hovered:set({ v3, v4 })
            end
        end
    end

    Iris.WidgetConstructor("PlotLines", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            Height = 2,
            Min = 3,
            Max = 4,
            TextOverlay = 5
        },
        Events = {
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_PlotLines"
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Background"
            Frame2.Size = UDim2.new(Iris._config.ContentWidth, UDim.new(1, 0))
            Frame2.BackgroundColor3 = Iris._config.FrameBgColor
            Frame2.BackgroundTransparency = Iris._config.FrameBgTransparency
            widgets.applyFrameStyle(Frame2)
            Frame2.Parent = Frame

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "Plot"
            Frame3.Size = UDim2.fromScale(1, 1)
            Frame3.BackgroundTransparency = 1
            Frame3.BorderSizePixel = 0
            Frame3.ClipsDescendants = true
            Frame3:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                thisWidget.state.values.lastChangeTick = Iris._cycleTick
                Iris._widgets.PlotLines.UpdateState(thisWidget)
            end)

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "OverlayText"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.AnchorPoint = Vector2.new(0.5, 0)
            TextLabel.Size = UDim2.fromOffset(0, 0)
            TextLabel.Position = UDim2.fromScale(0.5, 0)
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            TextLabel.ZIndex = 2
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = Frame3

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "Iris_Tooltip"
            TextLabel2.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel2.Size = UDim2.fromOffset(0, 0)
            TextLabel2.BackgroundColor3 = Iris._config.PopupBgColor
            TextLabel2.BackgroundTransparency = Iris._config.PopupBgTransparency
            TextLabel2.BorderSizePixel = 0
            TextLabel2.Visible = false
            widgets.applyTextStyle(TextLabel2)
            widgets.UIStroke(
                TextLabel2,
                Iris._config.PopupBorderSize,
                Iris._config.BorderActiveColor,
                Iris._config.BorderActiveTransparency
            )
            widgets.UIPadding(TextLabel2, Iris._config.WindowPadding)

            if Iris._config.PopupRounding > 0 then
                widgets.UICorner(TextLabel2, Iris._config.PopupRounding)
            end

            local _rootInstance = Iris._rootInstance and Iris._rootInstance:FindFirstChild("PopupScreenGui")

            TextLabel2.Parent = _rootInstance and _rootInstance:FindFirstChild("TooltipContainer")
            thisWidget.Tooltip = TextLabel2
            widgets.applyMouseMoved(Frame3, function()
                updateLine(thisWidget)
            end)
            widgets.applyMouseLeave(Frame3, function()
                if thisWidget.HoveredLine then
                    thisWidget.HoveredLine.BackgroundColor3 = Iris._config.PlotLinesColor
                    thisWidget.HoveredLine.BackgroundTransparency = Iris._config.PlotLinesTransparency
                    thisWidget.HoveredLine = false
                    thisWidget.state.hovered:set(nil)
                end
            end)
            Frame3.Parent = Frame2
            thisWidget.Lines = {}
            thisWidget.HoveredLine = false

            local TextLabel3 = Instance.new("TextLabel")

            TextLabel3.Name = "TextLabel"
            TextLabel3.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel3.Size = UDim2.fromOffset(0, 0)
            TextLabel3.BackgroundTransparency = 1
            TextLabel3.BorderSizePixel = 0
            TextLabel3.ZIndex = 3
            TextLabel3.LayoutOrder = 3
            widgets.applyTextStyle(TextLabel3)
            TextLabel3.Parent = Frame

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.values == nil then
                thisWidget.state.values = Iris._widgetState(thisWidget, "values", { 0, 1 })
            end

            if thisWidget.state.hovered == nil then
                thisWidget.state.hovered = Iris._widgetState(thisWidget, "hovered", nil)
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local OverlayText = Instance.Background.Plot.OverlayText

            TextLabel.Text = thisWidget.arguments.Text or "Plot Lines"
            OverlayText.Text = thisWidget.arguments.TextOverlay or ""
            Instance.Size = UDim2.new(1, 0, 0, thisWidget.arguments.Height or 0)
        end,
        UpdateState = function(thisWidget)
            if thisWidget.state.hovered.lastChangeTick == Iris._cycleTick then
                if thisWidget.state.hovered.value then
                    thisWidget.Tooltip.Visible = true
                else
                    thisWidget.Tooltip.Visible = false
                end
            end

            if thisWidget.state.values.lastChangeTick == Iris._cycleTick then
                local Plot = thisWidget.Instance.Background.Plot
                local value = thisWidget.state.values.value
                local count = #value - 1
                local numLines = #thisWidget.Lines
                local Min = thisWidget.arguments.Min or (1/0)
                local Max = thisWidget.arguments.Max or (-1/0)

                if Min == nil or Max == nil then
                    for _, value in value do
                        Min = math.min(Min, value)
                        Max = math.max(Max, value)
                    end
                end

                if numLines < count then
                    for i = numLines + 1, count do
                        local Lines = thisWidget.Lines
                        local Frame = Instance.new("Frame")

                        Frame.Name = tostring(i)
                        Frame.AnchorPoint = Vector2.new(0.5, 0.5)
                        Frame.BackgroundColor3 = Iris._config.PlotLinesColor
                        Frame.BackgroundTransparency = Iris._config.PlotLinesTransparency
                        Frame.BorderSizePixel = 0
                        Frame.Parent = Plot
                        table.insert(Lines, Frame)
                    end
                elseif count < numLines then
                    for _ = count + 1, numLines do
                        local line = table.remove(thisWidget.Lines)

                        if line then
                            line:Destroy()
                        end
                    end
                end

                local v5 = Max - Min
                local AbsoluteSize = Plot.AbsoluteSize

                for i = 1, count do
                    local v6 = value[i]
                    local v7 = value[i + 1]
                    local v8 = AbsoluteSize * Vector2.new((i - 1) / count, (Max - v6) / v5)
                    local v9 = AbsoluteSize * Vector2.new(i / count, (Max - v7) / v5)
                    local v10 = (v8 + v9) / 2

                    thisWidget.Lines[i].Size = UDim2.fromOffset((v9 - v8).Magnitude + 1, 1)
                    thisWidget.Lines[i].Position = UDim2.fromOffset(v10.X, v10.Y)
                    thisWidget.Lines[i].Rotation = math.atan2(v9.Y - v8.Y, v9.X - v8.X) * 57.29577951308232
                end

                if thisWidget.HoveredLine then
                    updateLine(thisWidget, true)
                end
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            thisWidget.Tooltip:Destroy()
            widgets.discardState(thisWidget)
        end
    })

    local function createBlock(parent, p6: number)
        local Frame = Instance.new("Frame")

        Frame.Name = tostring(p6)
        Frame.BackgroundColor3 = Iris._config.PlotHistogramColor
        Frame.BackgroundTransparency = Iris._config.PlotHistogramTransparency
        Frame.BorderSizePixel = 0
        Frame.Parent = parent

        return Frame
    end

    local function clearBlock(thisWidget)
        if thisWidget.HoveredBlock then
            thisWidget.HoveredBlock.BackgroundColor3 = Iris._config.PlotHistogramColor
            thisWidget.HoveredBlock.BackgroundTransparency = Iris._config.PlotHistogramTransparency
            thisWidget.HoveredBlock = false
            thisWidget.state.hovered:set(nil)
        end
    end

    local function updateBlock(thisWidget, p7: boolean?)
        local Plot = thisWidget.Instance.Background.Plot
        local mouseLocation = widgets.getMouseLocation()
        local v11 = Plot.AbsolutePosition - widgets.GuiOffset
        local v12 = math.ceil((mouseLocation.X - v11.X) / Plot.AbsoluteSize.X * #thisWidget.Blocks)
        local block = thisWidget.Blocks[v12]

        if block then
            if block ~= thisWidget.HoveredBlock and not p7 and thisWidget.HoveredBlock then
                thisWidget.HoveredBlock.BackgroundColor3 = Iris._config.PlotHistogramColor
                thisWidget.HoveredBlock.BackgroundTransparency = Iris._config.PlotHistogramTransparency
                thisWidget.HoveredBlock = false
                thisWidget.state.hovered:set(nil)
            end

            local value = thisWidget.state.values.value[v12]

            if value then
                thisWidget.Tooltip.Text = if math.floor(value) == value then ("%d: %d"):format(v12, value) else ("%d: %.3f"):format(v12, value)
            end

            thisWidget.HoveredBlock = block
            block.BackgroundColor3 = Iris._config.PlotHistogramHoveredColor
            block.BackgroundTransparency = Iris._config.PlotHistogramHoveredTransparency

            if p7 then
                thisWidget.state.hovered.value = value
            else
                thisWidget.state.hovered:set(value)
            end
        end
    end

    Iris.WidgetConstructor("PlotHistogram", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            Height = 2,
            Min = 3,
            Max = 4,
            TextOverlay = 5,
            BaseLine = 6
        },
        Events = {
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_PlotHistogram"
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "Background"
            Frame2.Size = UDim2.new(Iris._config.ContentWidth, UDim.new(1, 0))
            Frame2.BackgroundColor3 = Iris._config.FrameBgColor
            Frame2.BackgroundTransparency = Iris._config.FrameBgTransparency
            widgets.applyFrameStyle(Frame2)
            Frame2.UIPadding.PaddingRight = UDim.new(0, Iris._config.FramePadding.X - 1)
            Frame2.Parent = Frame

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "Plot"
            Frame3.Size = UDim2.fromScale(1, 1)
            Frame3.BackgroundTransparency = 1
            Frame3.BorderSizePixel = 0
            Frame3.ClipsDescendants = true

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "OverlayText"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.AnchorPoint = Vector2.new(0.5, 0)
            TextLabel.Size = UDim2.fromOffset(0, 0)
            TextLabel.Position = UDim2.fromScale(0.5, 0)
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            TextLabel.ZIndex = 2
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = Frame3

            local TextLabel2 = Instance.new("TextLabel")

            TextLabel2.Name = "Iris_Tooltip"
            TextLabel2.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel2.Size = UDim2.fromOffset(0, 0)
            TextLabel2.BackgroundColor3 = Iris._config.PopupBgColor
            TextLabel2.BackgroundTransparency = Iris._config.PopupBgTransparency
            TextLabel2.BorderSizePixel = 0
            TextLabel2.Visible = false
            widgets.applyTextStyle(TextLabel2)
            widgets.UIStroke(
                TextLabel2,
                Iris._config.PopupBorderSize,
                Iris._config.BorderActiveColor,
                Iris._config.BorderActiveTransparency
            )
            widgets.UIPadding(TextLabel2, Iris._config.WindowPadding)

            if Iris._config.PopupRounding > 0 then
                widgets.UICorner(TextLabel2, Iris._config.PopupRounding)
            end

            local _rootInstance = Iris._rootInstance and Iris._rootInstance:FindFirstChild("PopupScreenGui")

            TextLabel2.Parent = _rootInstance and _rootInstance:FindFirstChild("TooltipContainer")
            thisWidget.Tooltip = TextLabel2
            widgets.applyMouseMoved(Frame3, function()
                updateBlock(thisWidget)
            end)
            widgets.applyMouseLeave(Frame3, function()
                if thisWidget.HoveredBlock then
                    thisWidget.HoveredBlock.BackgroundColor3 = Iris._config.PlotHistogramColor
                    thisWidget.HoveredBlock.BackgroundTransparency = Iris._config.PlotHistogramTransparency
                    thisWidget.HoveredBlock = false
                    thisWidget.state.hovered:set(nil)
                end
            end)
            Frame3.Parent = Frame2
            thisWidget.Blocks = {}
            thisWidget.HoveredBlock = false

            local TextLabel3 = Instance.new("TextLabel")

            TextLabel3.Name = "TextLabel"
            TextLabel3.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel3.Size = UDim2.fromOffset(0, 0)
            TextLabel3.BackgroundTransparency = 1
            TextLabel3.BorderSizePixel = 0
            TextLabel3.ZIndex = 3
            TextLabel3.LayoutOrder = 3
            widgets.applyTextStyle(TextLabel3)
            TextLabel3.Parent = Frame

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.values == nil then
                thisWidget.state.values = Iris._widgetState(thisWidget, "values", { 1 })
            end

            if thisWidget.state.hovered == nil then
                thisWidget.state.hovered = Iris._widgetState(thisWidget, "hovered", nil)
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local OverlayText = Instance.Background.Plot.OverlayText

            TextLabel.Text = thisWidget.arguments.Text or "Plot Histogram"
            OverlayText.Text = thisWidget.arguments.TextOverlay or ""
            Instance.Size = UDim2.new(1, 0, 0, thisWidget.arguments.Height or 0)
        end,
        UpdateState = function(thisWidget)
            if thisWidget.state.hovered.lastChangeTick == Iris._cycleTick then
                if thisWidget.state.hovered.value then
                    thisWidget.Tooltip.Visible = true
                else
                    thisWidget.Tooltip.Visible = false
                end
            end

            if thisWidget.state.values.lastChangeTick == Iris._cycleTick then
                local Plot = thisWidget.Instance.Background.Plot
                local value = thisWidget.state.values.value
                local count = #value
                local numBlocks = #thisWidget.Blocks
                local Min = thisWidget.arguments.Min or (1/0)
                local Max = thisWidget.arguments.Max or (-1/0)
                local BaseLine = thisWidget.arguments.BaseLine or 0

                if Min == nil or Max == nil then
                    for _, value in value do
                        Min = math.min(Min or value, value)
                        Max = math.max(Max or value, value)
                    end
                end

                if numBlocks < count then
                    for i = numBlocks + 1, count do
                        local Blocks = thisWidget.Blocks
                        local Frame = Instance.new("Frame")

                        Frame.Name = tostring(i)
                        Frame.BackgroundColor3 = Iris._config.PlotHistogramColor
                        Frame.BackgroundTransparency = Iris._config.PlotHistogramTransparency
                        Frame.BorderSizePixel = 0
                        Frame.Parent = Plot
                        table.insert(Blocks, Frame)
                    end
                elseif count < numBlocks then
                    for _ = count + 1, numBlocks do
                        local block = table.remove(thisWidget.Blocks)

                        if block then
                            block:Destroy()
                        end
                    end
                end

                local v13 = Max - Min
                local udim = UDim.new(1 / count, -1)

                for i = 1, count do
                    local v14 = value[i]

                    if v14 >= 0 then
                        thisWidget.Blocks[i].Size = UDim2.new(udim, UDim.new((v14 - BaseLine) / v13))
                        thisWidget.Blocks[i].Position = UDim2.fromScale((i - 1) / count, (Max - v14) / v13)
                    else
                        thisWidget.Blocks[i].Size = UDim2.new(udim, UDim.new((BaseLine - v14) / v13))
                        thisWidget.Blocks[i].Position = UDim2.fromScale((i - 1) / count, (Max - BaseLine) / v13)
                    end
                end

                if thisWidget.HoveredBlock then
                    updateBlock(thisWidget, true)
                end
            end
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            thisWidget.Tooltip:Destroy()
            widgets.discardState(thisWidget)
        end
    })
end
