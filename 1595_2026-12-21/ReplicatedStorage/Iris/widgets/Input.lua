require(script.Parent.Parent.Types)

return function(Iris, widgets)
    local t1 = {}

    function t1.Init(_)
    end

    function t1.Get(thisWidget)
        return thisWidget.lastNumberChangedTick == Iris._cycleTick
    end

    local function getValueByIndex(p2, p3: number, arguments)
        if typeof(p2) == "number" then
            return p2
        end

        if typeof(p2) == "Vector2" then
            if p3 == 1 then
                return p2.X
            end

            if p3 == 2 then
                return p2.Y
            end
        elseif typeof(p2) == "Vector3" then
            if p3 == 1 then
                return p2.X
            end

            if p3 == 2 then
                return p2.Y
            end

            if p3 == 3 then
                return p2.Z
            end
        elseif typeof(p2) == "UDim" then
            if p3 == 1 then
                return p2.Scale
            end

            if p3 == 2 then
                return p2.Offset
            end
        elseif typeof(p2) == "UDim2" then
            if p3 == 1 then
                return p2.X.Scale
            end

            if p3 == 2 then
                return p2.X.Offset
            end

            if p3 == 3 then
                return p2.Y.Scale
            end

            if p3 == 4 then
                return p2.Y.Offset
            end
        elseif typeof(p2) == "Color3" then
            local v5 = if arguments.UseHSV then { p2:ToHSV() } else { p2.R, p2.G, p2.B }

            if p3 == 1 then
                return v5[1]
            end

            if p3 == 2 then
                return v5[2]
            end

            if p3 == 3 then
                return v5[3]
            end
        elseif typeof(p2) == "Rect" then
            if p3 == 1 then
                return p2.Min.X
            end

            if p3 == 2 then
                return p2.Min.Y
            end

            if p3 == 3 then
                return p2.Max.X
            end

            if p3 == 4 then
                return p2.Max.Y
            end
        elseif typeof(p2) == "table" then
            return p2[p3]
        end

        error(`Incorrect datatype or value: {p2} {typeof(p2)} {p3}.`)
    end

    local function updateValueByIndex(value, p4: number, p5: number, arguments)
        if typeof(value) == "number" then
            return p5
        end

        if typeof(value) == "Vector2" then
            if p4 == 1 then
                return (Vector2.new(p5, value.Y))
            end

            if p4 == 2 then
                return (Vector2.new(value.X, p5))
            end
        elseif typeof(value) == "Vector3" then
            if p4 == 1 then
                return (Vector3.new(p5, value.Y, value.Z))
            end

            if p4 == 2 then
                return (Vector3.new(value.X, p5, value.Z))
            end

            if p4 == 3 then
                return (Vector3.new(value.X, value.Y, p5))
            end
        elseif typeof(value) == "UDim" then
            if p4 == 1 then
                return (UDim.new(p5, value.Offset))
            end

            if p4 == 2 then
                return (UDim.new(value.Scale, p5))
            end
        elseif typeof(value) == "UDim2" then
            if p4 == 1 then
                return (UDim2.new(UDim.new(p5, value.X.Offset), value.Y))
            end

            if p4 == 2 then
                return (UDim2.new(UDim.new(value.X.Scale, p5), value.Y))
            end

            if p4 == 3 then
                return (UDim2.new(value.X, UDim.new(p5, value.Y.Offset)))
            end

            if p4 == 4 then
                return (UDim2.new(value.X, UDim.new(value.Y.Scale, p5)))
            end
        elseif typeof(value) == "Rect" then
            if p4 == 1 then
                return (Rect.new(Vector2.new(p5, value.Min.Y), value.Max))
            end

            if p4 == 2 then
                return (Rect.new(Vector2.new(value.Min.X, p5), value.Max))
            end

            if p4 == 3 then
                return (Rect.new(value.Min, Vector2.new(p5, value.Max.Y)))
            end

            if p4 == 4 then
                return (Rect.new(value.Min, Vector2.new(value.Max.X, p5)))
            end
        elseif typeof(value) == "Color3" then
            if arguments.UseHSV then
                local h, s, v = value:ToHSV()

                if p4 == 1 then
                    return (Color3.fromHSV(p5, s, v))
                end

                if p4 == 2 then
                    return (Color3.fromHSV(h, p5, v))
                end

                if p4 == 3 then
                    return (Color3.fromHSV(h, s, p5))
                end
            end

            if p4 == 1 then
                return (Color3.new(p5, value.G, value.B))
            end

            if p4 == 2 then
                return (Color3.new(value.R, p5, value.B))
            end

            if p4 == 3 then
                return (Color3.new(value.R, value.G, p5))
            end
        end

        error(`Incorrect datatype or value {value} {typeof(value)} {p4}.`)
    end

    local t2 = {
        Num = { 1 },
        Vector2 = { 1, 1 },
        Vector3 = { 1, 1, 1 },
        UDim = { 0.01, 1 },
        UDim2 = { 0.01, 1, 0.01, 1 },
        Color3 = { 1, 1, 1 },
        Color4 = { 1, 1, 1, 1 },
        Rect = { 1, 1, 1, 1 }
    }
    local t3 = {
        Num = { 0 },
        Vector2 = { 0, 0 },
        Vector3 = { 0, 0, 0 },
        UDim = { 0, 0 },
        UDim2 = { 0, 0, 0, 0 },
        Rect = { 0, 0, 0, 0 }
    }
    local t4 = {
        Num = { 100 },
        Vector2 = { 100, 100 },
        Vector3 = { 100, 100, 100 },
        UDim = { 1, 960 },
        UDim2 = { 1, 960, 1, 960 },
        Rect = { 960, 960, 960, 960 }
    }
    local t5 = {
        Num = { "" },
        Vector2 = { "X: ", "Y: " },
        Vector3 = { "X: ", "Y: ", "Z: " },
        UDim = { "", "" },
        UDim2 = { "", "", "", "" },
        Color3_RGB = { "R: ", "G: ", "B: " },
        Color3_HSV = { "H: ", "S: ", "V: " },
        Color4_RGB = { "R: ", "G: ", "B: ", "T: " },
        Color4_HSV = { "H: ", "S: ", "V: ", "T: " },
        Rect = { "X: ", "Y: ", "X: ", "Y: " }
    }
    local t6 = {
        Num = { 0 },
        Vector2 = { 0, 0 },
        Vector3 = { 0, 0, 0 },
        UDim = { 3, 0 },
        UDim2 = { 3, 0, 3, 0 },
        Color3 = { 0, 0, 0 },
        Color4 = { 0, 0, 0, 0 },
        Rect = { 0, 0, 0, 0 }
    }

    local function generateAbstract(p6: string, p7: string, count: number, initialValue)
        return {
            hasState = true,
            hasChildren = false,
            Args = {
                Text = 1,
                Increment = 2,
                Min = 3,
                Max = 4,
                Format = 5
            },
            Events = {
                numberChanged = t1,
                hovered = widgets.EVENTS.hover(function(thisWidget)
                    return thisWidget.Instance
                end)
            },
            GenerateState = function(thisWidget)
                if thisWidget.state.number == nil then
                    thisWidget.state.number = Iris._widgetState(thisWidget, "number", initialValue)
                end

                if thisWidget.state.editingText == nil then
                    thisWidget.state.editingText = Iris._widgetState(thisWidget, "editingText", 0)
                end
            end,
            Update = function(thisWidget)
                local Instance = thisWidget.Instance

                Instance.TextLabel.Text = thisWidget.arguments.Text or `Input {p7}`

                if thisWidget.arguments.Format and typeof(thisWidget.arguments.Format) ~= "table" then
                    thisWidget.arguments.Format = { thisWidget.arguments.Format }
                elseif not thisWidget.arguments.Format then
                    local format = {}

                    for i = 1, count do
                        local v6 = t6[p7][i]

                        if thisWidget.arguments.Increment then
                            local value = getValueByIndex(thisWidget.arguments.Increment, i, thisWidget.arguments)

                            v6 = math.max(v6, math.ceil(-math.log10(if value == 0 then 1 else value)), v6)
                        end

                        if thisWidget.arguments.Max then
                            local value = getValueByIndex(thisWidget.arguments.Max, i, thisWidget.arguments)

                            v6 = math.max(v6, math.ceil(-math.log10(if value == 0 then 1 else value)), v6)
                        end

                        if thisWidget.arguments.Min then
                            local value = getValueByIndex(thisWidget.arguments.Min, i, thisWidget.arguments)

                            v6 = math.max(v6, math.ceil(-math.log10(if value == 0 then 1 else value)), v6)
                        end

                        if v6 > 0 then
                            format[i] = `%.{v6}f`
                        else
                            format[i] = "%d"
                        end
                    end

                    thisWidget.arguments.Format = format
                    thisWidget.arguments.Prefix = t5[p7]
                end

                if p6 == "Input" and p7 == "Num" then
                    Instance.SubButton.Visible = not thisWidget.arguments.NoButtons
                    Instance.AddButton.Visible = not thisWidget.arguments.NoButtons

                    local InputField1 = Instance.InputField1
                    local v7 = if thisWidget.arguments.NoButtons then 0 else 2 * Iris._config.ItemInnerSpacing.X + 2 * (Iris._config.TextSize + 2 * Iris._config.FramePadding.Y)

                    InputField1.Size = UDim2.new(
                        UDim.new(Iris._config.ContentWidth.Scale, Iris._config.ContentWidth.Offset - v7),
                        Iris._config.ContentHeight
                    )
                end

                if p6 == "Slider" then
                    for i = 1, count do
                        local GrabBar = Instance:FindFirstChild("SliderField" .. tostring(i)).GrabBar
                        local Increment = thisWidget.arguments.Increment
                            and getValueByIndex(thisWidget.arguments.Increment, i, thisWidget.arguments)
                            or t2[p7][i]
                        local Min = thisWidget.arguments.Min
                            and getValueByIndex(thisWidget.arguments.Min, i, thisWidget.arguments)
                            or t3[p7][i]
                        local xScale = 1 / math.floor((1 + (thisWidget.arguments.Max
                            and getValueByIndex(thisWidget.arguments.Max, i, thisWidget.arguments) or t4[p7][i]) - Min) / Increment)

                        GrabBar.Size = UDim2.fromScale(xScale, 1)
                    end

                    local v8 = #Iris._postCycleCallbacks + 1
                    local v9 = Iris._cycleTick + 1

                    Iris._postCycleCallbacks[v8] = function()
                        if v9 <= Iris._cycleTick then
                            if thisWidget.lastCycleTick ~= -1 then
                                thisWidget.state.number.lastChangeTick = Iris._cycleTick
                                Iris._widgets[`Slider{p7}`].UpdateState(thisWidget)
                            end

                            Iris._postCycleCallbacks[v8] = nil
                        end
                    end
                end
            end,
            Discard = function(thisWidget)
                thisWidget.Instance:Destroy()
                widgets.discardState(thisWidget)
            end
        }
    end

    local function focusLost(thisWidget, textBox, layoutOrder: number, p8: string)
        local num = tonumber(textBox.Text:match("-?%d*%.?%d*"))
        local number = thisWidget.state.number

        if p8 == "Color4" and layoutOrder == 4 then
            number = thisWidget.state.transparency
        elseif p8 == "Color3" or p8 == "Color4" then
            number = thisWidget.state.color
        end

        if num ~= nil then
            if p8 == "Color3" or p8 == "Color4" and not thisWidget.arguments.UseFloats then
                num /= 255
            end

            if thisWidget.arguments.Min ~= nil then
                num = math.max(num, getValueByIndex(thisWidget.arguments.Min, layoutOrder, thisWidget.arguments))
            end

            if thisWidget.arguments.Max ~= nil then
                num = math.min(num, getValueByIndex(thisWidget.arguments.Max, layoutOrder, thisWidget.arguments))
            end

            if thisWidget.arguments.Increment then
                num = math.round(num / getValueByIndex(
                    thisWidget.arguments.Increment,
                    layoutOrder,
                    thisWidget.arguments
                )) * getValueByIndex(thisWidget.arguments.Increment, layoutOrder, thisWidget.arguments)
            end

            number:set(updateValueByIndex(number.value, layoutOrder, num, thisWidget.arguments))
            thisWidget.lastNumberChangedTick = Iris._cycleTick + 1
        end

        local value = getValueByIndex(number.value, layoutOrder, thisWidget.arguments)

        if p8 == "Color3" or p8 == "Color4" and not thisWidget.arguments.UseFloats then
            value = math.round(value * 255)
        end

        local Format = thisWidget.arguments.Format[layoutOrder] or thisWidget.arguments.Format[1]

        if thisWidget.arguments.Prefix then
            Format = thisWidget.arguments.Prefix[layoutOrder] .. Format
        end

        textBox.Text = string.format(Format, value)
        thisWidget.state.editingText:set(0)
        textBox:ReleaseFocus(true)
    end

    local function generateButtons(thisWidget, parent, p9: number)
        local subButton = widgets.abstractButton.Generate(thisWidget)

        subButton.Name = "SubButton"
        subButton.Size = UDim2.fromOffset(
            Iris._config.TextSize + 2 * Iris._config.FramePadding.Y,
            Iris._config.TextSize
        )
        subButton.Text = "-"
        subButton.TextXAlignment = Enum.TextXAlignment.Center
        subButton.ZIndex = 5
        subButton.LayoutOrder = 5
        subButton.Parent = parent
        widgets.applyButtonClick(subButton, function()
            local controlDown = widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
            local v10 = (thisWidget.arguments.Increment
                and getValueByIndex(thisWidget.arguments.Increment, 1, thisWidget.arguments) or 1) * (if controlDown then 100 else 1)
            local v11 = thisWidget.state.number.value - v10

            if thisWidget.arguments.Min ~= nil then
                v11 = math.max(v11, getValueByIndex(thisWidget.arguments.Min, 1, thisWidget.arguments))
            end

            if thisWidget.arguments.Max ~= nil then
                v11 = math.min(v11, getValueByIndex(thisWidget.arguments.Max, 1, thisWidget.arguments))
            end

            thisWidget.state.number:set(v11)
            thisWidget.lastNumberChangedTick = Iris._cycleTick + 1
        end)

        local addButton = widgets.abstractButton.Generate(thisWidget)

        addButton.Name = "AddButton"
        addButton.Size = UDim2.fromOffset(
            Iris._config.TextSize + 2 * Iris._config.FramePadding.Y,
            Iris._config.TextSize
        )
        addButton.Text = "+"
        addButton.TextXAlignment = Enum.TextXAlignment.Center
        addButton.ZIndex = 6
        addButton.LayoutOrder = 6
        addButton.Parent = parent
        widgets.applyButtonClick(addButton, function()
            local controlDown = widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
            local v12 = (thisWidget.arguments.Increment
                and getValueByIndex(thisWidget.arguments.Increment, 1, thisWidget.arguments) or 1) * (if controlDown then 100 else 1)
            local v13 = thisWidget.state.number.value + v12

            if thisWidget.arguments.Min ~= nil then
                v13 = math.max(v13, getValueByIndex(thisWidget.arguments.Min, 1, thisWidget.arguments))
            end

            if thisWidget.arguments.Max ~= nil then
                v13 = math.min(v13, getValueByIndex(thisWidget.arguments.Max, 1, thisWidget.arguments))
            end

            thisWidget.state.number:set(v13)
            thisWidget.lastNumberChangedTick = Iris._cycleTick + 1
        end)

        return 2 * Iris._config.ItemInnerSpacing.X + p9 * 2
    end

    local function generateField(thisWidget, i: number, p10: UDim, p11: string)
        local TextBox = Instance.new("TextBox")

        TextBox.Name = "InputField" .. tostring(i)
        TextBox.AutomaticSize = Enum.AutomaticSize.Y
        TextBox.Size = UDim2.new(p10, Iris._config.ContentHeight)
        TextBox.BackgroundColor3 = Iris._config.FrameBgColor
        TextBox.BackgroundTransparency = Iris._config.FrameBgTransparency
        TextBox.TextTruncate = Enum.TextTruncate.AtEnd
        TextBox.ClearTextOnFocus = false
        TextBox.ZIndex = i
        TextBox.LayoutOrder = i
        TextBox.ClipsDescendants = true
        widgets.applyFrameStyle(TextBox)
        widgets.applyTextStyle(TextBox)
        widgets.UISizeConstraint(TextBox, Vector2.xAxis)
        TextBox.FocusLost:Connect(function()
            focusLost(thisWidget, TextBox, i, p11)
        end)
        TextBox.Focused:Connect(function()
            TextBox.CursorPosition = #TextBox.Text + 1
            TextBox.SelectionStart = 1
            thisWidget.state.editingText:set(i)
        end)

        return TextBox
    end

    local function generateInputScalar(p12: string, count: number, initialValue)
        local abstract = generateAbstract("Input", p12, count, initialValue)

        return widgets.extend(abstract, {
            Generate = function(thisWidget)
                local Frame = Instance.new("Frame")

                Frame.Name = "Iris_Input" .. p12
                Frame.AutomaticSize = Enum.AutomaticSize.Y
                Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
                Frame.BackgroundTransparency = 1
                Frame.BorderSizePixel = 0
                widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

                local v14 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
                local v15 = if count == 1 then generateButtons(thisWidget, Frame, v14) else 0
                local udim = UDim.new(
                    Iris._config.ContentWidth.Scale / count,
                    (Iris._config.ContentWidth.Offset - Iris._config.ItemInnerSpacing.X * (count - 1) - v15) / count
                )
                local v16 = UDim.new(
                    udim.Scale * (count - 1),
                    udim.Offset * (count - 1) + Iris._config.ItemInnerSpacing.X * (count - 1) + v15
                )
                local v17 = Iris._config.ContentWidth - v16

                for i = 1, count do
                    generateField(thisWidget, i, if i == count then v17 else udim, p12).Parent = Frame
                end

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                TextLabel.LayoutOrder = 7
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = Frame

                return Frame
            end,
            UpdateState = function(thisWidget)
                local Instance = thisWidget.Instance

                for i = 1, count do
                    local InputField = Instance:FindFirstChild("InputField" .. tostring(i))
                    local Format = thisWidget.arguments.Format[i] or thisWidget.arguments.Format[1]

                    if thisWidget.arguments.Prefix then
                        Format = thisWidget.arguments.Prefix[i] .. Format
                    end

                    InputField.Text = string.format(
                        Format,
                        getValueByIndex(thisWidget.state.number.value, i, thisWidget.arguments)
                    )
                end
            end
        })
    end

    local n1 = 0
    local v1 = false
    local thisWidget
    local n2 = 0
    local v2 = ""

    local function updateActiveDrag()
        local X = widgets.getMouseLocation().X
        local v18 = X - n1

        n1 = X

        if v1 == false or thisWidget == nil then
            return
        end

        local number = thisWidget.state.number

        if v2 == "Color3" or v2 == "Color4" then
            local v21 = thisWidget

            number = v21.state.color

            if n2 == 4 then
                number = v21.state.transparency
            end
        end

        local v19 = (thisWidget.arguments.Increment
            and getValueByIndex(thisWidget.arguments.Increment, n2, thisWidget.arguments) or t2[v2][n2]) * (if widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)
            or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightShift) then 10 else 1) * (if widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftAlt) or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightAlt) then 0.1 else 1) * (if v2 == "Color3" or v2 == "Color4" then 5 else 1)
        local v20 = getValueByIndex(number.value, n2, thisWidget.arguments) + v18 * v19

        if thisWidget.arguments.Min ~= nil then
            v20 = math.max(v20, getValueByIndex(thisWidget.arguments.Min, n2, thisWidget.arguments))
        end

        if thisWidget.arguments.Max ~= nil then
            v20 = math.min(v20, getValueByIndex(thisWidget.arguments.Max, n2, thisWidget.arguments))
        end

        number:set(updateValueByIndex(number.value, n2, v20, thisWidget.arguments))
        thisWidget.lastNumberChangedTick = Iris._cycleTick + 1
    end

    local function DragMouseDown(thisWidget2, p13: string, layoutOrder: number, x: number, y: number)
        local time = widgets.getTime()
        local v22 = time - thisWidget2.lastClickedTime < Iris._config.MouseDoubleClickTime
        local controlDown = widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)

        if v22
            and (Vector2.new(x, y) - thisWidget2.lastClickedPosition).Magnitude < Iris._config.MouseDoubleClickMaxDist
            or controlDown then
            thisWidget2.state.editingText:set(layoutOrder)
        else
            thisWidget2.lastClickedTime = time
            thisWidget2.lastClickedPosition = Vector2.new(x, y)
            v1 = true
            thisWidget = thisWidget2
            n2 = layoutOrder
            v2 = p13
            updateActiveDrag()
        end
    end

    widgets.registerEvent("InputChanged", function()
        if Iris._started then
            updateActiveDrag()
        end
    end)
    widgets.registerEvent("InputEnded", function(input)
        if Iris._started and input.UserInputType == Enum.UserInputType.MouseButton1 and v1 then
            v1 = false
            thisWidget = nil
            n2 = 0
        end
    end)

    local function generateField2(thisWidget, layoutOrder: number, size: UDim2, p14: string)
        local TextButton = Instance.new("TextButton")

        TextButton.Name = "DragField" .. tostring(layoutOrder)
        TextButton.AutomaticSize = Enum.AutomaticSize.Y
        TextButton.Size = size
        TextButton.BackgroundColor3 = Iris._config.FrameBgColor
        TextButton.BackgroundTransparency = Iris._config.FrameBgTransparency
        TextButton.Text = ""
        TextButton.AutoButtonColor = false
        TextButton.LayoutOrder = layoutOrder
        TextButton.ClipsDescendants = true
        widgets.applyFrameStyle(TextButton)
        widgets.applyTextStyle(TextButton)
        widgets.UISizeConstraint(TextButton, Vector2.xAxis)
        TextButton.TextXAlignment = Enum.TextXAlignment.Center
        widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
            Color = Iris._config.FrameBgColor,
            Transparency = Iris._config.FrameBgTransparency,
            HoveredColor = Iris._config.FrameBgHoveredColor,
            HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
            ActiveColor = Iris._config.FrameBgActiveColor,
            ActiveTransparency = Iris._config.FrameBgActiveTransparency
        })

        local TextBox = Instance.new("TextBox")

        TextBox.Name = "InputField"
        TextBox.Size = UDim2.fromScale(1, 1)
        TextBox.BackgroundTransparency = 1
        TextBox.ClearTextOnFocus = false
        TextBox.TextTruncate = Enum.TextTruncate.AtEnd
        TextBox.ClipsDescendants = true
        TextBox.Visible = false
        widgets.applyFrameStyle(TextBox, true)
        widgets.applyTextStyle(TextBox)
        TextBox.Parent = TextButton
        TextBox.FocusLost:Connect(function()
            focusLost(thisWidget, TextBox, layoutOrder, p14)
        end)
        TextBox.Focused:Connect(function()
            TextBox.CursorPosition = #TextBox.Text + 1
            TextBox.SelectionStart = 1
            thisWidget.state.editingText:set(layoutOrder)
        end)
        widgets.applyButtonDown(TextButton, function(x: number, y: number)
            DragMouseDown(thisWidget, p14, layoutOrder, x, y)
        end)

        return TextButton
    end

    local function generateDragScalar(p15: string, count: number, initialValue)
        local abstract = generateAbstract("Drag", p15, count, initialValue)

        return widgets.extend(abstract, {
            Generate = function(thisWidget)
                thisWidget.lastClickedTime = -1
                thisWidget.lastClickedPosition = Vector2.zero

                local Frame = Instance.new("Frame")

                Frame.Name = "Iris_Drag" .. p15
                Frame.AutomaticSize = Enum.AutomaticSize.Y
                Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
                Frame.BackgroundTransparency = 1
                Frame.BorderSizePixel = 0
                widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

                local n4 = 0
                local v23 = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y

                if p15 == "Color3" or p15 == "Color4" then
                    n4 += Iris._config.ItemInnerSpacing.X + v23

                    local ImageLabel = Instance.new("ImageLabel")

                    ImageLabel.Name = "ColorBox"
                    ImageLabel.Size = UDim2.fromOffset(v23, v23)
                    ImageLabel.BorderSizePixel = 0
                    ImageLabel.Image = widgets.ICONS.ALPHA_BACKGROUND_TEXTURE
                    ImageLabel.ImageTransparency = 1
                    ImageLabel.LayoutOrder = 5
                    widgets.applyFrameStyle(ImageLabel, true)
                    ImageLabel.Parent = Frame
                end

                local udim = UDim.new(
                    Iris._config.ContentWidth.Scale / count,
                    (Iris._config.ContentWidth.Offset - Iris._config.ItemInnerSpacing.X * (count - 1) - n4) / count
                )
                local v24 = UDim.new(
                    udim.Scale * (count - 1),
                    udim.Offset * (count - 1) + Iris._config.ItemInnerSpacing.X * (count - 1) + n4
                )
                local v25 = Iris._config.ContentWidth - v24

                for i = 1, count do
                    generateField2(
                        thisWidget,
                        i,
                        if i == count then UDim2.new(v25, Iris._config.ContentHeight) else UDim2.new(udim, Iris._config.ContentHeight),
                        p15
                    ).Parent = Frame
                end

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                TextLabel.LayoutOrder = 6
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = Frame

                return Frame
            end,
            UpdateState = function(thisWidget)
                local Instance = thisWidget.Instance

                for i = 1, count do
                    local number = thisWidget.state.number

                    if p15 == "Color3" or p15 == "Color4" then
                        number = thisWidget.state.color

                        if i == 4 then
                            number = thisWidget.state.transparency
                        end
                    end

                    local DragField = Instance:FindFirstChild("DragField" .. tostring(i))
                    local InputField = DragField.InputField
                    local value = getValueByIndex(number.value, i, thisWidget.arguments)

                    if (p15 == "Color3" or p15 == "Color4") and not thisWidget.arguments.UseFloats then
                        value = math.round(value * 255)
                    end

                    local Format = thisWidget.arguments.Format[i] or thisWidget.arguments.Format[1]

                    if thisWidget.arguments.Prefix then
                        Format = thisWidget.arguments.Prefix[i] .. Format
                    end

                    DragField.Text = string.format(Format, value)
                    InputField.Text = tostring(value)

                    if thisWidget.state.editingText.value == i then
                        InputField.Visible = true
                        InputField:CaptureFocus()
                        DragField.TextTransparency = 1
                    else
                        InputField.Visible = false
                        DragField.TextTransparency = Iris._config.TextTransparency
                    end
                end

                if p15 == "Color3" or p15 == "Color4" then
                    local ColorBox = Instance.ColorBox

                    ColorBox.BackgroundColor3 = thisWidget.state.color.value

                    if p15 == "Color4" then
                        ColorBox.ImageTransparency = 1 - thisWidget.state.transparency.value
                    end
                end
            end
        })
    end

    local function generateColorDragScalar(p16: string, ...)
        local args = { ... }
        local dragScalar = generateDragScalar(p16, if p16 == "Color4" then 4 else 3, args[1])

        return widgets.extend(dragScalar, {
            Args = {
                Text = 1,
                UseFloats = 2,
                UseHSV = 3,
                Format = 4
            },
            Update = function(thisWidget)
                thisWidget.Instance.TextLabel.Text = thisWidget.arguments.Text or `Drag {p16}`

                if thisWidget.arguments.Format and typeof(thisWidget.arguments.Format) ~= "table" then
                    thisWidget.arguments.Format = { thisWidget.arguments.Format }
                elseif not thisWidget.arguments.Format then
                    if thisWidget.arguments.UseFloats then
                        thisWidget.arguments.Format = { "%.3f" }
                    else
                        thisWidget.arguments.Format = { "%d" }
                    end

                    thisWidget.arguments.Prefix = t5[p16 .. (if thisWidget.arguments.UseHSV then "_HSV" else "_RGB")]
                end

                thisWidget.arguments.Min = { 0, 0, 0, 0 }
                thisWidget.arguments.Max = { 1, 1, 1, 1 }
                thisWidget.arguments.Increment = { 0.001, 0.001, 0.001, 0.001 }

                if thisWidget.state then
                    thisWidget.state.color.lastChangeTick = Iris._cycleTick

                    if p16 == "Color4" then
                        thisWidget.state.transparency.lastChangeTick = Iris._cycleTick
                    end

                    Iris._widgets[thisWidget.type].UpdateState(thisWidget)
                end
            end,
            GenerateState = function(thisWidget)
                if thisWidget.state.color == nil then
                    thisWidget.state.color = Iris._widgetState(thisWidget, "color", args[1])
                end

                if p16 == "Color4" and thisWidget.state.transparency == nil then
                    thisWidget.state.transparency = Iris._widgetState(thisWidget, "transparency", args[2])
                end

                if thisWidget.state.editingText == nil then
                    thisWidget.state.editingText = Iris._widgetState(thisWidget, "editingText", false)
                end
            end
        })
    end

    local v3 = false
    local thisWidget2
    local n3 = 0
    local v4 = ""

    local function updateActiveSlider()
        if v3 == false or thisWidget2 == nil then
            return
        end

        local SliderField = thisWidget2.Instance:FindFirstChild("SliderField" .. tostring(n3))
        local GrabBar = SliderField.GrabBar
        local Increment = thisWidget2.arguments.Increment
            and getValueByIndex(thisWidget2.arguments.Increment, n3, thisWidget2.arguments)
            or t2[v4][n3]
        local Min = thisWidget2.arguments.Min and getValueByIndex(thisWidget2.arguments.Min, n3, thisWidget2.arguments)
            or t3[v4][n3]
        local Max = thisWidget2.arguments.Max and getValueByIndex(thisWidget2.arguments.Max, n3, thisWidget2.arguments)
            or t4[v4][n3]
        local X = GrabBar.AbsoluteSize.X
        local v26 = math.clamp(
            math.round((widgets.getMouseLocation().X - (SliderField.AbsolutePosition.X - widgets.GuiOffset.X + X / 2)) / (SliderField.AbsoluteSize.X - X) * math.floor((Max - Min) / Increment)) * Increment + Min,
            Min,
            Max
        )

        thisWidget2.state.number:set(updateValueByIndex(thisWidget2.state.number.value, n3, v26, thisWidget2.arguments))
        thisWidget2.lastNumberChangedTick = Iris._cycleTick + 1
    end

    local function SliderMouseDown(thisWidget, p17: string, layoutOrder: number)
        if widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
            thisWidget.state.editingText:set(layoutOrder)
        else
            v3 = true
            thisWidget2 = thisWidget
            n3 = layoutOrder
            v4 = p17
            updateActiveSlider()
        end
    end

    widgets.registerEvent("InputChanged", function()
        if Iris._started then
            updateActiveSlider()
        end
    end)
    widgets.registerEvent("InputEnded", function(input)
        if Iris._started and input.UserInputType == Enum.UserInputType.MouseButton1 and v3 then
            v3 = false
            thisWidget2 = nil
            n3 = 0
            v4 = ""
        end
    end)

    local function generateField3(thisWidget, layoutOrder: number, size: UDim2, p18: string)
        local TextButton = Instance.new("TextButton")

        TextButton.Name = "SliderField" .. tostring(layoutOrder)
        TextButton.AutomaticSize = Enum.AutomaticSize.Y
        TextButton.Size = size
        TextButton.BackgroundColor3 = Iris._config.FrameBgColor
        TextButton.BackgroundTransparency = Iris._config.FrameBgTransparency
        TextButton.Text = ""
        TextButton.AutoButtonColor = false
        TextButton.LayoutOrder = layoutOrder
        TextButton.ClipsDescendants = true
        widgets.applyFrameStyle(TextButton)
        widgets.applyTextStyle(TextButton)
        widgets.UISizeConstraint(TextButton, Vector2.xAxis)

        local TextLabel = Instance.new("TextLabel")

        TextLabel.Name = "OverlayText"
        TextLabel.Size = UDim2.fromScale(1, 1)
        TextLabel.BackgroundTransparency = 1
        TextLabel.BorderSizePixel = 0
        TextLabel.ZIndex = 10
        TextLabel.ClipsDescendants = true
        widgets.applyTextStyle(TextLabel)
        TextLabel.TextXAlignment = Enum.TextXAlignment.Center
        TextLabel.Parent = TextButton
        widgets.applyInteractionHighlights("Background", TextButton, TextButton, {
            Color = Iris._config.FrameBgColor,
            Transparency = Iris._config.FrameBgTransparency,
            HoveredColor = Iris._config.FrameBgHoveredColor,
            HoveredTransparency = Iris._config.FrameBgHoveredTransparency,
            ActiveColor = Iris._config.FrameBgActiveColor,
            ActiveTransparency = Iris._config.FrameBgActiveTransparency
        })

        local TextBox = Instance.new("TextBox")

        TextBox.Name = "InputField"
        TextBox.Size = UDim2.fromScale(1, 1)
        TextBox.BackgroundTransparency = 1
        TextBox.ClearTextOnFocus = false
        TextBox.TextTruncate = Enum.TextTruncate.AtEnd
        TextBox.ClipsDescendants = true
        TextBox.Visible = false
        widgets.applyFrameStyle(TextBox, true)
        widgets.applyTextStyle(TextBox)
        TextBox.Parent = TextButton
        TextBox.FocusLost:Connect(function()
            focusLost(thisWidget, TextBox, layoutOrder, p18)
        end)
        TextBox.Focused:Connect(function()
            TextBox.CursorPosition = #TextBox.Text + 1
            TextBox.SelectionStart = 1
            thisWidget.state.editingText:set(layoutOrder)
        end)
        widgets.applyButtonDown(TextButton, function()
            SliderMouseDown(thisWidget, p18, layoutOrder)
        end)

        local Frame = Instance.new("Frame")

        Frame.Name = "GrabBar"
        Frame.AnchorPoint = Vector2.new(0.5, 0.5)
        Frame.Position = UDim2.fromScale(0, 0.5)
        Frame.BackgroundColor3 = Iris._config.SliderGrabColor
        Frame.Transparency = Iris._config.SliderGrabTransparency
        Frame.BorderSizePixel = 0
        Frame.ZIndex = 5
        widgets.applyInteractionHighlights("Background", TextButton, Frame, {
            Color = Iris._config.SliderGrabColor,
            Transparency = Iris._config.SliderGrabTransparency,
            HoveredColor = Iris._config.SliderGrabColor,
            HoveredTransparency = Iris._config.SliderGrabTransparency,
            ActiveColor = Iris._config.SliderGrabActiveColor,
            ActiveTransparency = Iris._config.SliderGrabActiveTransparency
        })

        if Iris._config.GrabRounding > 0 then
            widgets.UICorner(Frame, Iris._config.GrabRounding)
        end

        widgets.UISizeConstraint(Frame, Vector2.new(Iris._config.GrabMinSize, 0))
        Frame.Parent = TextButton

        return TextButton
    end

    local function generateSliderScalar(p19: string, count: number, initialValue)
        local abstract = generateAbstract("Slider", p19, count, initialValue)

        return widgets.extend(abstract, {
            Generate = function(thisWidget)
                local Frame = Instance.new("Frame")

                Frame.Name = "Iris_Slider" .. p19
                Frame.AutomaticSize = Enum.AutomaticSize.Y
                Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
                Frame.BackgroundTransparency = 1
                Frame.BorderSizePixel = 0
                widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

                local udim = UDim.new(
                    Iris._config.ContentWidth.Scale / count,
                    (Iris._config.ContentWidth.Offset - Iris._config.ItemInnerSpacing.X * (count - 1)) / count
                )
                local v27 = UDim.new(
                    udim.Scale * (count - 1),
                    udim.Offset * (count - 1) + Iris._config.ItemInnerSpacing.X * (count - 1)
                )
                local v28 = Iris._config.ContentWidth - v27

                for i = 1, count do
                    generateField3(
                        thisWidget,
                        i,
                        if i == count then UDim2.new(v28, Iris._config.ContentHeight) else UDim2.new(udim, Iris._config.ContentHeight),
                        p19
                    ).Parent = Frame
                end

                local TextLabel = Instance.new("TextLabel")

                TextLabel.Name = "TextLabel"
                TextLabel.AutomaticSize = Enum.AutomaticSize.XY
                TextLabel.BackgroundTransparency = 1
                TextLabel.BorderSizePixel = 0
                TextLabel.LayoutOrder = 5
                widgets.applyTextStyle(TextLabel)
                TextLabel.Parent = Frame

                return Frame
            end,
            UpdateState = function(thisWidget)
                local Instance = thisWidget.Instance

                for i = 1, count do
                    local SliderField = Instance:FindFirstChild("SliderField" .. tostring(i))
                    local InputField = SliderField.InputField
                    local OverlayText = SliderField.OverlayText
                    local GrabBar = SliderField.GrabBar
                    local value = getValueByIndex(thisWidget.state.number.value, i, thisWidget.arguments)
                    local Format = thisWidget.arguments.Format[i] or thisWidget.arguments.Format[1]

                    if thisWidget.arguments.Prefix then
                        Format = thisWidget.arguments.Prefix[i] .. Format
                    end

                    OverlayText.Text = string.format(Format, value)
                    InputField.Text = tostring(value)

                    local Increment = thisWidget.arguments.Increment
                        and getValueByIndex(thisWidget.arguments.Increment, i, thisWidget.arguments)
                        or t2[p19][i]
                    local Min = thisWidget.arguments.Min
                        and getValueByIndex(thisWidget.arguments.Min, i, thisWidget.arguments)
                        or t3[p19][i]
                    local Max = thisWidget.arguments.Max
                        and getValueByIndex(thisWidget.arguments.Max, i, thisWidget.arguments)
                        or t4[p19][i]
                    local X = SliderField.AbsoluteSize.X
                    local v29 = X - GrabBar.AbsoluteSize.X
                    local v30 = (value - Min) / (Max - Min)
                    local v31 = math.floor((Max - Min) / Increment)
                    local v32 = math.clamp(math.floor(v30 * v31) / v31, 0, 1)
                    local xScale = v29 / X * v32 + (1 - v29 / X) / 2

                    GrabBar.Position = UDim2.fromScale(xScale, 0.5)

                    if thisWidget.state.editingText.value == i then
                        InputField.Visible = true
                        OverlayText.Visible = false
                        GrabBar.Visible = false
                        InputField:CaptureFocus()
                    else
                        InputField.Visible = false
                        OverlayText.Visible = true
                        GrabBar.Visible = true
                    end
                end
            end
        })
    end

    local function generateEnumSliderScalar(enum, initialValue)
        local sliderScalar = generateSliderScalar("Enum", 1, initialValue.Value)
        local t7 = { string }

        for _, enumItem in enum:GetEnumItems() do
            t7[enumItem.Value] = enumItem.Name
        end

        return widgets.extend(sliderScalar, {
            Args = {
                Text = 1
            },
            Update = function(thisWidget)
                local Instance = thisWidget.Instance

                Instance.TextLabel.Text = thisWidget.arguments.Text or "Input Enum"
                thisWidget.arguments.Increment = 1
                thisWidget.arguments.Min = 0
                thisWidget.arguments.Max = #enum:GetEnumItems() - 1

                local GrabBar = Instance:FindFirstChild("SliderField1").GrabBar
                local xScale = 1 / math.floor(#enum:GetEnumItems())

                GrabBar.Size = UDim2.fromScale(xScale, 1)
            end,
            GenerateState = function(thisWidget)
                if thisWidget.state.number == nil then
                    thisWidget.state.number = Iris._widgetState(thisWidget, "number", initialValue.Value)
                end

                if thisWidget.state.enumItem == nil then
                    thisWidget.state.enumItem = Iris._widgetState(thisWidget, "enumItem", initialValue)
                end

                if thisWidget.state.editingText == nil then
                    thisWidget.state.editingText = Iris._widgetState(thisWidget, "editingText", false)
                end
            end
        })
    end

    local inputScalar = generateInputScalar("Num", 1, 0)

    inputScalar.Args.NoButtons = 6
    Iris.WidgetConstructor("InputNum", inputScalar)
    Iris.WidgetConstructor("InputVector2", generateInputScalar("Vector2", 2, Vector2.zero))
    Iris.WidgetConstructor("InputVector3", generateInputScalar("Vector3", 3, Vector3.new(0, 0, 0)))
    Iris.WidgetConstructor("InputUDim", generateInputScalar("UDim", 2, UDim.new()))
    Iris.WidgetConstructor("InputUDim2", generateInputScalar("UDim2", 4, UDim2.new()))
    Iris.WidgetConstructor("InputRect", generateInputScalar("Rect", 4, Rect.new(0, 0, 0, 0)))
    Iris.WidgetConstructor("DragNum", generateDragScalar("Num", 1, 0))
    Iris.WidgetConstructor("DragVector2", generateDragScalar("Vector2", 2, Vector2.zero))
    Iris.WidgetConstructor("DragVector3", generateDragScalar("Vector3", 3, Vector3.new(0, 0, 0)))
    Iris.WidgetConstructor("DragUDim", generateDragScalar("UDim", 2, UDim.new()))
    Iris.WidgetConstructor("DragUDim2", generateDragScalar("UDim2", 4, UDim2.new()))
    Iris.WidgetConstructor("DragRect", generateDragScalar("Rect", 4, Rect.new(0, 0, 0, 0)))
    Iris.WidgetConstructor("InputColor3", generateColorDragScalar("Color3", Color3.fromRGB(0, 0, 0)))
    Iris.WidgetConstructor("InputColor4", generateColorDragScalar("Color4", Color3.fromRGB(0, 0, 0), 0))
    Iris.WidgetConstructor("SliderNum", generateSliderScalar("Num", 1, 0))
    Iris.WidgetConstructor("SliderVector2", generateSliderScalar("Vector2", 2, Vector2.zero))
    Iris.WidgetConstructor("SliderVector3", generateSliderScalar("Vector3", 3, Vector3.new(0, 0, 0)))
    Iris.WidgetConstructor("SliderUDim", generateSliderScalar("UDim", 2, UDim.new()))
    Iris.WidgetConstructor("SliderUDim2", generateSliderScalar("UDim2", 4, UDim2.new()))
    Iris.WidgetConstructor("SliderRect", generateSliderScalar("Rect", 4, Rect.new(0, 0, 0, 0)))
    Iris.WidgetConstructor("InputText", {
        hasState = true,
        hasChildren = false,
        Args = {
            Text = 1,
            TextHint = 2,
            ReadOnly = 3,
            MultiLine = 4
        },
        Events = {
            textChanged = {
                Init = function(thisWidget)
                    thisWidget.lastTextChangedTick = 0
                end,
                Get = function(thisWidget)
                    return thisWidget.lastTextChangedTick == Iris._cycleTick
                end
            },
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance
            end)
        },
        Generate = function(thisWidget)
            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_InputText"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(Iris._config.ItemWidth, UDim.new())
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            widgets.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new(0, Iris._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center

            local TextBox = Instance.new("TextBox")

            TextBox.Name = "InputField"
            TextBox.AutomaticSize = Enum.AutomaticSize.Y
            TextBox.Size = UDim2.new(Iris._config.ContentWidth, Iris._config.ContentHeight)
            TextBox.BackgroundColor3 = Iris._config.FrameBgColor
            TextBox.BackgroundTransparency = Iris._config.FrameBgTransparency
            TextBox.Text = ""
            TextBox.TextYAlignment = Enum.TextYAlignment.Top
            TextBox.PlaceholderColor3 = Iris._config.TextDisabledColor
            TextBox.ClearTextOnFocus = false
            TextBox.ClipsDescendants = true
            widgets.applyFrameStyle(TextBox)
            widgets.applyTextStyle(TextBox)
            widgets.UISizeConstraint(TextBox, Vector2.xAxis)
            TextBox.Parent = Frame
            TextBox.FocusLost:Connect(function()
                thisWidget.state.text:set(TextBox.Text)
                thisWidget.lastTextChangedTick = Iris._cycleTick + 1
            end)

            local yOffset = Iris._config.TextSize + 2 * Iris._config.FramePadding.Y
            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TextLabel"
            TextLabel.AutomaticSize = Enum.AutomaticSize.X
            TextLabel.Size = UDim2.fromOffset(0, yOffset)
            TextLabel.BackgroundTransparency = 1
            TextLabel.BorderSizePixel = 0
            TextLabel.LayoutOrder = 1
            widgets.applyTextStyle(TextLabel)
            TextLabel.Parent = Frame

            return Frame
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.text == nil then
                thisWidget.state.text = Iris._widgetState(thisWidget, "text", "")
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local TextLabel = Instance.TextLabel
            local InputField = Instance.InputField

            TextLabel.Text = thisWidget.arguments.Text or "Input Text"
            InputField.PlaceholderText = thisWidget.arguments.TextHint or ""
            InputField.TextEditable = not thisWidget.arguments.ReadOnly
            InputField.MultiLine = thisWidget.arguments.MultiLine or false
        end,
        UpdateState = function(thisWidget)
            thisWidget.Instance.InputField.Text = thisWidget.state.text.value
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
            widgets.discardState(thisWidget)
        end
    })
end
