require(script.Parent.Parent.Types)

return function(Iris, p1)
    local t1 = {}
    local t2 = {}
    local v1 = false
    local thisWidget
    local n1 = 0
    local n2 = -1
    local n3 = -1
    local n4 = 0

    local function CalculateMinColumnWidth(thisWidget, key: number)
        local n5 = 0

        for _, cellInstance in thisWidget._cellInstances do
            for _, child in cellInstance[key]:GetChildren() do
                if child:IsA("GuiObject") then
                    n5 = math.max(n5, child.AbsoluteSize.X)
                end
            end
        end

        thisWidget._minWidths[key] = n5 + 2 * Iris._config.CellPadding.X
    end

    table.insert(Iris._postCycleCallbacks, function()
        for _, value in t1 do
            for v2, rowCycle in value._rowCycles do
                if rowCycle < Iris._cycleTick - 1 then
                    local rowInstance = value._rowInstances[v2]
                    local rowBorder = value._rowBorders[v2 - 1]

                    if rowInstance ~= nil then
                        rowInstance:Destroy()
                    end

                    if rowBorder ~= nil then
                        rowBorder:Destroy()
                    end

                    value._rowInstances[v2] = nil
                    value._rowBorders[v2 - 1] = nil
                    value._cellInstances[v2] = nil
                    value._rowCycles[v2] = nil
                end
            end

            value._rowIndex = 1
            value._columnIndex = 1
            value.Instance.BorderContainer.Size = UDim2.new(1, 0, 0, value._rowContainer.AbsoluteSize.Y)
            value._columnBorders[0].Size = UDim2.fromOffset(5, value._rowContainer.AbsoluteSize.Y)
        end

        for thisWidget, value in t2 do
            local v3 = false

            for key, _ in value do
                CalculateMinColumnWidth(thisWidget, key)
                v3 = true
            end

            if v3 then
                table.clear(value)
                Iris._widgets.Table.UpdateState(thisWidget)
            end
        end
    end)

    local function UpdateActiveColumn()
        if v1 == false or thisWidget == nil then
            return
        end

        local widths = thisWidget.state.widths
        local NumColumns = thisWidget.arguments.NumColumns
        local Instance = thisWidget.Instance
        local BorderContainer = Instance.BorderContainer
        local FixedWidth = thisWidget.arguments.FixedWidth
        local v4 = 2 * Iris._config.CellPadding.X

        if n2 == -1 then
            n2 = widths.value[n1]

            if n2 == 0 then
                n2 = v4 / Instance.AbsoluteSize.X
            end

            n3 = widths.value[n1 + 1] or -1

            if n3 == 0 then
                n3 = v4 / Instance.AbsoluteSize.X
            end
        end

        local X = Instance.AbsolutePosition.X
        local v5 = if n1 == 1 then 0 else math.floor(BorderContainer:FindFirstChild(`Border_{n1 - 1}`).AbsolutePosition.X + 3 - X)
        local v6 = if NumColumns - 1 <= n1 then Instance.AbsoluteSize.X else math.floor(BorderContainer:FindFirstChild(`Border_{n1 + 1}`).AbsolutePosition.X + 3 - X)
        local v7 = X - p1.GuiOffset.X
        local v8 = math.clamp(p1.getMouseLocation().X, v5 + v7 + v4, v6 + v7 - v4) - n4
        local v9 = n2 / (n4 - v7 - v5)

        if FixedWidth then
            widths.value[n1] = math.clamp(math.round(n2 + v8), v4, Instance.AbsoluteSize.X - v5)
        else
            local v10 = v9 * v8

            widths.value[n1] = math.clamp(n2 + v10, 0, (v6 - v5 - v4) / Instance.AbsoluteSize.X)

            if n1 < NumColumns then
                widths.value[n1 + 1] = math.clamp(n3 - v10, 0, 1)
            end
        end

        widths:set(widths.value, true)
    end

    local function ColumnMouseDown(p2, p3: number)
        v1 = true
        thisWidget = p2
        n1 = p3
        n2 = -1
        n3 = -1
        n4 = p1.getMouseLocation().X
    end

    p1.registerEvent("InputChanged", function()
        if Iris._started then
            UpdateActiveColumn()
        end
    end)
    p1.registerEvent("InputEnded", function(input)
        if Iris._started and input.UserInputType == Enum.UserInputType.MouseButton1 and v1 then
            v1 = false
            thisWidget = nil
            n1 = 0
            n2 = -1
            n3 = -1
            n4 = 0
        end
    end)

    local function GenerateCell(_, i: number, width: UDim, p5: boolean)
        local TextButton

        if p5 then
            TextButton = Instance.new("TextButton")
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
        else
            TextButton = Instance.new("Frame")
        end

        TextButton.Name = `Cell_{i}`
        TextButton.AutomaticSize = Enum.AutomaticSize.Y
        TextButton.Size = UDim2.new(width, UDim.new())
        TextButton.BackgroundTransparency = 1
        TextButton.ZIndex = i
        TextButton.LayoutOrder = i
        TextButton.ClipsDescendants = true

        if p5 then
            p1.applyInteractionHighlights("Background", TextButton, TextButton, {
                Transparency = 1,
                Color = Iris._config.HeaderColor,
                HoveredColor = Iris._config.HeaderHoveredColor,
                HoveredTransparency = Iris._config.HeaderHoveredTransparency,
                ActiveColor = Iris._config.HeaderActiveColor,
                ActiveTransparency = Iris._config.HeaderActiveTransparency
            })
        end

        p1.UIPadding(TextButton, Iris._config.CellPadding)
        p1.UIListLayout(TextButton, Enum.FillDirection.Vertical, UDim.new())
        p1.UISizeConstraint(TextButton, Vector2.new(2 * Iris._config.CellPadding.X, 0))

        return TextButton
    end

    local function GenerateColumnBorder(thisWidget2, zIndex: number, p6: string)
        local ImageButton = Instance.new("ImageButton")

        ImageButton.Name = `Border_{zIndex}`
        ImageButton.Size = UDim2.new(0, 5, 1, 0)
        ImageButton.BackgroundTransparency = 1
        ImageButton.Image = ""
        ImageButton.ImageTransparency = 1
        ImageButton.AutoButtonColor = false
        ImageButton.ZIndex = zIndex
        ImageButton.LayoutOrder = zIndex * 2

        local xOffset = if zIndex == thisWidget2.arguments.NumColumns then 3 else 2
        local Frame = Instance.new("Frame")

        Frame.Name = "Line"
        Frame.Size = UDim2.new(0, 1, 1, 0)
        Frame.Position = UDim2.fromOffset(xOffset, 0)
        Frame.BackgroundColor3 = Iris._config[`TableBorder{p6}Color`]
        Frame.BackgroundTransparency = Iris._config[`TableBorder{p6}Transparency`]
        Frame.BorderSizePixel = 0
        Frame.Parent = ImageButton

        local Frame2 = Instance.new("Frame")

        Frame2.Name = "Hover"
        Frame2.Position = UDim2.fromOffset(xOffset, 0)
        Frame2.Size = UDim2.new(0, 1, 1, 0)
        Frame2.BackgroundColor3 = Iris._config[`TableBorder{p6}Color`]
        Frame2.BackgroundTransparency = Iris._config[`TableBorder{p6}Transparency`]
        Frame2.BorderSizePixel = 0
        Frame2.Visible = thisWidget2.arguments.Resizable
        Frame2.Parent = ImageButton
        p1.applyInteractionHighlights("Background", ImageButton, Frame2, {
            Transparency = 1,
            Color = Iris._config.ResizeGripColor,
            HoveredColor = Iris._config.ResizeGripHoveredColor,
            HoveredTransparency = Iris._config.ResizeGripHoveredTransparency,
            ActiveColor = Iris._config.ResizeGripActiveColor,
            ActiveTransparency = Iris._config.ResizeGripActiveTransparency
        })
        p1.applyButtonDown(ImageButton, function()
            if thisWidget2.arguments.Resizable then
                v1 = true
                thisWidget = thisWidget2
                n1 = zIndex
                n2 = -1
                n3 = -1
                n4 = p1.getMouseLocation().X
            end
        end)

        return ImageButton
    end

    local function GenerateRow(thisWidget, rowIndex: number)
        local Frame = Instance.new("Frame")

        Frame.Name = `Row_{rowIndex}`
        Frame.AutomaticSize = Enum.AutomaticSize.Y
        Frame.Size = UDim2.fromScale(1, 0)

        if rowIndex == 0 then
            Frame.BackgroundColor3 = Iris._config.TableHeaderColor
            Frame.BackgroundTransparency = Iris._config.TableHeaderTransparency
        elseif thisWidget.arguments.RowBackground == true then
            if rowIndex % 2 == 0 then
                Frame.BackgroundColor3 = Iris._config.TableRowBgAltColor
                Frame.BackgroundTransparency = Iris._config.TableRowBgAltTransparency
            else
                Frame.BackgroundColor3 = Iris._config.TableRowBgColor
                Frame.BackgroundTransparency = Iris._config.TableRowBgTransparency
            end
        else
            Frame.BackgroundTransparency = 1
        end

        Frame.BorderSizePixel = 0
        Frame.ZIndex = rowIndex * 2 - 1
        Frame.LayoutOrder = rowIndex * 2 - 1
        Frame.ClipsDescendants = true
        p1.UIListLayout(Frame, Enum.FillDirection.Horizontal, UDim.new())

        local _cellInstances = thisWidget._cellInstances
        local NumColumns = thisWidget.arguments.NumColumns

        _cellInstances[rowIndex] = table.create(NumColumns)

        for i = 1, thisWidget.arguments.NumColumns do
            local Cell = GenerateCell(thisWidget, i, thisWidget._widths[i], rowIndex == 0)

            Cell.Parent = Frame
            thisWidget._cellInstances[rowIndex][i] = Cell
        end

        thisWidget._rowInstances[rowIndex] = Frame

        return Frame
    end

    local function GenerateRowBorder(_, p8: number, p9: string)
        local Frame = Instance.new("Frame")

        Frame.Name = `Border_{p8}`
        Frame.Size = UDim2.fromScale(1, 0)
        Frame.BackgroundTransparency = 1
        Frame.ZIndex = p8 * 2
        Frame.LayoutOrder = p8 * 2

        local Frame2 = Instance.new("Frame")

        Frame2.Name = "Line"
        Frame2.AnchorPoint = Vector2.new(0, 0.5)
        Frame2.Size = UDim2.new(1, 0, 0, 1)
        Frame2.BackgroundColor3 = Iris._config[`TableBorder{p9}Color`]
        Frame2.BackgroundTransparency = Iris._config[`TableBorder{p9}Transparency`]
        Frame2.BorderSizePixel = 0
        Frame2.Parent = Frame

        return Frame
    end

    Iris.WidgetConstructor("Table", {
        hasState = true,
        hasChildren = true,
        Args = {
            NumColumns = 1,
            Header = 2,
            RowBackground = 3,
            OuterBorders = 4,
            InnerBorders = 5,
            Resizable = 6,
            FixedWidth = 7,
            ProportionalWidth = 8,
            LimitTableWidth = 9
        },
        Events = {},
        Generate = function(thisWidget)
            t1[thisWidget.ID] = thisWidget
            t2[thisWidget] = {}

            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Table"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.fromScale(1, 0)
            Frame.BackgroundTransparency = 1

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "RowContainer"
            Frame2.AutomaticSize = Enum.AutomaticSize.Y
            Frame2.Size = UDim2.fromScale(1, 0)
            Frame2.BackgroundTransparency = 1
            Frame2.ZIndex = 1
            p1.UISizeConstraint(Frame2)
            p1.UIListLayout(Frame2, Enum.FillDirection.Vertical, UDim.new())
            Frame2.Parent = Frame
            thisWidget._rowContainer = Frame2

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "BorderContainer"
            Frame3.Size = UDim2.fromScale(1, 1)
            Frame3.BackgroundTransparency = 1
            Frame3.ZIndex = 2
            Frame3.ClipsDescendants = true
            p1.UISizeConstraint(Frame3)
            p1.UIListLayout(Frame3, Enum.FillDirection.Horizontal, UDim.new())
            p1.UIStroke(Frame3, 1, Iris._config.TableBorderStrongColor, Iris._config.TableBorderStrongTransparency)
            Frame3.Parent = Frame
            thisWidget._columnIndex = 1
            thisWidget._rowIndex = 1
            thisWidget._rowInstances = {}
            thisWidget._cellInstances = {}
            thisWidget._rowBorders = {}
            thisWidget._columnBorders = {}
            thisWidget._rowCycles = {}

            local v11 = #Iris._postCycleCallbacks + 1
            local v12 = Iris._cycleTick + 1

            Iris._postCycleCallbacks[v11] = function()
                if v12 <= Iris._cycleTick then
                    if thisWidget.lastCycleTick ~= -1 then
                        thisWidget.state.widths.lastChangeTick = Iris._cycleTick
                        Iris._widgets.Table.UpdateState(thisWidget)
                    end

                    Iris._postCycleCallbacks[v11] = nil
                end
            end

            return Frame
        end,
        GenerateState = function(thisWidget)
            local NumColumns = thisWidget.arguments.NumColumns

            if thisWidget.state.widths == nil then
                local v13 = 1 / NumColumns
                local initialValue = table.create(NumColumns, v13)

                thisWidget.state.widths = Iris._widgetState(thisWidget, "widths", initialValue)
            end

            thisWidget._widths = table.create(NumColumns, UDim.new())
            thisWidget._minWidths = table.create(NumColumns, 0)

            local Instance = thisWidget.Instance
            local BorderContainer = Instance.BorderContainer

            thisWidget._cellInstances[-1] = table.create(NumColumns)

            for i = 1, NumColumns do
                local Light = GenerateColumnBorder(thisWidget, i, "Light")

                Light.Visible = thisWidget.arguments.InnerBorders
                thisWidget._columnBorders[i] = Light
                Light.Parent = BorderContainer

                local Cell = GenerateCell(thisWidget, i, thisWidget._widths[i], false)
                local UISizeConstraint = Cell:FindFirstChild("UISizeConstraint")
                local v14 = 2 * Iris._config.CellPadding.X + (if i > 1 then -2 else 0)
                local v15 = if i < NumColumns then -3 else 0

                UISizeConstraint.MinSize = Vector2.new(v14 + v15, 0)
                Cell.LayoutOrder = i * 2 - 1
                thisWidget._cellInstances[-1][i] = Cell
                Cell.Parent = BorderContainer
            end

            local Strong = GenerateColumnBorder(thisWidget, NumColumns, "Strong")

            thisWidget._columnBorders[0] = Strong
            Strong.Parent = Instance
        end,
        Update = function(thisWidget)
            local NumColumns = thisWidget.arguments.NumColumns

            assert(NumColumns >= 1, "Iris.Table must have at least one column.")

            if thisWidget._widths ~= nil and #thisWidget._widths ~= NumColumns then
                thisWidget.arguments.NumColumns = #thisWidget._widths
                warn("NumColumns cannot change once set. See documentation.")
            end

            for key, rowInstance in thisWidget._rowInstances do
                if key == 0 then
                    rowInstance.BackgroundColor3 = Iris._config.TableHeaderColor
                    rowInstance.BackgroundTransparency = Iris._config.TableHeaderTransparency
                elseif thisWidget.arguments.RowBackground == true then
                    if key % 2 == 0 then
                        rowInstance.BackgroundColor3 = Iris._config.TableRowBgAltColor
                        rowInstance.BackgroundTransparency = Iris._config.TableRowBgAltTransparency
                    else
                        rowInstance.BackgroundColor3 = Iris._config.TableRowBgColor
                        rowInstance.BackgroundTransparency = Iris._config.TableRowBgTransparency
                    end
                else
                    rowInstance.BackgroundTransparency = 1
                end
            end

            for _, rowBorder in thisWidget._rowBorders do
                rowBorder.Visible = thisWidget.arguments.InnerBorders
            end

            for _, columnBorder in thisWidget._columnBorders do
                columnBorder.Visible = thisWidget.arguments.InnerBorders or thisWidget.arguments.Resizable
            end

            for _, columnBorder in thisWidget._columnBorders do
                local Hover = columnBorder:FindFirstChild("Hover")

                if Hover then
                    Hover.Visible = thisWidget.arguments.Resizable
                end
            end

            if thisWidget._columnBorders[NumColumns] ~= nil then
                thisWidget._columnBorders[NumColumns].Visible = not thisWidget.arguments.LimitTableWidth
                    and (thisWidget.arguments.Resizable or thisWidget.arguments.InnerBorders)
                thisWidget._columnBorders[0].Visible = thisWidget.arguments.LimitTableWidth
                    and (thisWidget.arguments.Resizable or thisWidget.arguments.OuterBorders)
            end

            local rowInstance = thisWidget._rowInstances[0]
            local rowBorder = thisWidget._rowBorders[0]

            if rowInstance ~= nil then
                rowInstance.Visible = thisWidget.arguments.Header
            end

            if rowBorder ~= nil then
                rowBorder.Visible = thisWidget.arguments.Header and thisWidget.arguments.InnerBorders
            end

            thisWidget.Instance.BorderContainer.UIStroke.Enabled = thisWidget.arguments.OuterBorders

            for i = 1, thisWidget.arguments.NumColumns do
                t2[thisWidget][i] = true
            end

            if thisWidget._widths ~= nil then
                Iris._widgets.Table.UpdateState(thisWidget)
            end
        end,
        UpdateState = function(thisWidget)
            local Instance = thisWidget.Instance
            local BorderContainer = Instance.BorderContainer
            local RowContainer = Instance.RowContainer
            local NumColumns = thisWidget.arguments.NumColumns
            local value = thisWidget.state.widths.value
            local _minWidths = thisWidget._minWidths
            local FixedWidth = thisWidget.arguments.FixedWidth
            local ProportionalWidth = thisWidget.arguments.ProportionalWidth

            if not thisWidget.arguments.Resizable then
                if FixedWidth then
                    if ProportionalWidth then
                        for i = 1, NumColumns do
                            value[i] = _minWidths[i]
                        end
                    else
                        local n6 = 0

                        for _, minWidth in _minWidths do
                            n6 = math.max(n6, minWidth)
                        end

                        for i = 1, NumColumns do
                            value[i] = n6
                        end
                    end
                elseif ProportionalWidth then
                    local n7 = 0

                    for _, minWidth in _minWidths do
                        n7 += minWidth
                    end

                    local v16 = 1 / n7

                    for i = 1, NumColumns do
                        value[i] = v16 * _minWidths[i]
                    end
                else
                    local v17 = 1 / NumColumns

                    for i = 1, NumColumns do
                        value[i] = v17
                    end
                end
            end

            local udim = UDim.new()

            for i = 1, NumColumns do
                local v18 = value[i]
                local v19 = if FixedWidth then 0 else math.clamp(v18, 0, 1)
                local v20 = if FixedWidth then math.max(v18, 0) else 0
                local width = UDim.new(v19, v20)

                thisWidget._widths[i] = width
                udim += width

                for _, cellInstance in thisWidget._cellInstances do
                    cellInstance[i].Size = UDim2.new(width, UDim.new())
                end

                local v21 = thisWidget._cellInstances[-1][i]
                local v22 = if i > 1 then -2 else 0

                v21.Size = UDim2.new(width + UDim.new(0, v22 - 3), UDim.new())
            end

            local Offset = udim.Offset

            if not thisWidget.arguments.FixedWidth or not thisWidget.arguments.LimitTableWidth then
                Offset = (1/0)
            end

            BorderContainer.UISizeConstraint.MaxSize = Vector2.new(Offset, (1/0))
            RowContainer.UISizeConstraint.MaxSize = Vector2.new(Offset, (1/0))
            thisWidget._columnBorders[0].Position = UDim2.fromOffset(Offset - 3, 0)
        end,
        ChildAdded = function(thisWidget, _)
            local _rowIndex = thisWidget._rowIndex
            local _columnIndex = thisWidget._columnIndex
            local rowInstance = thisWidget._rowInstances[_rowIndex]

            thisWidget._rowCycles[_rowIndex] = Iris._cycleTick
            t2[thisWidget][_columnIndex] = true

            if rowInstance ~= nil then
                return thisWidget._cellInstances[_rowIndex][_columnIndex]
            end

            local Row = GenerateRow(thisWidget, _rowIndex)

            if _rowIndex == 0 then
                Row.Visible = thisWidget.arguments.Header
            end

            Row.Parent = thisWidget._rowContainer

            if _rowIndex > 0 then
                local RowBorder = GenerateRowBorder(
                    thisWidget,
                    _rowIndex - 1,
                    if _rowIndex == 1 then "Strong" else "Light"
                )

                RowBorder.Visible = thisWidget.arguments.InnerBorders and (_rowIndex ~= 1
                    or thisWidget.arguments.Header
                        and thisWidget.arguments.InnerBorders
                        and thisWidget._rowInstances[0] ~= nil)
                thisWidget._rowBorders[_rowIndex - 1] = RowBorder
                RowBorder.Parent = thisWidget._rowContainer
            end

            return thisWidget._cellInstances[_rowIndex][_columnIndex]
        end,
        ChildDiscarded = function(thisWidget, thisChild)
            local InstanceParent = thisChild.Instance.Parent

            if InstanceParent ~= nil then
                local num = tonumber(InstanceParent.Name:sub(6))

                if num then
                    t2[thisWidget][num] = true
                end
            end
        end,
        Discard = function(thisWidget)
            t1[thisWidget.ID] = nil
            t2[thisWidget] = nil
            thisWidget.Instance:Destroy()
            p1.discardState(thisWidget)
        end
    })
end
