require(script.Parent.Types)

return function(Iris)
    local function wrapper(widgetType)
        return function(arguments, states)
            return Iris.Internal._Insert(widgetType, arguments, states)
        end
    end

    local widgetType = "Window"

    Iris.Window = function(arguments, states)
        return Iris.Internal._Insert(widgetType, arguments, states)
    end
    Iris.SetFocusedWindow = Iris.Internal.SetFocusedWindow

    local tooltipName = "Tooltip"

    Iris.Tooltip = function(arguments, states)
        return Iris.Internal._Insert(tooltipName, arguments, states)
    end

    local menuBarName = "MenuBar"

    Iris.MenuBar = function(arguments, states)
        return Iris.Internal._Insert(menuBarName, arguments, states)
    end

    local menuName = "Menu"

    Iris.Menu = function(arguments, states)
        return Iris.Internal._Insert(menuName, arguments, states)
    end

    local menuItemName = "MenuItem"

    Iris.MenuItem = function(arguments, states)
        return Iris.Internal._Insert(menuItemName, arguments, states)
    end

    local menuToggleName = "MenuToggle"

    Iris.MenuToggle = function(arguments, states)
        return Iris.Internal._Insert(menuToggleName, arguments, states)
    end

    local separatorName = "Separator"

    Iris.Separator = function(arguments, states)
        return Iris.Internal._Insert(separatorName, arguments, states)
    end

    local indentName = "Indent"

    Iris.Indent = function(arguments, states)
        return Iris.Internal._Insert(indentName, arguments, states)
    end

    local sameLineName = "SameLine"

    Iris.SameLine = function(arguments, states)
        return Iris.Internal._Insert(sameLineName, arguments, states)
    end

    local groupName = "Group"

    Iris.Group = function(arguments, states)
        return Iris.Internal._Insert(groupName, arguments, states)
    end

    local textName = "Text"

    Iris.Text = function(arguments, states)
        return Iris.Internal._Insert(textName, arguments, states)
    end
    Iris.TextWrapped = function(p1)
        p1[2] = true

        return Iris.Internal._Insert("Text", p1)
    end
    Iris.TextColored = function(arguments)
        arguments[3] = arguments[2]
        arguments[2] = nil

        return Iris.Internal._Insert("Text", arguments)
    end

    local separatorTextName = "SeparatorText"

    Iris.SeparatorText = function(arguments, states)
        return Iris.Internal._Insert(separatorTextName, arguments, states)
    end

    local inputTextName = "InputText"

    Iris.InputText = function(arguments, states)
        return Iris.Internal._Insert(inputTextName, arguments, states)
    end

    local buttonName = "Button"

    Iris.Button = function(arguments, states)
        return Iris.Internal._Insert(buttonName, arguments, states)
    end

    local smallButtonName = "SmallButton"

    Iris.SmallButton = function(arguments, states)
        return Iris.Internal._Insert(smallButtonName, arguments, states)
    end

    local checkboxName = "Checkbox"

    Iris.Checkbox = function(arguments, states)
        return Iris.Internal._Insert(checkboxName, arguments, states)
    end

    local radioButtonName = "RadioButton"

    Iris.RadioButton = function(arguments, states)
        return Iris.Internal._Insert(radioButtonName, arguments, states)
    end

    local imageName = "Image"

    Iris.Image = function(arguments, states)
        return Iris.Internal._Insert(imageName, arguments, states)
    end

    local imageButtonName = "ImageButton"

    Iris.ImageButton = function(arguments, states)
        return Iris.Internal._Insert(imageButtonName, arguments, states)
    end

    local treeName = "Tree"

    Iris.Tree = function(arguments, states)
        return Iris.Internal._Insert(treeName, arguments, states)
    end

    local collapsingHeaderName = "CollapsingHeader"

    Iris.CollapsingHeader = function(arguments, states)
        return Iris.Internal._Insert(collapsingHeaderName, arguments, states)
    end

    local tabBarName = "TabBar"

    Iris.TabBar = function(arguments, states)
        return Iris.Internal._Insert(tabBarName, arguments, states)
    end

    local tabName = "Tab"

    Iris.Tab = function(arguments, states)
        return Iris.Internal._Insert(tabName, arguments, states)
    end

    local inputNumName = "InputNum"

    Iris.InputNum = function(arguments, states)
        return Iris.Internal._Insert(inputNumName, arguments, states)
    end

    local inputVector2Name = "InputVector2"

    Iris.InputVector2 = function(arguments, states)
        return Iris.Internal._Insert(inputVector2Name, arguments, states)
    end

    local inputVector3Name = "InputVector3"

    Iris.InputVector3 = function(arguments, states)
        return Iris.Internal._Insert(inputVector3Name, arguments, states)
    end

    local inputUDimName = "InputUDim"

    Iris.InputUDim = function(arguments, states)
        return Iris.Internal._Insert(inputUDimName, arguments, states)
    end

    local inputUDim2Name = "InputUDim2"

    Iris.InputUDim2 = function(arguments, states)
        return Iris.Internal._Insert(inputUDim2Name, arguments, states)
    end

    local inputRectName = "InputRect"

    Iris.InputRect = function(arguments, states)
        return Iris.Internal._Insert(inputRectName, arguments, states)
    end

    local dragNumName = "DragNum"

    Iris.DragNum = function(arguments, states)
        return Iris.Internal._Insert(dragNumName, arguments, states)
    end

    local dragVector2Name = "DragVector2"

    Iris.DragVector2 = function(arguments, states)
        return Iris.Internal._Insert(dragVector2Name, arguments, states)
    end

    local dragVector3Name = "DragVector3"

    Iris.DragVector3 = function(arguments, states)
        return Iris.Internal._Insert(dragVector3Name, arguments, states)
    end

    local dragUDimName = "DragUDim"

    Iris.DragUDim = function(arguments, states)
        return Iris.Internal._Insert(dragUDimName, arguments, states)
    end

    local dragUDim2Name = "DragUDim2"

    Iris.DragUDim2 = function(arguments, states)
        return Iris.Internal._Insert(dragUDim2Name, arguments, states)
    end

    local dragRectName = "DragRect"

    Iris.DragRect = function(arguments, states)
        return Iris.Internal._Insert(dragRectName, arguments, states)
    end

    local inputColor3Name = "InputColor3"

    Iris.InputColor3 = function(arguments, states)
        return Iris.Internal._Insert(inputColor3Name, arguments, states)
    end

    local inputColor4Name = "InputColor4"

    Iris.InputColor4 = function(arguments, states)
        return Iris.Internal._Insert(inputColor4Name, arguments, states)
    end

    local sliderNumName = "SliderNum"

    Iris.SliderNum = function(arguments, states)
        return Iris.Internal._Insert(sliderNumName, arguments, states)
    end

    local sliderVector2Name = "SliderVector2"

    Iris.SliderVector2 = function(arguments, states)
        return Iris.Internal._Insert(sliderVector2Name, arguments, states)
    end

    local sliderVector3Name = "SliderVector3"

    Iris.SliderVector3 = function(arguments, states)
        return Iris.Internal._Insert(sliderVector3Name, arguments, states)
    end

    local sliderUDimName = "SliderUDim"

    Iris.SliderUDim = function(arguments, states)
        return Iris.Internal._Insert(sliderUDimName, arguments, states)
    end

    local sliderUDim2Name = "SliderUDim2"

    Iris.SliderUDim2 = function(arguments, states)
        return Iris.Internal._Insert(sliderUDim2Name, arguments, states)
    end

    local sliderRectName = "SliderRect"

    Iris.SliderRect = function(arguments, states)
        return Iris.Internal._Insert(sliderRectName, arguments, states)
    end

    local selectableName = "Selectable"

    Iris.Selectable = function(arguments, states)
        return Iris.Internal._Insert(selectableName, arguments, states)
    end

    local comboName = "Combo"

    Iris.Combo = function(arguments, states)
        return Iris.Internal._Insert(comboName, arguments, states)
    end
    Iris.ComboArray = function(arguments, p2, p3: table)
        local states = if p2 == nil then Iris.State(p3[1]) else p2
        local combo = Iris.Internal._Insert("Combo", arguments, states)
        local index = combo.state.index

        for _, value in p3 do
            Iris.Internal._Insert("Selectable", { value, value }, {
                index = index
            })
        end

        Iris.End()

        return combo
    end
    Iris.ComboEnum = function(arguments, p4, enum)
        local states = if p4 == nil then Iris.State(enum:GetEnumItems()[1]) else p4
        local combo = Iris.Internal._Insert("Combo", arguments, states)
        local index = combo.state.index

        for _, enumItem in enum:GetEnumItems() do
            Iris.Internal._Insert("Selectable", { enumItem.Name, enumItem }, {
                index = index
            })
        end

        Iris.End()

        return combo
    end
    Iris.InputEnum = Iris.ComboEnum

    local progressBarName = "ProgressBar"

    Iris.ProgressBar = function(arguments, states)
        return Iris.Internal._Insert(progressBarName, arguments, states)
    end

    local plotLinesName = "PlotLines"

    Iris.PlotLines = function(arguments, states)
        return Iris.Internal._Insert(plotLinesName, arguments, states)
    end

    local plotHistogramName = "PlotHistogram"

    Iris.PlotHistogram = function(arguments, states)
        return Iris.Internal._Insert(plotHistogramName, arguments, states)
    end

    local tableName = "Table"

    Iris.Table = function(arguments, states)
        return Iris.Internal._Insert(tableName, arguments, states)
    end
    Iris.NextColumn = function()
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.NextColumn() can only called when directly within a table.")

        if ParentWidget._columnIndex == ParentWidget.arguments.NumColumns then
            ParentWidget._columnIndex = 1
            ParentWidget._rowIndex += 1
        else
            ParentWidget._columnIndex += 1
        end

        return ParentWidget._columnIndex
    end
    Iris.NextRow = function()
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.NextRow() can only called when directly within a table.")
        ParentWidget._columnIndex = 1
        ParentWidget._rowIndex += 1

        return ParentWidget._rowIndex
    end
    Iris.SetColumnIndex = function(columnIndex: number)
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.SetColumnIndex() can only called when directly within a table.")
        assert(
            columnIndex >= 1 and columnIndex <= ParentWidget.arguments.NumColumns,
            `The index must be between 1 and {ParentWidget.arguments.NumColumns}, inclusive.`
        )
        ParentWidget._columnIndex = columnIndex
    end
    Iris.SetRowIndex = function(rowIndex: number)
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.SetRowIndex() can only called when directly within a table.")
        assert(rowIndex >= 1, "The index must be greater or equal to 1.")
        ParentWidget._rowIndex = rowIndex
    end
    Iris.NextHeaderColumn = function()
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.NextHeaderColumn() can only called when directly within a table.")
        ParentWidget._rowIndex = 0
        ParentWidget._columnIndex = ParentWidget._columnIndex % ParentWidget.arguments.NumColumns + 1

        return ParentWidget._columnIndex
    end
    Iris.SetHeaderColumnIndex = function(columnIndex: number)
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.SetHeaderColumnIndex() can only called when directly within a table.")
        assert(
            columnIndex >= 1 and columnIndex <= ParentWidget.arguments.NumColumns,
            `The index must be between 1 and {ParentWidget.arguments.NumColumns}, inclusive.`
        )
        ParentWidget._rowIndex = 0
        ParentWidget._columnIndex = columnIndex
    end
    Iris.SetColumnWidth = function(p5: number, p6: number)
        local ParentWidget = Iris.Internal._GetParentWidget()

        assert(ParentWidget ~= nil, "Iris.SetColumnWidth() can only called when directly within a table.")
        assert(
            p5 >= 1 and p5 <= ParentWidget.arguments.NumColumns,
            `The index must be between 1 and {ParentWidget.arguments.NumColumns}, inclusive.`
        )

        local v1 = ParentWidget.state.widths.value[p5]

        ParentWidget.state.widths.value[p5] = p6
        ParentWidget.state.widths:set(ParentWidget.state.widths.value, p6 ~= v1)
    end
end
