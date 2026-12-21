require(script.Parent.Types)

return function(Iris)
    local v1 = Iris.State(true)
    local v2 = Iris.State(false)
    local v3 = Iris.State(false)
    local v4 = Iris.State(false)
    local v5 = Iris.State(false)
    local v6 = Iris.State(false)
    local v7 = Iris.State(false)
    local v8 = Iris.State(false)
    local v9 = Iris.State(Color3.fromRGB(115, 140, 152))
    local v10 = Iris.State(0)

    table.insert(Iris.Internal._initFunctions, function()
        local Frame = Instance.new("Frame")

        Frame.Name = "Background"
        Frame.Size = UDim2.fromScale(1, 1)
        Frame.BackgroundColor3 = v9.value
        Frame.BackgroundTransparency = v10.value

        local UseScreenGUIs = Iris._config.UseScreenGUIs
        local ScreenGui

        if UseScreenGUIs then
            ScreenGui = Instance.new("ScreenGui")
            ScreenGui.Name = "Iris_Background"
            ScreenGui.IgnoreGuiInset = true
            ScreenGui.DisplayOrder = Iris._config.DisplayOrderOffset - 1
            ScreenGui.ScreenInsets = Enum.ScreenInsets.None
            ScreenGui.Enabled = true
            Frame.Parent = ScreenGui
        else
            Frame.ZIndex = Iris._config.DisplayOrderOffset - 1
            ScreenGui = Frame
        end

        v9:onChange(function(backgroundColor3: Color3)
            Frame.BackgroundColor3 = backgroundColor3
        end)
        v10:onChange(function(backgroundTransparency: number)
            Frame.BackgroundTransparency = backgroundTransparency
        end)
        v8:onChange(function(p1: boolean)
            if p1 then
                ScreenGui.Parent = Iris.Internal.parentInstance
            else
                ScreenGui.Parent = nil
            end
        end)
    end)

    local function helpMarker(p2: string)
        Iris.PushConfig({
            TextColor = Iris._config.TextDisabledColor
        })

        local v11 = Iris.Text({ "(?)" })

        Iris.PopConfig()
        Iris.PushConfig({
            ContentWidth = UDim.new(0, 350)
        })

        if v11.hovered() then
            Iris.Tooltip({ p2 })
        end

        Iris.PopConfig()
    end

    local function textAndHelpMarker(p3: string, p4: string)
        Iris.SameLine()
        Iris.Text({ p3 })
        helpMarker(p4)
        Iris.End()
    end

    local t1 = {
        Basic = function()
            Iris.Tree({ "Basic" })
            Iris.SeparatorText({ "Basic" })

            local index = Iris.State(1)

            Iris.Button({ "Button" })
            Iris.SmallButton({ "SmallButton" })
            Iris.Text({ "Text" })
            Iris.TextWrapped({ string.rep("Text Wrapped ", 5) })
            Iris.TextColored({ "Colored Text", Color3.fromRGB(255, 128, 0) })
            Iris.Text({
                "Rich Text: <b>bold text</b> <i>italic text</i> <u>underline text</u> <s>strikethrough text</s> <font color= \"rgb(240, 40, 10)\">red text</font> <font size=\"32\">bigger text</font>",
                true,
                nil,
                true
            })
            Iris.SameLine()
            Iris.RadioButton({ "Index '1'", 1 }, {
                index = index
            })
            Iris.RadioButton({ "Index 'two'", "two" }, {
                index = index
            })

            if Iris.RadioButton({ "Index 'false'", false }, {
                index = index
            }).active() == false and Iris.SmallButton({ "Select last" }).clicked() then
                index:set(false)
            end

            Iris.End()
            Iris.Text({ "The Index is: " .. tostring(index.value) })
            Iris.SeparatorText({ "Inputs" })
            Iris.InputNum({})
            Iris.DragNum({})
            Iris.SliderNum({})
            Iris.End()
        end,
        Image = function()
            Iris.Tree({ "Image" })
            Iris.SeparatorText({ "Image Controls" })

            local index = Iris.State("rbxasset://textures/ui/common/robux.png")
            local number = Iris.State(UDim2.fromOffset(100, 100))
            local v12 = Iris.State(Rect.new(0, 0, 0, 0))
            local v13 = Iris.State(Enum.ScaleType.Stretch)
            local isChecked = Iris.State(false)
            local v14 = Iris.ComputedState(isChecked, function(p5)
                return p5 and Enum.ResamplerMode.Pixelated or Enum.ResamplerMode.Default
            end)
            local color = Iris.State(Iris._config.ImageColor)
            local transparency = Iris.State(Iris._config.ImageTransparency)

            Iris.InputColor4({ "Image Tint" }, {
                color = color,
                transparency = transparency
            })
            Iris.Combo({ "Asset" }, {
                index = index
            })
            Iris.Selectable({ "Robux Small", "rbxasset://textures/ui/common/robux.png" }, {
                index = index
            })
            Iris.Selectable({ "Robux Large", "rbxasset://textures//ui/common/robux@3x.png" }, {
                index = index
            })
            Iris.Selectable({ "Loading Texture", "rbxasset://textures//loading/darkLoadingTexture.png" }, {
                index = index
            })
            Iris.Selectable({ "Hue-Saturation Gradient", "rbxasset://textures//TagEditor/huesatgradient.png" }, {
                index = index
            })
            Iris.Selectable({ "famfamfam.png (WHY?)", "rbxasset://textures//TagEditor/famfamfam.png" }, {
                index = index
            })
            Iris.End()
            Iris.SliderUDim2({ "Image Size", nil, nil, UDim2.new(1, 240, 1, 240) }, {
                number = number
            })
            Iris.SliderRect({ "Image Rect", nil, nil, Rect.new(256, 256, 256, 256) }, {
                number = v12
            })
            Iris.Combo({ "Scale Type" }, {
                index = v13
            })
            Iris.Selectable({ "Stretch", Enum.ScaleType.Stretch }, {
                index = v13
            })
            Iris.Selectable({ "Fit", Enum.ScaleType.Fit }, {
                index = v13
            })
            Iris.Selectable({ "Crop", Enum.ScaleType.Crop }, {
                index = v13
            })
            Iris.End()
            Iris.Checkbox({ "Pixelated" }, {
                isChecked = isChecked
            })
            Iris.PushConfig({
                ImageColor = color:get(),
                ImageTransparency = transparency:get()
            })
            Iris.Image({ index:get(), number:get(), v12:get(), v13:get(), v14:get() })
            Iris.PopConfig()
            Iris.SeparatorText({ "Tile" })

            local v15 = Iris.State(UDim2.fromScale(0.5, 0.5))

            Iris.SliderUDim2({ "Tile Size", nil, nil, UDim2.new(1, 240, 1, 240) }, {
                number = v15
            })
            Iris.PushConfig({
                ImageColor = color:get(),
                ImageTransparency = transparency:get()
            })
            Iris.Image({ "rbxasset://textures/grid2.png", number:get(), nil, Enum.ScaleType.Tile, v14:get(), v15:get() })
            Iris.PopConfig()
            Iris.SeparatorText({ "Slice" })

            local v16 = Iris.State(1)

            Iris.SliderNum({ "Image Slice Scale", 0.1, 0.1, 5 }, {
                number = v16
            })
            Iris.PushConfig({
                ImageColor = color:get(),
                ImageTransparency = transparency:get()
            })
            Iris.Image({
                "rbxasset://textures/ui/chatBubble_blue_notify_bkg.png",
                number:get(),
                nil,
                Enum.ScaleType.Slice,
                v14:get(),
                nil,
                Rect.new(12, 12, 56, 56),
                1
            }, v16:get())
            Iris.PopConfig()
            Iris.SeparatorText({ "Image Button" })

            local v17 = Iris.State(0)

            Iris.SameLine()
            Iris.PushConfig({
                ImageColor = color:get(),
                ImageTransparency = transparency:get()
            })

            if Iris.ImageButton({ "rbxasset://textures/AvatarCompatibilityPreviewer/add.png", UDim2.fromOffset(20, 20) }).clicked() then
                v17:set(v17.value + 1)
            end

            Iris.PopConfig()
            Iris.Text({ `Click count: {v17.value}` })
            Iris.End()
            Iris.End()
        end,
        Selectable = function()
            Iris.Tree({ "Selectable" })

            local index = Iris.State(2)

            Iris.Selectable({ "Selectable #1", 1 }, {
                index = index
            })
            Iris.Selectable({ "Selectable #2", 2 }, {
                index = index
            })

            if Iris.Selectable({ "Double click Selectable", 3, true }, {
                index = index
            }).doubleClicked() then
                index:set(3)
            end

            Iris.Selectable({ "Impossible to select", 4, true }, {
                index = index
            })

            if Iris.Button({ "Select last" }).clicked() then
                index:set(4)
            end

            Iris.Selectable({ "Independent Selectable" })
            Iris.End()
        end,
        Combo = function()
            Iris.Tree({ "Combo" })
            Iris.PushConfig({
                ContentWidth = UDim.new(1, -200)
            })

            local index = Iris.State("No Selection")

            Iris.SameLine()

            local v18 = Iris.Checkbox({ "No Preview" })
            local v19 = Iris.Checkbox({ "No Button" })

            if v18.checked() and v19.isChecked.value == true then
                v19.isChecked:set(false)
            end

            if v19.checked() and v18.isChecked.value == true then
                v18.isChecked:set(false)
            end

            Iris.End()
            Iris.Combo({ "Basic Usage", v19.isChecked:get(), v18.isChecked:get() }, {
                index = index
            })
            Iris.Selectable({ "Select 1", "One" }, {
                index = index
            })
            Iris.Selectable({ "Select 2", "Two" }, {
                index = index
            })
            Iris.Selectable({ "Select 3", "Three" }, {
                index = index
            })
            Iris.End()
            Iris.ComboArray({ "Using ComboArray" }, {
                index = "No Selection"
            }, { "Red", "Green", "Blue" })

            local t3 = {}

            for i = 1, 50 do
                table.insert(t3, (tostring(i)))
            end

            Iris.ComboArray({ "Height Test" }, {
                index = "1"
            }, t3)

            local v20 = Iris.State("7 AM")

            Iris.Combo({ "Combo with Inner widgets" }, {
                index = v20
            })
            Iris.Tree({ "Morning Shifts" })
            Iris.Selectable({ "Shift at 7 AM", "7 AM" }, {
                index = v20
            })
            Iris.Selectable({ "Shift at 11 AM", "11 AM" }, {
                index = v20
            })
            Iris.Selectable({ "Shift at 3 PM", "3 PM" }, {
                index = v20
            })
            Iris.End()
            Iris.Tree({ "Night Shifts" })
            Iris.Selectable({ "Shift at 6 PM", "6 PM" }, {
                index = v20
            })
            Iris.Selectable({ "Shift at 9 PM", "9 PM" }, {
                index = v20
            })
            Iris.End()
            Iris.End()

            local v21 = Iris.ComboEnum({ "Using ComboEnum" }, {
                index = Enum.UserInputState.Begin
            }, Enum.UserInputState)

            Iris.Text({ "Selected: " .. v21.index:get().Name })
            Iris.PopConfig()
            Iris.End()
        end,
        Tree = function()
            Iris.Tree({ "Trees" })
            Iris.Tree({ "Tree using SpanAvailWidth", true })
            helpMarker("SpanAvailWidth determines if the Tree is selectable from its entire with, or only the text area")
            Iris.End()

            local v22 = Iris.Tree({ "Tree with Children" })

            Iris.Text({ "Im inside the first tree!" })
            Iris.Button({ "Im a button inside the first tree!" })
            Iris.Tree({ "Im a tree inside the first tree!" })
            Iris.Text({ "I am the innermost text!" })
            Iris.End()
            Iris.End()
            Iris.Checkbox({ "Toggle above tree" }, {
                isChecked = v22.state.isUncollapsed
            })
            Iris.End()
        end,
        CollapsingHeader = function()
            Iris.Tree({ "Collapsing Headers" })
            Iris.CollapsingHeader({ "A header" })
            Iris.Text({ "This is under the first header!" })
            Iris.End()

            local isUncollapsed = Iris.State(false)

            Iris.CollapsingHeader({ "Another header" }, {
                isUncollapsed = isUncollapsed
            })

            if Iris.Button({ "Shhh... secret button!" }).clicked() then
                isUncollapsed:set(true)
            end

            Iris.End()
            Iris.End()
        end,
        Group = function()
            Iris.Tree({ "Groups" })
            Iris.SameLine()
            Iris.Group()
            Iris.Text({ "I am in group A" })
            Iris.Button({ "Im also in A" })
            Iris.End()
            Iris.Separator()
            Iris.Group()
            Iris.Text({ "I am in group B" })
            Iris.Button({ "Im also in B" })
            Iris.Button({ "Also group B" })
            Iris.End()
            Iris.End()
            Iris.End()
        end,
        Tab = function()
            Iris.Tree({ "Tabs" })
            Iris.Tree({ "Simple" })
            Iris.TabBar()
            Iris.Tab({ "Apples" })
            Iris.Text({ "Who loves apples?" })
            Iris.End()
            Iris.Tab({ "Broccoli" })
            Iris.Text({ "And what about broccoli?" })
            Iris.End()
            Iris.Tab({ "Carrots" })
            Iris.Text({ "But carrots are the best." })
            Iris.End()
            Iris.End()
            Iris.Separator()
            Iris.Text({ "Very important questions." })
            Iris.End()
            Iris.Tree({ "Closable" })

            local isOpened = Iris.State(true)
            local v23 = Iris.State(true)
            local v24 = Iris.State(true)

            Iris.TabBar()
            Iris.Tab({ "🍎", true }, {
                isOpened = isOpened
            })
            Iris.Text({ "Who loves apples?" })

            if Iris.Button({ "I don't like apples." }).clicked() then
                isOpened:set(false)
            end

            Iris.End()
            Iris.Tab({ "🥦", true }, {
                isOpened = v23
            })
            Iris.Text({ "And what about broccoli?" })

            if Iris.Button({ "Not for me." }).clicked() then
                v23:set(false)
            end

            Iris.End()
            Iris.Tab({ "🥕", true }, {
                isOpened = v24
            })
            Iris.Text({ "But carrots are the best." })

            if Iris.Button({ "I disagree with you." }).clicked() then
                v24:set(false)
            end

            Iris.End()
            Iris.End()
            Iris.Separator()

            if Iris.Button({ "Actually, let me reconsider it." }).clicked() then
                isOpened:set(true)
                v23:set(true)
                v24:set(true)
            end

            Iris.End()
            Iris.End()
        end,
        Indent = function()
            Iris.Tree({ "Indents" })
            Iris.Text({ "Not Indented" })
            Iris.Indent()
            Iris.Text({ "Indented" })
            Iris.Indent({ 7 })
            Iris.Text({ "Indented by 7 more pixels" })
            Iris.End()
            Iris.Indent({ -7 })
            Iris.Text({ "Indented by 7 less pixels" })
            Iris.End()
            Iris.End()
            Iris.End()
        end,
        Input = function()
            Iris.Tree({ "Input" })

            local isChecked = Iris.State(false)
            local v25 = Iris.State(false)
            local v26 = Iris.State(0)
            local v27 = Iris.State(100)
            local v28 = Iris.State(1)
            local v29 = Iris.State("%d")

            Iris.PushConfig({
                ContentWidth = UDim.new(1, -120)
            })

            local v30 = Iris.InputNum({
                [Iris.Args.InputNum.Text] = "Input Number",
                [Iris.Args.InputNum.NoButtons] = v25.value,
                [Iris.Args.InputNum.Min] = v26.value,
                [Iris.Args.InputNum.Max] = v27.value,
                [Iris.Args.InputNum.Increment] = v28.value,
                [Iris.Args.InputNum.Format] = { v29.value }
            })

            Iris.PopConfig()
            Iris.Text({ "The Value is: " .. v30.number.value })

            if Iris.Button({ "Randomize Number" }).clicked() then
                v30.number:set(math.random(1, 99))
            end

            local v31 = Iris.Checkbox({ "NoField" }, {
                isChecked = isChecked
            })
            local v32 = Iris.Checkbox({ "NoButtons" }, {
                isChecked = v25
            })

            if v31.checked() and v32.isChecked.value == true then
                v32.isChecked:set(false)
            end

            if v32.checked() and v31.isChecked.value == true then
                v31.isChecked:set(false)
            end

            Iris.PushConfig({
                ContentWidth = UDim.new(1, -120)
            })
            Iris.InputVector2({ "InputVector2" })
            Iris.InputVector3({ "InputVector3" })
            Iris.InputUDim({ "InputUDim" })
            Iris.InputUDim2({ "InputUDim2" })

            local v33 = Iris.State(false)
            local v34 = Iris.State(false)
            local color = Iris.State(Color3.new())
            local v35 = Iris.State(0)

            Iris.SliderNum({ "Transparency", 0.01, 0, 1 }, {
                number = v35
            })
            Iris.InputColor3({ "InputColor3", v33:get(), v34:get() }, {
                color = color
            })
            Iris.InputColor4({ "InputColor4", v33:get(), v34:get() }, {
                color = color,
                transparency = v35
            })
            Iris.SameLine()
            Iris.Text({ `#{color:get():ToHex()}` })
            Iris.Checkbox({ "Use Floats" }, {
                isChecked = v33
            })
            Iris.Checkbox({ "Use HSV" }, {
                isChecked = v34
            })
            Iris.End()
            Iris.PopConfig()
            Iris.Separator()
            Iris.SameLine()
            Iris.Text({ "Slider Numbers" })
            helpMarker("ctrl + click slider number widgets to input a number")
            Iris.End()
            Iris.PushConfig({
                ContentWidth = UDim.new(1, -120)
            })
            Iris.SliderNum({ "Slide Int", 1, 1, 8 })
            Iris.SliderNum({ "Slide Float", 0.01, 0, 100 })
            Iris.SliderNum({ "Small Numbers", 0.001, -2, 1, "%f radians" })
            Iris.SliderNum({ "Odd Ranges", 0.001, -3.141592653589793, 3.141592653589793, "%f radians" })
            Iris.SliderNum({ "Big Numbers", 10000, 100000, 10000000 })
            Iris.SliderNum({ "Few Numbers", 1, 0, 3 })
            Iris.PopConfig()
            Iris.Separator()
            Iris.SameLine()
            Iris.Text({ "Drag Numbers" })
            helpMarker("ctrl + click or double click drag number widgets to input a number, hold shift/alt while dragging to increase/decrease speed")
            Iris.End()
            Iris.PushConfig({
                ContentWidth = UDim.new(1, -120)
            })
            Iris.DragNum({ "Drag Int" })
            Iris.DragNum({ "Slide Float", 0.001, -10, 10 })
            Iris.DragNum({ "Percentage", 1, 0, 100, "%d %%" })
            Iris.PopConfig()
            Iris.End()
        end,
        InputText = function()
            Iris.Tree({ "Input Text" })

            local v36 = Iris.InputText({ "Input Text Test", "Input Text here" })

            Iris.Text({ "The text is: " .. v36.text.value })
            Iris.End()
        end,
        MultiInput = function()
            Iris.Tree({ "Multi-Component Input" })

            local number = Iris.State(Vector2.new())
            local v37 = Iris.State((Vector3.new()))
            local v38 = Iris.State(UDim.new())
            local v39 = Iris.State(UDim2.new())
            local color = Iris.State(Color3.new())
            local v40 = Iris.State(Rect.new(0, 0, 0, 0))

            Iris.SeparatorText({ "Input" })
            Iris.InputVector2({}, {
                number = number
            })
            Iris.InputVector3({}, {
                number = v37
            })
            Iris.InputUDim({}, {
                number = v38
            })
            Iris.InputUDim2({}, {
                number = v39
            })
            Iris.InputRect({}, {
                number = v40
            })
            Iris.SeparatorText({ "Drag" })
            Iris.DragVector2({}, {
                number = number
            })
            Iris.DragVector3({}, {
                number = v37
            })
            Iris.DragUDim({}, {
                number = v38
            })
            Iris.DragUDim2({}, {
                number = v39
            })
            Iris.DragRect({}, {
                number = v40
            })
            Iris.SeparatorText({ "Slider" })
            Iris.SliderVector2({}, {
                number = number
            })
            Iris.SliderVector3({}, {
                number = v37
            })
            Iris.SliderUDim({}, {
                number = v38
            })
            Iris.SliderUDim2({}, {
                number = v39
            })
            Iris.SliderRect({}, {
                number = v40
            })
            Iris.SeparatorText({ "Color" })
            Iris.InputColor3({}, {
                color = color
            })
            Iris.InputColor4({}, {
                color = color
            })
            Iris.End()
        end,
        Tooltip = function()
            Iris.PushConfig({
                ContentWidth = UDim.new(0, 250)
            })
            Iris.Tree({ "Tooltip" })

            if Iris.Text({ "Hover over me to reveal a tooltip" }).hovered() then
                Iris.Tooltip({ "I am some helpful tooltip text" })
            end

            local v41 = Iris.State("Hello ")
            local number = Iris.State(1)

            if Iris.InputNum({ "# of repeat", 1, 1, 50 }, {
                number = number
            }).numberChanged() then
                v41:set(string.rep("Hello ", number:get()))
            end

            if Iris.Checkbox({ "Show dynamic text tooltip" }).state.isChecked.value then
                Iris.Tooltip({ v41:get() })
            end

            Iris.End()
            Iris.PopConfig()
        end,
        Plotting = function()
            Iris.Tree({ "Plotting" })
            Iris.SeparatorText({ "Progress" })

            local v42 = os.clock() * 15
            local progress = Iris.State(0)
            local v43 = math.clamp(math.abs(v42 % 100 - 50) - 7.5, 0, 35) / 35

            progress:set(v43)
            Iris.ProgressBar({ "Progress Bar" }, {
                progress = progress
            })
            Iris.ProgressBar({ "Progress Bar", `{math.floor(progress:get() * 1753)}/1753` }, {
                progress = progress
            })
            Iris.SeparatorText({ "Graphs" })

            local values = Iris.State({ 0.5, 0.8, 0.2, 0.9, 0.1, 0.6, 0.4, 0.7, 0.3, 0 })

            Iris.PlotHistogram({ "Histogram", 100, 0, 1, "random" }, {
                values = values
            })
            Iris.PlotLines({ "Lines", 100, 0, 1, "random" }, {
                values = values
            })

            local Cos = Iris.State("Cos")
            local number = Iris.State(37)
            local v44 = Iris.State(0)
            local v45 = Iris.State({})
            local v46 = Iris.State(0)
            local v47 = Iris.Checkbox({ "Animate" })
            local v48 = Iris.ComboArray({ "Plotting Function" }, {
                index = Cos
            }, { "Sin", "Cos", "Tan", "Saw" })
            local v49 = Iris.SliderNum({ "Samples", 1, 1, 145, "%d samples" }, {
                number = number
            })

            if Iris.SliderNum({ "Baseline", 0.1, -1, 1 }, {
                number = v44
            }).numberChanged() then
                v45:set(v45.value, true)
            end

            if v47.state.isChecked.value or v48.closed() or v49.numberChanged() or #v45.value == 0 then
                if v47.state.isChecked.value then
                    v46:set(v46.value + Iris.Internal._deltaTime)
                end

                local v50 = math.floor(v46.value * 30) - 1
                local value = Cos.value
                local value2 = v45.value

                table.clear(value2)

                for i = 1, number.value do
                    if value == "Sin" then
                        v45.value[i] = math.sin((math.rad((i + v50) * 5)))
                    elseif value == "Cos" then
                        v45.value[i] = math.cos((math.rad((i + v50) * 5)))
                    elseif value == "Tan" then
                        v45.value[i] = math.tan((math.rad((i + v50) * 5)))
                    elseif value == "Saw" then
                        v45.value[i] = if i % 2 == v50 % 2 then 1 else -1
                    end
                end

                v45:set(v45.value, true)
            end

            Iris.PlotHistogram({ "Histogram", 100, -1, 1, "", v44:get() }, {
                values = v45
            })
            Iris.PlotLines({ "Lines", 100, -1, 1 }, {
                values = v45
            })
            Iris.End()
        end
    }
    local t2 = {
        "Basic",
        "Image",
        "Selectable",
        "Combo",
        "Tree",
        "CollapsingHeader",
        "Group",
        "Tab",
        "Indent",
        "Input",
        "MultiInput",
        "InputText",
        "Tooltip",
        "Plotting"
    }

    local function recursiveTree()
        if Iris.Tree({ "Recursive Tree" }).state.isUncollapsed.value then
            recursiveTree()
        end

        Iris.End()
    end

    local function recursiveWindow(isOpened)
        Iris.Window({ "Recursive Window" }, {
            size = Iris.State(Vector2.new(175, 100)),
            isOpened = isOpened
        })

        local v51 = Iris.Checkbox({ "Recurse Again" })

        Iris.End()

        if v51.isChecked.value then
            recursiveWindow(v51.isChecked)
        end
    end

    local function runtimeInfo()
        local v52 = Iris.Window({ "Runtime Info" }, {
            isOpened = v3
        })
        local _lastVDOM = Iris.Internal._lastVDOM
        local _states = Iris.Internal._states
        local number = Iris.State(3)
        local v53 = Iris.State(0)
        local v54 = Iris.State(os.clock())

        Iris.SameLine()
        Iris.InputNum({
            [Iris.Args.InputNum.Text] = "",
            [Iris.Args.InputNum.Format] = "%d Seconds",
            [Iris.Args.InputNum.Max] = 10
        }, {
            number = number
        })

        if Iris.Button({ "Disable" }).clicked() then
            Iris.Disabled = true
            task.delay(number:get(), function()
                Iris.Disabled = false
            end)
        end

        Iris.End()

        local now = os.clock()
        local dt = now - v54.value

        v53.value = v53.value + (dt - v53.value) * 0.2
        v54.value = now
        Iris.Text({ string.format("Average %.3f ms/frame (%.1f FPS)", v53.value * 1000, 1 / v53.value) })
        Iris.Text({
            string.format(
                "Window Position: (%d, %d), Window Size: (%d, %d)",
                v52.position.value.X,
                v52.position.value.Y,
                v52.size.value.X,
                v52.size.value.Y
            )
        })
        Iris.SameLine()
        Iris.Text({ "Enter an ID to learn more about it." })
        helpMarker("every widget and state has an ID which Iris tracks to remember which widget is which. below lists all widgets and states, with their respective IDs")
        Iris.End()
        Iris.PushConfig({
            ItemWidth = UDim.new(1, -150)
        })

        local value = Iris.InputText({ "ID field" }, {
            text = Iris.State(v52.ID)
        }).state.text.value

        Iris.PopConfig()
        Iris.Indent()

        local v55 = _lastVDOM[value]
        local state = _states[value]

        if v55 then
            Iris.Table({ 1 })
            Iris.Text({ string.format("The ID, \"%s\", is a widget", value) })
            Iris.NextRow()
            Iris.Text({ string.format("Widget is type: %s", v55.type) })
            Iris.NextRow()
            Iris.Tree({ "Widget has Args:" }, {
                isUncollapsed = Iris.State(true)
            })

            for key, argument in v55.arguments do
                Iris.Text({ key .. " - " .. tostring(argument) })
            end

            Iris.End()
            Iris.NextRow()

            if v55.state then
                Iris.Tree({ "Widget has State:" }, {
                    isUncollapsed = Iris.State(true)
                })

                for key, value in v55.state do
                    Iris.Text({ key .. " - " .. tostring(value.value) })
                end

                Iris.End()
            end

            Iris.End()
        elseif state then
            Iris.Table({ 1 })
            Iris.Text({ string.format("The ID, \"%s\", is a state", value) })
            Iris.NextRow()
            Iris.Text({ string.format("Value is type: %s, Value = %s", typeof(state.value), (tostring(state.value))) })
            Iris.NextRow()
            Iris.Tree({ "state has connected widgets:" }, {
                isUncollapsed = Iris.State(true)
            })

            for key, connectedWidget in state.ConnectedWidgets do
                Iris.Text({ key .. " - " .. connectedWidget.type })
            end

            Iris.End()
            Iris.NextRow()
            Iris.Text({ string.format("state has: %d connected functions", #state.ConnectedFunctions) })
            Iris.End()
        else
            Iris.Text({ string.format("The ID, \"%s\", is not a state or widget", value) })
        end

        Iris.End()

        if Iris.Tree({ "Widgets" }).state.isUncollapsed.value then
            local n1 = 0
            local v56 = ""

            for _, value in _lastVDOM do
                n1 += 1
                v56 ..= "\n" .. value.ID .. " - " .. value.type
            end

            Iris.Text({ "Number of Widgets: " .. n1 })
            Iris.Text({ v56 })
        end

        Iris.End()

        if Iris.Tree({ "States" }).state.isUncollapsed.value then
            local n2 = 0
            local v57 = ""

            for key, state in _states do
                n2 += 1
                v57 ..= "\n" .. key .. " - " .. tostring(state.value)
            end

            Iris.Text({ "Number of States: " .. n2 })
            Iris.Text({ v57 })
        end

        Iris.End()
        Iris.End()
    end

    local function debugPanel()
        Iris.Window({ "Debug Panel" }, {
            isOpened = v7
        })
        Iris.CollapsingHeader({ "Widgets" })
        Iris.SeparatorText({ "GuiService" })
        Iris.Text({ `GuiOffset: {Iris.Internal._utility.GuiOffset}` })
        Iris.Text({ `MouseOffset: {Iris.Internal._utility.MouseOffset}` })
        Iris.SeparatorText({ "UserInputService" })
        Iris.Text({ `MousePosition: {Iris.Internal._utility.UserInputService:GetMouseLocation()}` })
        Iris.Text({ `MouseLocation: {Iris.Internal._utility.getMouseLocation()}` })
        Iris.Text({ `Left Control: {Iris.Internal._utility.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)}` })
        Iris.Text({ `Right Control: {Iris.Internal._utility.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)}` })
        Iris.End()
        Iris.End()
    end

    local function recursiveMenu()
        if Iris.Menu({ "Recursive" }).state.isOpened.value then
            Iris.MenuItem({ "New", Enum.KeyCode.N, Enum.ModifierKey.Ctrl })
            Iris.MenuItem({ "Open", Enum.KeyCode.O, Enum.ModifierKey.Ctrl })
            Iris.MenuItem({ "Save", Enum.KeyCode.S, Enum.ModifierKey.Ctrl })
            Iris.Separator()
            Iris.MenuToggle({ "Autosave" })
            Iris.MenuToggle({ "Checked" })
            Iris.Separator()
            Iris.Menu({ "Options" })
            Iris.MenuItem({ "Red" })
            Iris.MenuItem({ "Yellow" })
            Iris.MenuItem({ "Green" })
            Iris.MenuItem({ "Blue" })
            Iris.Separator()
            recursiveMenu()
            Iris.End()
        end

        Iris.End()
    end

    local function mainMenuBar()
        Iris.MenuBar()
        Iris.Menu({ "File" })
        Iris.MenuItem({ "New", Enum.KeyCode.N, Enum.ModifierKey.Ctrl })
        Iris.MenuItem({ "Open", Enum.KeyCode.O, Enum.ModifierKey.Ctrl })
        Iris.MenuItem({ "Save", Enum.KeyCode.S, Enum.ModifierKey.Ctrl })
        recursiveMenu()

        if Iris.MenuItem({ "Quit", Enum.KeyCode.Q, Enum.ModifierKey.Alt }).clicked() then
            v1:set(false)
        end

        Iris.End()
        Iris.Menu({ "Examples" })
        Iris.MenuToggle({ "Recursive Window" }, {
            isChecked = v2
        })
        Iris.MenuToggle({ "Windowless" }, {
            isChecked = v5
        })
        Iris.MenuToggle({ "Main Menu Bar" }, {
            isChecked = v6
        })
        Iris.End()
        Iris.Menu({ "Tools" })
        Iris.MenuToggle({ "Runtime Info" }, {
            isChecked = v3
        })
        Iris.MenuToggle({ "Style Editor" }, {
            isChecked = v4
        })
        Iris.MenuToggle({ "Debug Panel" }, {
            isChecked = v7
        })
        Iris.End()
        Iris.End()
    end

    local function mainMenuBarExample()
        mainMenuBar()
    end

    local function v58()
        local t4 = {
            {
                "Sizing",
                function()
                    local v60 = Iris.State({})

                    Iris.SameLine()

                    if Iris.Button({ "Update" }).clicked() then
                        Iris.UpdateGlobalConfig(v60.value)
                        v60:set({})
                    end

                    helpMarker("Update the global config with these changes.")
                    Iris.End()

                    local function SliderInput(p6: string, p7: table)
                        local v62 = Iris[p6](p7, {
                            number = Iris.WeakState(Iris._config[p7[1]])
                        })

                        if v62.numberChanged() then
                            v60.value[p7[1]] = v62.number:get()
                        end
                    end

                    local function BooleanInput(p8: table)
                        local v63 = Iris.Checkbox(p8, {
                            isChecked = Iris.WeakState(Iris._config[p8[1]])
                        })

                        if v63.checked() or v63.unchecked() then
                            v60.value[p8[1]] = v63.isChecked:get()
                        end
                    end

                    Iris.SeparatorText({ "Main" })
                    SliderInput("SliderVector2", { "WindowPadding", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "WindowResizePadding", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "FramePadding", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "ItemSpacing", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "ItemInnerSpacing", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "CellPadding", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderNum", { "IndentSpacing", 1, 0, 36 })
                    SliderInput("SliderNum", { "ScrollbarSize", 1, 0, 20 })
                    SliderInput("SliderNum", { "GrabMinSize", 1, 0, 20 })
                    Iris.SeparatorText({ "Borders & Rounding" })
                    SliderInput("SliderNum", { "FrameBorderSize", 0.1, 0, 1 })
                    SliderInput("SliderNum", { "WindowBorderSize", 0.1, 0, 1 })
                    SliderInput("SliderNum", { "PopupBorderSize", 0.1, 0, 1 })
                    SliderInput("SliderNum", { "SeparatorTextBorderSize", 1, 0, 20 })
                    SliderInput("SliderNum", { "FrameRounding", 1, 0, 12 })
                    SliderInput("SliderNum", { "GrabRounding", 1, 0, 12 })
                    SliderInput("SliderNum", { "PopupRounding", 1, 0, 12 })
                    Iris.SeparatorText({ "Widgets" })
                    SliderInput("SliderVector2", { "DisplaySafeAreaPadding", nil, Vector2.zero, Vector2.new(20, 20) })
                    SliderInput("SliderVector2", { "SeparatorTextPadding", nil, Vector2.zero, Vector2.new(36, 36) })
                    SliderInput("SliderUDim", { "ItemWidth", nil, UDim.new(), UDim.new(1, 200) })
                    SliderInput("SliderUDim", { "ContentWidth", nil, UDim.new(), UDim.new(1, 200) })
                    SliderInput("SliderNum", { "ImageBorderSize", 1, 0, 12 })

                    local v61 = Iris.ComboEnum({ "WindowTitleAlign" }, {
                        index = Iris.WeakState(Iris._config.WindowTitleAlign)
                    }, Enum.LeftRight)

                    if v61.closed() then
                        v60.value.WindowTitleAlign = v61.index:get()
                    end

                    BooleanInput({ "RichText" })
                    BooleanInput({ "TextWrapped" })
                    Iris.SeparatorText({ "Config" })
                    BooleanInput({ "UseScreenGUIs" })
                    SliderInput("DragNum", { "DisplayOrderOffset", 1, 0 })
                    SliderInput("DragNum", { "ZIndexOffset", 1, 0 })
                    SliderInput("SliderNum", { "MouseDoubleClickTime", 0.1, 0, 5 })
                    SliderInput("SliderNum", { "MouseDoubleClickMaxDist", 0.1, 0, 20 })
                end
            },
            {
                "Colors",
                function()
                    local v64 = Iris.State({})

                    Iris.SameLine()

                    if Iris.Button({ "Update" }).clicked() then
                        Iris.UpdateGlobalConfig(v64.value)
                        v64:set({})
                    end

                    helpMarker("Update the global config with these changes.")
                    Iris.End()

                    for _, v65 in {
                        "Text",
                        "TextDisabled",
                        "WindowBg",
                        "PopupBg",
                        "Border",
                        "BorderActive",
                        "ScrollbarGrab",
                        "TitleBg",
                        "TitleBgActive",
                        "TitleBgCollapsed",
                        "MenubarBg",
                        "FrameBg",
                        "FrameBgHovered",
                        "FrameBgActive",
                        "Button",
                        "ButtonHovered",
                        "ButtonActive",
                        "Image",
                        "SliderGrab",
                        "SliderGrabActive",
                        "Header",
                        "HeaderHovered",
                        "HeaderActive",
                        "SelectionImageObject",
                        "SelectionImageObjectBorder",
                        "TableBorderStrong",
                        "TableBorderLight",
                        "TableRowBg",
                        "TableRowBgAlt",
                        "NavWindowingHighlight",
                        "NavWindowingDimBg",
                        "Separator",
                        "CheckMark"
                    } do
                        local v66 = Iris.InputColor4({ v65 }, {
                            color = Iris.WeakState(Iris._config[v65 .. "Color"]),
                            transparency = Iris.WeakState(Iris._config[v65 .. "Transparency"])
                        })

                        if v66.numberChanged() then
                            v64.value[v65 .. "Color"] = v66.color:get()
                            v64.value[v65 .. "Transparency"] = v66.transparency:get()
                        end
                    end
                end
            },
            {
                "Fonts",
                function()
                    local v67 = Iris.State({})

                    Iris.SameLine()

                    if Iris.Button({ "Update" }).clicked() then
                        Iris.UpdateGlobalConfig(v67.value)
                        v67:set({})
                    end

                    helpMarker("Update the global config with these changes.")
                    Iris.End()

                    local t5 = {
                        ["Code (default)"] = Font.fromEnum(Enum.Font.Code),
                        ["Ubuntu (template)"] = Font.fromEnum(Enum.Font.Ubuntu),
                        Arial = Font.fromEnum(Enum.Font.Arial),
                        Highway = Font.fromEnum(Enum.Font.Highway),
                        Roboto = Font.fromEnum(Enum.Font.Roboto),
                        ["Roboto Mono"] = Font.fromEnum(Enum.Font.RobotoMono),
                        ["Noto Sans"] = Font.new("rbxassetid://12187370747"),
                        ["Builder Sans"] = Font.fromEnum(Enum.Font.BuilderSans),
                        ["Builder Mono"] = Font.new("rbxassetid://16658246179"),
                        Sono = Font.new("rbxassetid://12187374537")
                    }

                    Iris.Text({
                        `Current Font: {Iris._config.TextFont.Family} Weight: {Iris._config.TextFont.Weight} Style: {Iris._config.TextFont.Style}`
                    })
                    Iris.SeparatorText({ "Size" })

                    local v68 = Iris.SliderNum({ "Font Size", 1, 4, 20 }, {
                        number = Iris.WeakState(Iris._config.TextSize)
                    })

                    if v68.numberChanged() then
                        v67.value.TextSize = v68.state.number:get()
                    end

                    Iris.SeparatorText({ "Properties" })

                    local index = Iris.WeakState(Iris._config.TextFont.Family)
                    local v69 = Iris.ComboEnum({ "Font Weight" }, {
                        index = Iris.WeakState(Iris._config.TextFont.Weight)
                    }, Enum.FontWeight)
                    local v70 = Iris.ComboEnum({ "Font Style" }, {
                        index = Iris.WeakState(Iris._config.TextFont.Style)
                    }, Enum.FontStyle)

                    Iris.SeparatorText({ "Fonts" })

                    for key, value in t5 do
                        local textFont = Font.new(value.Family, v69.state.index.value, v70.state.index.value)

                        Iris.SameLine()
                        Iris.PushConfig({
                            TextFont = textFont
                        })

                        if Iris.Selectable({
                            `{key} | \"The quick brown fox jumps over the lazy dog.\"`,
                            textFont.Family
                        }, {
                            index = index
                        }).selected() then
                            v67.value.TextFont = textFont
                        end

                        Iris.PopConfig()
                        Iris.End()
                    end
                end
            }
        }

        Iris.Window({ "Style Editor" }, {
            isOpened = v4
        })
        Iris.Text({ "Customize the look of Iris in realtime." })

        local index = Iris.State("Dark Theme")

        if Iris.ComboArray({ "Theme" }, {
            index = index
        }, { "Dark Theme", "Light Theme" }).closed() then
            if index.value == "Dark Theme" then
                Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
            elseif index.value == "Light Theme" then
                Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorLight)
            end
        end

        local v59 = Iris.State("Classic Size")

        if Iris.ComboArray({ "Size" }, {
            index = v59
        }, { "Classic Size", "Larger Size" }).closed() then
            if v59.value == "Classic Size" then
                Iris.UpdateGlobalConfig(Iris.TemplateConfig.sizeDefault)
            elseif v59.value == "Larger Size" then
                Iris.UpdateGlobalConfig(Iris.TemplateConfig.sizeClear)
            end
        end

        Iris.SameLine()

        if Iris.Button({ "Revert" }).clicked() then
            Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
            Iris.UpdateGlobalConfig(Iris.TemplateConfig.sizeDefault)
            index:set("Dark Theme")
            v59:set("Classic Size")
        end

        helpMarker("Reset Iris to the default theme and size.")
        Iris.End()
        Iris.TabBar()

        for i, value in ipairs(t4) do
            Iris.Tab({ value[1] })
            t4[i][2]()
            Iris.End()
        end

        Iris.End()
        Iris.Separator()
        Iris.End()
    end

    local function widgetEventInteractivity()
        Iris.CollapsingHeader({ "Widget Event Interactivity" })

        local v71 = Iris.State(0)

        if Iris.Button({ "Click to increase Number" }).clicked() then
            v71:set(v71:get() + 1)
        end

        Iris.Text({ "The Number is: " .. v71:get() })
        Iris.Separator()

        local v72 = Iris.State(false)
        local clicked = Iris.State("clicked")

        Iris.SameLine()
        Iris.RadioButton({ "clicked", "clicked" }, {
            index = clicked
        })
        Iris.RadioButton({ "rightClicked", "rightClicked" }, {
            index = clicked
        })
        Iris.RadioButton({ "doubleClicked", "doubleClicked" }, {
            index = clicked
        })
        Iris.RadioButton({ "ctrlClicked", "ctrlClicked" }, {
            index = clicked
        })
        Iris.End()
        Iris.SameLine()

        if Iris.Button({ clicked:get() .. " to reveal text" })[clicked:get()]() then
            v72:set(not v72:get())
        end

        if v72:get() then
            Iris.Text({ "Here i am!" })
        end

        Iris.End()
        Iris.Separator()

        local v73 = Iris.State(0)

        Iris.SameLine()

        if Iris.Button({ "Click to show text for 20 frames" }).clicked() then
            v73:set(20)
        end

        if v73:get() > 0 then
            Iris.Text({ "Here i am!" })
        end

        Iris.End()
        v73:set((math.max(0, v73:get() - 1)))
        Iris.Text({ "Text Timer: " .. v73:get() })

        local v74 = Iris.Checkbox({ "Event-tracked checkbox" })

        Iris.Indent()
        Iris.Text({ "unchecked: " .. tostring(v74.unchecked()) })
        Iris.Text({ "checked: " .. tostring(v74.checked()) })
        Iris.End()
        Iris.SameLine()

        if Iris.Button({ "Hover over me" }).hovered() then
            Iris.Text({ "The button is hovered" })
        end

        Iris.End()
        Iris.End()
    end

    local function widgetStateInteractivity()
        Iris.CollapsingHeader({ "Widget State Interactivity" })

        local v75 = Iris.Checkbox({ "Widget-Generated State" })

        Iris.Text({ `isChecked: {v75.state.isChecked.value}\n` })

        local isChecked = Iris.State(false)
        local v76 = Iris.Checkbox({ "User-Generated State" }, {
            isChecked = isChecked
        })

        Iris.Text({ `isChecked: {v76.state.isChecked.value}\n` })

        local v77 = Iris.Checkbox({ "Widget Coupled State" })
        local v78 = Iris.Checkbox({ "Coupled to above Checkbox" }, {
            isChecked = v77.state.isChecked
        })

        Iris.Text({ `isChecked: {v78.state.isChecked.value}\n` })

        local v79 = Iris.State(false)
        Iris.Checkbox({ "Widget and Code Coupled State" }, {
            isChecked = v79
        })

        if Iris.Button({ "Click to toggle above checkbox" }).clicked() then
            v79:set(not v79:get())
        end

        Iris.Text({ `isChecked: {v79.value}\n` })

        local v80 = Iris.State(true)
        local v81 = Iris.ComputedState(v80, function(p9)
            return not p9
        end)
        Iris.Checkbox({ "ComputedState (dynamic coupling)" }, {
            isChecked = v80
        })
        Iris.Checkbox({ "Inverted of above checkbox" }, {
            isChecked = v81
        })

        Iris.Text({ `isChecked: {v81.value}\n` })
        Iris.End()
    end

    local function dynamicStyle()
        Iris.CollapsingHeader({ "Dynamic Styles" })

        local v82 = Iris.State(0)

        Iris.SameLine()

        if Iris.Button({ "Change Color" }).clicked() then
            v82:set(math.random())
        end

        Iris.Text({ "Hue: " .. math.floor(v82:get() * 255) })
        helpMarker("Using PushConfig with a changing value, this can be done with any config field")
        Iris.End()
        Iris.PushConfig({
            TextColor = Color3.fromHSV(v82:get(), 1, 1)
        })
        Iris.Text({ "Text with a unique and changable color" })
        Iris.PopConfig()
        Iris.End()
    end

    local function tablesDemo()
        local isUncollapsed = Iris.State(false)

        Iris.CollapsingHeader({ "Tables & Columns" }, {
            isUncollapsed = isUncollapsed
        })

        if isUncollapsed.value == false then
            Iris.End()
        else
            Iris.Tree({ "Basic" })
            Iris.SameLine()
            Iris.Text({ "Table using NextColumn syntax:" })
            helpMarker("calling Iris.NextColumn() in the inner loop,\nwhich automatically goes to the next row at the end.")
            Iris.End()
            Iris.Table({ 3 })

            for i = 1, 4 do
                for j = 1, 3 do
                    Iris.Text({ `Row: {i}, Column: {j}` })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.Text({ "" })
            Iris.SameLine()
            Iris.Text({ "Table using NextColumn and NextRow syntax:" })
            helpMarker("Calling Iris.NextColumn() in the inner loop and Iris.NextRow() in the outer loop,\nto acehieve a visually identical result. Technically they are not the same.")
            Iris.End()
            Iris.Table({ 3 })

            for i = 1, 4 do
                for j = 1, 3 do
                    Iris.Text({ `Row: {i}, Column: {j}` })
                    Iris.NextColumn()
                end

                Iris.NextRow()
            end

            Iris.End()
            Iris.End()
            Iris.Tree({ "Headers, borders and backgrounds" })

            local index = Iris.State(0)
            local isChecked = Iris.State(false)
            local v83 = Iris.State(false)
            local v84 = Iris.State(true)
            local v85 = Iris.State(true)

            Iris.Checkbox({ "Table header row" }, {
                isChecked = isChecked
            })
            Iris.Checkbox({ "Table row backgrounds" }, {
                isChecked = v83
            })
            Iris.Checkbox({ "Table outer border" }, {
                isChecked = v84
            })
            Iris.Checkbox({ "Table inner borders" }, {
                isChecked = v85
            })
            Iris.SameLine()
            Iris.Text({ "Cell contents" })
            Iris.RadioButton({ "Text", 0 }, {
                index = index
            })
            Iris.RadioButton({ "Fill button", 1 }, {
                index = index
            })
            Iris.End()
            Iris.Table({ 3, isChecked.value, v83.value, v84.value, v85.value })
            Iris.SetHeaderColumnIndex(1)

            for i = 0, 4 do
                for j = 1, 3 do
                    if index.value == 0 then
                        Iris.Text({ `Cell ({j}, {i})` })
                    else
                        Iris.Button({ `Cell ({j}, {i})`, UDim2.fromScale(1, 0) })
                    end

                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.End()
            Iris.Tree({ "Sizing" })

            local v86 = Iris.State(false)
            local v87 = Iris.State(false)

            Iris.Checkbox({ "Resizable" }, {
                isChecked = v86
            })
            Iris.Checkbox({ "Limit Table Width" }, {
                isChecked = v87
            })
            Iris.SeparatorText({ "stretch, equal" })
            Iris.Table({ 3, false, true, true, true, v86.value })

            for _ = 1, 3 do
                for _ = 1, 3 do
                    Iris.Text({ "stretch" })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.Table({ 3, false, true, true, true, v86.value })

            for _ = 1, 3 do
                for j = 1, 3 do
                    Iris.Text({ string.rep(string.char(j + 64), j * 4) })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.SeparatorText({ "stretch, proportional" })
            Iris.Table({ 3, false, true, true, true, v86.value, false, true })

            for _ = 1, 3 do
                for _ = 1, 3 do
                    Iris.Text({ "stretch" })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.Table({ 3, false, true, true, true, v86.value, false, true })

            for _ = 1, 3 do
                for j = 1, 3 do
                    Iris.Text({ string.rep(string.char(j + 64), j * 4) })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.SeparatorText({ "fixed, equal" })
            Iris.Table({ 3, false, true, true, true, v86.value, true, false, v87.value })

            for _ = 1, 3 do
                for _ = 1, 3 do
                    Iris.Text({ "fixed" })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.Table({ 3, false, true, true, true, v86.value, true, false, v87.value })

            for _ = 1, 3 do
                for j = 1, 3 do
                    Iris.Text({ string.rep(string.char(j + 64), j * 4) })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.SeparatorText({ "fixed, proportional" })
            Iris.Table({ 3, false, true, true, true, v86.value, true, true, v87.value })

            for _ = 1, 3 do
                for _ = 1, 3 do
                    Iris.Text({ "fixed" })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.Table({ 3, false, true, true, true, v86.value, true, true, v87.value })

            for _ = 1, 3 do
                for j = 1, 3 do
                    Iris.Text({ string.rep(string.char(j + 64), j * 4) })
                    Iris.NextColumn()
                end
            end

            Iris.End()
            Iris.End()
            Iris.Tree({ "Resizable" })

            local number = Iris.State(4)
            local v88 = Iris.State(3)
            local v89 = Iris.State(false)
            local v90 = Iris.State(true)
            local v91 = Iris.State(true)
            local v92 = Iris.State(true)
            local v93 = Iris.State(true)
            local v94 = Iris.State(false)
            local v95 = Iris.State(false)
            local v96 = Iris.State(false)
            local v97 = Iris.State(false)
            local v98 = Iris.State(false)
            local widths = Iris.State((table.create(10, 100)))

            Iris.SliderNum({ "Num Columns", 1, 1, 10 }, {
                number = number
            })
            Iris.SliderNum({ "Number of rows", 1, 0, 100 }, {
                number = v88
            })
            Iris.SameLine()
            Iris.RadioButton({ "Buttons", true }, {
                index = v89
            })
            Iris.RadioButton({ "Text", false }, {
                index = v89
            })
            Iris.End()
            Iris.Table({ 3 })
            Iris.Checkbox({ "Show Header Row" }, {
                isChecked = v90
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Show Row Backgrounds" }, {
                isChecked = v91
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Show Outer Border" }, {
                isChecked = v92
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Show Inner Border" }, {
                isChecked = v93
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Resizable" }, {
                isChecked = v94
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Fixed Width" }, {
                isChecked = v95
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Proportional Width" }, {
                isChecked = v96
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Limit Table Width" }, {
                isChecked = v97
            })
            Iris.NextColumn()
            Iris.Checkbox({ "Add extra" }, {
                isChecked = v98
            })
            Iris.NextColumn()
            Iris.End()

            for i = 1, number.value do
                local v99 = if v95.value == true then 1 else 0.05
                local v100 = if v95.value == true then 2 else 0.05
                local v101 = if v95.value == true then 480 else 1

                Iris.SliderNum({ `Column {i} Width`, v99, v100, v101 }, {
                    number = Iris.TableState(widths.value, i, function(p10)
                        widths.value[i] = p10
                        widths:set(widths.value, true)

                        return false
                    end)
                })
            end

            Iris.PushConfig({
                NumColumns = number.value
            })
            Iris.Table({
                number.value,
                v90.value,
                v91.value,
                v92.value,
                v93.value,
                v94.value,
                v95.value,
                v96.value,
                v97.value
            }, {
                widths = widths
            })
            Iris.SetHeaderColumnIndex(1)

            for i2 = 0, v88:get() do
                for j = 1, number.value do
                    if i2 == 0 then
                        if v89.value then
                            Iris.Button({ `H: {j}` })
                        else
                            Iris.Text({ `H: {j}` })
                        end
                    elseif v89.value then
                        Iris.Button({ `R: {i2}, C: {j}` })
                        Iris.Button({ string.rep("...", j) })
                    else
                        Iris.Text({ `R: {i2}, C: {j}` })
                        Iris.Text({ string.rep("...", j) })
                    end

                    Iris.NextColumn()
                end
            end

            if v98.value then
                Iris.Text({ "A really long piece of text!" })
            end

            Iris.End()
            Iris.PopConfig()
            Iris.End()
            Iris.End()
        end
    end

    local function layoutDemo()
        Iris.CollapsingHeader({ "Widget Layout" })
        Iris.Tree({ "Widget Alignment" })
        Iris.Text({ "Iris.SameLine has optional argument supporting horizontal and vertical alignments." })
        Iris.Text({ "This allows widgets to be place anywhere on the line." })
        Iris.Separator()
        Iris.SameLine()
        Iris.Text({ "By default child widgets will be aligned to the left." })
        helpMarker("Iris.SameLine()\n\tIris.Button({ \"Button A\" })\n\tIris.Button({ \"Button B\" })\nIris.End()")
        Iris.End()
        Iris.SameLine()
        Iris.Button({ "Button A" })
        Iris.Button({ "Button B" })
        Iris.End()
        Iris.SameLine()
        Iris.Text({ "But can be aligned to the center." })
        helpMarker("Iris.SameLine({ nil, nil, Enum.HorizontalAlignment.Center })\n\tIris.Button({ \"Button A\" })\n\tIris.Button({ \"Button B\" })\nIris.End()")
        Iris.End()
        Iris.SameLine({ nil, nil, Enum.HorizontalAlignment.Center })
        Iris.Button({ "Button A" })
        Iris.Button({ "Button B" })
        Iris.End()
        Iris.SameLine()
        Iris.Text({ "Or right." })
        helpMarker("Iris.SameLine({ nil, nil, Enum.HorizontalAlignment.Right })\n\tIris.Button({ \"Button A\" })\n\tIris.Button({ \"Button B\" })\nIris.End()")
        Iris.End()
        Iris.SameLine({ nil, nil, Enum.HorizontalAlignment.Right })
        Iris.Button({ "Button A" })
        Iris.Button({ "Button B" })
        Iris.End()
        Iris.Separator()
        Iris.SameLine()
        Iris.Text({ "You can also specify the padding." })
        helpMarker("Iris.SameLine({ 0, nil, Enum.HorizontalAlignment.Center })\n\tIris.Button({ \"Button A\" })\n\tIris.Button({ \"Button B\" })\nIris.End()")
        Iris.End()
        Iris.SameLine({ 0, nil, Enum.HorizontalAlignment.Center })
        Iris.Button({ "Button A" })
        Iris.Button({ "Button B" })
        Iris.End()
        Iris.End()
        Iris.Tree({ "Widget Sizing" })
        Iris.Text({ "Nearly all widgets are the minimum size of the content." })
        Iris.Text({ "For example, text and button widgets will be the size of the text labels." })
        Iris.Text({ "Some widgets, such as the Image and Button have Size arguments will will set the size of them." })
        Iris.Separator()
        Iris.SameLine()
        Iris.Text({ "The button takes up the full screen-width." })
        helpMarker("Iris.Button({ \"Button\", UDim2.fromScale(1, 0) })")
        Iris.End()
        Iris.Button({ "Button", UDim2.fromScale(1, 0) })
        Iris.SameLine()
        Iris.Text({ "The button takes up half the screen-width." })
        helpMarker("Iris.Button({ \"Button\", UDim2.fromScale(0.5, 0) })")
        Iris.End()
        Iris.Button({ "Button", UDim2.fromScale(0.5, 0) })
        Iris.SameLine()
        Iris.Text({ "Combining with SameLine, the buttons can fill the screen width." })
        helpMarker("The button will still be larger that the text size.")
        Iris.End()

        local number = Iris.State(2)

        Iris.SliderNum({ "Number of Buttons", 1, 1, 8 }, {
            number = number
        })
        Iris.SameLine({ 0, nil, Enum.HorizontalAlignment.Center })

        for i = 1, number.value do
            Iris.Button({ `Button {i}`, UDim2.fromScale(1 / number.value, 0) })
        end

        Iris.End()
        Iris.End()
        Iris.Tree({ "Content Width" })

        local v102 = Iris.State(50)
        local index = Iris.State(Enum.Axis.X)

        Iris.Text({ "The Content Width is a size property which determines the width of input fields." })
        Iris.SameLine()
        Iris.Text({ "By default the value is UDim.new(0.65, 0)" })
        helpMarker("This is the default value from Dear ImGui.\nIt is 65% of the window width.")
        Iris.End()
        Iris.Text({
            "This works well, but sometimes we know how wide elements are going to be and want to maximise the space."
        })
        Iris.Text({ "Therefore, we can use Iris.PushConfig() to change the width" })
        Iris.Separator()
        Iris.SameLine()
        Iris.Text({ "Content Width = 150 pixels" })
        helpMarker("UDim.new(0, 150)")
        Iris.End()
        Iris.PushConfig({
            ContentWidth = UDim.new(0, 150)
        })
        Iris.DragNum({ "number", 1, 0, 100 }, {
            number = v102
        })
        Iris.InputEnum({ "axis" }, {
            index = index
        }, Enum.Axis)
        Iris.PopConfig()
        Iris.SameLine()
        Iris.Text({ "Content Width = 50% window width" })
        helpMarker("UDim.new(0.5, 0)")
        Iris.End()
        Iris.PushConfig({
            ContentWidth = UDim.new(0.5, 0)
        })
        Iris.DragNum({ "number", 1, 0, 100 }, {
            number = v102
        })
        Iris.InputEnum({ "axis" }, {
            index = index
        }, Enum.Axis)
        Iris.PopConfig()
        Iris.SameLine()
        Iris.Text({ "Content Width = -150 pixels from the right side" })
        helpMarker("UDim.new(1, -150)")
        Iris.End()
        Iris.PushConfig({
            ContentWidth = UDim.new(1, -150)
        })
        Iris.DragNum({ "number", 1, 0, 100 }, {
            number = v102
        })
        Iris.InputEnum({ "axis" }, {
            index = index
        }, Enum.Axis)
        Iris.PopConfig()
        Iris.End()
        Iris.Tree({ "Content Height" })

        local text = Iris.State("a single line")
        local v103 = Iris.State(50)
        local v104 = Iris.State(Enum.Axis.X)
        local progress = Iris.State(0)
        local v105 = math.clamp(math.abs(os.clock() * 15 % 100 - 50) - 7.5, 0, 35) / 35

        progress:set(v105)
        Iris.Text({ "The Content Height is a size property that determines the minimum size of certain widgets." })
        Iris.Text({ "By default the value is UDim.new(0, 0), so there is no minimum height." })
        Iris.Text({ "We use Iris.PushConfig() to change this value." })
        Iris.Separator()
        Iris.SameLine()
        Iris.Text({ "Content Height = 0 pixels" })
        helpMarker("UDim.new(0, 0)")
        Iris.End()
        Iris.InputText({ "text" }, {
            text = text
        })
        Iris.ProgressBar({ "progress" }, {
            progress = progress
        })
        Iris.DragNum({ "number", 1, 0, 100 }, {
            number = v103
        })
        Iris.ComboEnum({ "axis" }, {
            index = v104
        }, Enum.Axis)
        Iris.SameLine()
        Iris.Text({ "Content Height = 60 pixels" })
        helpMarker("UDim.new(0, 60)")
        Iris.End()
        Iris.PushConfig({
            ContentHeight = UDim.new(0, 60)
        })
        Iris.InputText({ "text", nil, nil, true }, {
            text = text
        })
        Iris.ProgressBar({ "progress" }, {
            progress = progress
        })
        Iris.DragNum({ "number", 1, 0, 100 }, {
            number = v103
        })
        Iris.ComboEnum({ "axis" }, {
            index = v104
        }, Enum.Axis)
        Iris.PopConfig()
        Iris.Text({ "This property can be used to force the height of a text box." })
        Iris.Text({ "Just make sure you enable the MultiLine argument." })
        Iris.End()
        Iris.End()
    end

    local function windowlessDemo()
        Iris.PushConfig({
            ItemWidth = UDim.new(0, 150)
        })
        Iris.SameLine()
        Iris.TextWrapped({ "Windowless widgets" })
        helpMarker("Widgets which are placed outside of a window will appear on the top left side of the screen.")
        Iris.End()
        Iris.Button({})
        Iris.Tree({})
        Iris.InputText({})
        Iris.End()
        Iris.PopConfig()
    end

    return function()
        local isChecked = Iris.State(false)
        local v106 = Iris.State(false)
        local v107 = Iris.State(false)
        local v108 = Iris.State(true)
        local v109 = Iris.State(false)
        local v110 = Iris.State(false)
        local v111 = Iris.State(false)
        local v112 = Iris.State(false)
        local v113 = Iris.State(false)

        if v1.value == false then
            Iris.Checkbox({ "Open main window" }, {
                isChecked = v1
            })

            return
        end

        debug.profilebegin("Iris/Demo/Window")

        local v114 = Iris.Window({
            [Iris.Args.Window.Title] = "Iris Demo Window",
            [Iris.Args.Window.NoTitleBar] = isChecked.value,
            [Iris.Args.Window.NoBackground] = v106.value,
            [Iris.Args.Window.NoCollapse] = v107.value,
            [Iris.Args.Window.NoClose] = v108.value,
            [Iris.Args.Window.NoMove] = v109.value,
            [Iris.Args.Window.NoScrollbar] = v110.value,
            [Iris.Args.Window.NoResize] = v111.value,
            [Iris.Args.Window.NoNav] = v112.value,
            [Iris.Args.Window.NoMenu] = v113.value
        }, {
            size = Iris.State(Vector2.new(600, 550)),
            position = Iris.State(Vector2.new(100, 25)),
            isOpened = v1
        })

        if v114.state.isUncollapsed.value and v114.state.isOpened.value then
            debug.profilebegin("Iris/Demo/MenuBar")
            mainMenuBar()
            debug.profileend()
            Iris.Text({ "Iris says hello. (" .. Iris.Internal._version .. ")" })
            debug.profilebegin("Iris/Demo/Options")
            Iris.CollapsingHeader({ "Window Options" })
            Iris.Table({ 3, false, false, false })
            Iris.Checkbox({ "NoTitleBar" }, {
                isChecked = isChecked
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoBackground" }, {
                isChecked = v106
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoCollapse" }, {
                isChecked = v107
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoClose" }, {
                isChecked = v108
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoMove" }, {
                isChecked = v109
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoScrollbar" }, {
                isChecked = v110
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoResize" }, {
                isChecked = v111
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoNav" }, {
                isChecked = v112
            })
            Iris.NextColumn()
            Iris.Checkbox({ "NoMenu" }, {
                isChecked = v113
            })
            Iris.NextColumn()
            Iris.End()
            Iris.End()
            debug.profileend()
            debug.profilebegin("Iris/Demo/Events")
            widgetEventInteractivity()
            debug.profileend()
            debug.profilebegin("Iris/Demo/States")
            widgetStateInteractivity()
            debug.profileend()
            debug.profilebegin("Iris/Demo/Recursive")
            Iris.CollapsingHeader({ "Recursive Tree" })

            if Iris.Tree({ "Recursive Tree" }).state.isUncollapsed.value then
                recursiveTree()
            end

            Iris.End()
            Iris.End()
            debug.profileend()
            debug.profilebegin("Iris/Demo/Style")
            dynamicStyle()
            debug.profileend()
            Iris.Separator()
            debug.profilebegin("Iris/Demo/Widgets")
            Iris.CollapsingHeader({ "Widgets" })

            for _, value in t2 do
                debug.profilebegin(`Iris/Demo/Widgets/{value}`)
                t1[value]()
                debug.profileend()
            end

            Iris.End()
            debug.profileend()
            debug.profilebegin("Iris/Demo/Tables")
            tablesDemo()
            debug.profileend()
            debug.profilebegin("Iris/Demo/Layout")
            layoutDemo()
            debug.profileend()
            Iris.CollapsingHeader({ "Background" })
            Iris.Checkbox({ "Show background colour" }, {
                isChecked = v8
            })
            Iris.InputColor4({ "Background colour" }, {
                color = v9,
                transparency = v10
            })
            Iris.End()
        end

        Iris.End()
        debug.profileend()

        if v2.value then
            recursiveWindow(v2)
        end

        if v3.value then
            runtimeInfo()
        end

        if v7.value then
            debugPanel()
        end

        if v4.value then
            v58()
        end

        if v5.value then
            windowlessDemo()
        end

        if v6.value then
            mainMenuBar()
        end

        return v114
    end
end
