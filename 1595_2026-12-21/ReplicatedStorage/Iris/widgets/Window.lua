require(script.Parent.Parent.Types)

return function(p1, widgets)
    local function relocateTooltips()
        if p1._rootInstance == nil then
            return
        end

        local PopupScreenGui = p1._rootInstance:FindFirstChild("PopupScreenGui")
        local TooltipContainer = PopupScreenGui.TooltipContainer
        local mouseLocation = widgets.getMouseLocation()
        local bestWindowPos = widgets.findBestWindowPosForPopup(
            mouseLocation,
            TooltipContainer.AbsoluteSize,
            p1._config.DisplaySafeAreaPadding,
            PopupScreenGui.AbsoluteSize
        )

        TooltipContainer.Position = UDim2.fromOffset(bestWindowPos.X, bestWindowPos.Y)
    end

    widgets.registerEvent("InputChanged", function()
        if p1._started then
            relocateTooltips()
        end
    end)
    p1.WidgetConstructor("Tooltip", {
        hasState = false,
        hasChildren = false,
        Args = {
            Text = 1
        },
        Events = {},
        Generate = function(thisWidget)
            thisWidget.parentWidget = p1._rootWidget

            local Frame = Instance.new("Frame")

            Frame.Name = "Iris_Tooltip"
            Frame.AutomaticSize = Enum.AutomaticSize.Y
            Frame.Size = UDim2.new(p1._config.ContentWidth, UDim.new(0, 0))
            Frame.BorderSizePixel = 0
            Frame.BackgroundTransparency = 1

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "TooltipText"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.Size = UDim2.fromOffset(0, 0)
            TextLabel.BackgroundColor3 = p1._config.PopupBgColor
            TextLabel.BackgroundTransparency = p1._config.PopupBgTransparency
            widgets.applyTextStyle(TextLabel)
            widgets.UIStroke(
                TextLabel,
                p1._config.PopupBorderSize,
                p1._config.BorderActiveColor,
                p1._config.BorderActiveTransparency
            )
            widgets.UIPadding(TextLabel, p1._config.WindowPadding)

            if p1._config.PopupRounding > 0 then
                widgets.UICorner(TextLabel, p1._config.PopupRounding)
            end

            TextLabel.Parent = Frame

            return Frame
        end,
        Update = function(thisWidget)
            local TooltipText = thisWidget.Instance.TooltipText

            if thisWidget.arguments.Text == nil then
                error("Text argument is required for Iris.Tooltip().", 5)
            end

            TooltipText.Text = thisWidget.arguments.Text
            relocateTooltips()
        end,
        Discard = function(thisWidget)
            thisWidget.Instance:Destroy()
        end
    })

    local n1 = 0
    local v1
    local v2 = false
    local v3, thisWidget
    local v4 = false
    local v5 = false
    local v6 = false
    local Top = Enum.TopBottom.Top
    local Left = Enum.LeftRight.Left
    local mouseLocation, v8
    local v7 = false
    local t1 = {}

    local function quickSwapWindows()
        if p1._config.UseScreenGUIs == false then
            return
        end

        local n2 = 65535
        local v9

        for _, v10 in t1 do
            if v10.state.isOpened.value and not v10.arguments.NoNav and v10.Instance:IsA("ScreenGui") then
                local DisplayOrder = v10.Instance.DisplayOrder

                if DisplayOrder < n2 then
                    n2 = DisplayOrder
                    v9 = v10
                end
            end
        end

        if not v9 then
            return
        end

        if v9.state.isUncollapsed.value == false then
            v9.state.isUncollapsed:set(true)
        end

        p1.SetFocusedWindow(v9)
    end

    local function fitSizeToWindowBounds(thisWidget, p2: Vector2)
        local vector2 = Vector2.new(thisWidget.state.position.value.X, thisWidget.state.position.value.Y)
        local v11 = (p1._config.TextSize + 2 * p1._config.FramePadding.Y) * 2
        local screenSize = widgets.getScreenSizeForWindow(thisWidget)
        local v12 = Vector2.new(
            p1._config.WindowBorderSize + p1._config.DisplaySafeAreaPadding.X,
            p1._config.WindowBorderSize + p1._config.DisplaySafeAreaPadding.Y
        )
        local v13 = screenSize - vector2 - v12

        return Vector2.new(
            math.clamp(p2.X, v11, (math.max(v13.X, v11))),
            (math.clamp(p2.Y, v11, (math.max(v13.Y, v11))))
        )
    end

    local function fitPositionToWindowBounds(thisWidget, p3: Vector2)
        local Instance = thisWidget.Instance
        local screenSize = widgets.getScreenSizeForWindow(thisWidget)
        local vector2 = Vector2.new(
            p1._config.WindowBorderSize + p1._config.DisplaySafeAreaPadding.X,
            p1._config.WindowBorderSize + p1._config.DisplaySafeAreaPadding.Y
        )

        return Vector2.new(
            math.clamp(
                p3.X,
                vector2.X,
                (math.max(vector2.X, screenSize.X - Instance.WindowButton.AbsoluteSize.X - vector2.X))
            ),
            (math.clamp(
                p3.Y,
                vector2.Y,
                (math.max(vector2.Y, screenSize.Y - Instance.WindowButton.AbsoluteSize.Y - vector2.Y))
            ))
        )
    end

    p1.SetFocusedWindow = function(p4)
        if v8 == p4 then
            return
        end

        if v7 and v8 ~= nil then
            if t1[v8.ID] then
                local WindowButton = v8.Instance.WindowButton
                local TitleBar = WindowButton.Content.TitleBar

                if v8.state.isUncollapsed.value then
                    TitleBar.BackgroundColor3 = p1._config.TitleBgColor
                    TitleBar.BackgroundTransparency = p1._config.TitleBgTransparency
                else
                    TitleBar.BackgroundColor3 = p1._config.TitleBgCollapsedColor
                    TitleBar.BackgroundTransparency = p1._config.TitleBgCollapsedTransparency
                end

                WindowButton.UIStroke.Color = p1._config.BorderColor
            end

            v7 = false
            v8 = nil
        end

        if p4 ~= nil then
            v7 = true
            v8 = p4

            local Instance = p4.Instance
            local WindowButton = Instance.WindowButton
            local TitleBar = WindowButton.Content.TitleBar

            TitleBar.BackgroundColor3 = p1._config.TitleBgActiveColor
            TitleBar.BackgroundTransparency = p1._config.TitleBgActiveTransparency
            WindowButton.UIStroke.Color = p1._config.BorderActiveColor
            n1 += 1

            if p4.usesScreenGuis then
                Instance.DisplayOrder = n1 + p1._config.DisplayOrderOffset
            else
                Instance.ZIndex = n1 + p1._config.DisplayOrderOffset
            end

            if p4.state.isUncollapsed.value == false then
                p4.state.isUncollapsed:set(true)
            end

            if widgets.GuiService.SelectedObject then
                if TitleBar.Visible then
                    widgets.GuiService:Select(TitleBar)
                else
                    widgets.GuiService:Select(p4.ChildContainer)
                end
            end
        end
    end
    widgets.registerEvent("InputBegan", function(input)
        if not p1._started then
            return
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            local v14 = false
            local mouseLocation = widgets.getMouseLocation()

            for _, value in t1 do
                local Instance = value.Instance

                if Instance then
                    local ResizeBorder = Instance.WindowButton.ResizeBorder

                    if ResizeBorder and widgets.isPosInsideRect(
                        mouseLocation,
                        ResizeBorder.AbsolutePosition - widgets.GuiOffset,
                        ResizeBorder.AbsolutePosition - widgets.GuiOffset + ResizeBorder.AbsoluteSize
                    ) then
                        v14 = true
                        break
                    end
                end
            end

            if not v14 then
                p1.SetFocusedWindow(nil)
            end
        end

        if input.KeyCode == Enum.KeyCode.Tab and (widgets.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
            or widgets.UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            quickSwapWindows()
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 and v5 and not v6 and v7 and v8 then
            local v15 = v8.state.position.value + v8.state.size.value / 2
            local v16 = widgets.getMouseLocation() - v15

            if math.abs(v16.X) * v8.state.size.value.Y >= math.abs(v16.Y) * v8.state.size.value.X then
                Top = Enum.TopBottom.Center
                Left = if math.sign(v16.X) == -1 then Enum.LeftRight.Left else Enum.LeftRight.Right
            else
                Left = Enum.LeftRight.Center
                Top = if math.sign(v16.Y) == -1 then Enum.TopBottom.Top else Enum.TopBottom.Bottom
            end

            v4 = true
            thisWidget = v8
        end
    end)
    widgets.registerEvent("TouchTapInWorld", function(_, p6: boolean)
        if p1._started and not p6 then
            p1.SetFocusedWindow(nil)
        end
    end)
    widgets.registerEvent("InputChanged", function(input)
        if not p1._started then
            return
        end

        if v2 and v1 then
            local mouseLocation2

            if input.UserInputType == Enum.UserInputType.Touch then
                local Position = input.Position

                mouseLocation2 = Vector2.new(Position.X, Position.Y)
            else
                mouseLocation2 = widgets.getMouseLocation()
            end

            local WindowButton = v1.Instance.WindowButton
            local v17 = mouseLocation2 - v3
            local value = fitPositionToWindowBounds(v1, v17)

            WindowButton.Position = UDim2.fromOffset(value.X, value.Y)
            v1.state.position.value = value
        end

        if v4 and thisWidget and thisWidget.arguments.NoResize ~= true then
            local WindowButton = thisWidget.Instance.WindowButton
            local vector2 = Vector2.new(WindowButton.Position.X.Offset, WindowButton.Position.Y.Offset)
            local v18 = Vector2.new(WindowButton.Size.X.Offset, WindowButton.Size.Y.Offset)
            local v19 = if input.UserInputType == Enum.UserInputType.Touch then input.Delta else widgets.getMouseLocation() - mouseLocation
            local x = if Left == Enum.LeftRight.Left then v19.X else 0
            local y = if Top == Enum.TopBottom.Top then v19.Y else 0
            local v20 = vector2 + Vector2.new(x, y)
            local v21 = if Left == Enum.LeftRight.Left then -v19.X elseif Left == Enum.LeftRight.Right then v19.X else 0
            local v22 = if Top == Enum.TopBottom.Top then -v19.Y elseif Top == Enum.TopBottom.Bottom then v19.Y else 0
            local v23 = v18 + Vector2.new(v21, v22)
            local value = fitSizeToWindowBounds(thisWidget, v23)
            local value2 = fitPositionToWindowBounds(thisWidget, v20)

            WindowButton.Size = UDim2.fromOffset(value.X, value.Y)
            thisWidget.state.size.value = value
            WindowButton.Position = UDim2.fromOffset(value2.X, value2.Y)
            thisWidget.state.position.value = value2
        end

        mouseLocation = widgets.getMouseLocation()
    end)
    widgets.registerEvent("InputEnded", function(input, _)
        if not p1._started then
            return
        end

        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
            and v2
            and v1 then
            local WindowButton = v1.Instance.WindowButton

            v2 = false
            v1.state.position:set(Vector2.new(WindowButton.Position.X.Offset, WindowButton.Position.Y.Offset))
        end

        if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
            and v4
            and thisWidget then
            local Instance = thisWidget.Instance

            v4 = false
            thisWidget.state.size:set(Instance.WindowButton.AbsoluteSize)
        end

        if input.KeyCode == Enum.KeyCode.ButtonX then
            quickSwapWindows()
        end
    end)
    p1.WidgetConstructor("Window", {
        hasState = true,
        hasChildren = true,
        Args = {
            Title = 1,
            NoTitleBar = 2,
            NoBackground = 3,
            NoCollapse = 4,
            NoClose = 5,
            NoMove = 6,
            NoScrollbar = 7,
            NoResize = 8,
            NoNav = 9,
            NoMenu = 10
        },
        Events = {
            closed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastClosedTick == p1._cycleTick
                end
            },
            opened = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastOpenedTick == p1._cycleTick
                end
            },
            collapsed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastCollapsedTick == p1._cycleTick
                end
            },
            uncollapsed = {
                Init = function(_)
                end,
                Get = function(thisWidget)
                    return thisWidget.lastUncollapsedTick == p1._cycleTick
                end
            },
            hovered = widgets.EVENTS.hover(function(thisWidget)
                return thisWidget.Instance.WindowButton
            end)
        },
        Generate = function(thisWidget2)
            thisWidget2.parentWidget = p1._rootWidget
            thisWidget2.usesScreenGuis = p1._config.UseScreenGUIs
            t1[thisWidget2.ID] = thisWidget2

            local ScreenGui

            if thisWidget2.usesScreenGuis then
                ScreenGui = Instance.new("ScreenGui")
                ScreenGui.ResetOnSpawn = false
                ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                ScreenGui.DisplayOrder = p1._config.DisplayOrderOffset
                ScreenGui.ScreenInsets = p1._config.ScreenInsets
                ScreenGui.IgnoreGuiInset = p1._config.IgnoreGuiInset
            else
                ScreenGui = Instance.new("Frame")
                ScreenGui.AnchorPoint = Vector2.new(0.5, 0.5)
                ScreenGui.Position = UDim2.fromScale(0.5, 0.5)
                ScreenGui.Size = UDim2.fromScale(1, 1)
                ScreenGui.BackgroundTransparency = 1
                ScreenGui.ZIndex = p1._config.DisplayOrderOffset
            end

            ScreenGui.Name = "Iris_Window"

            local TextButton = Instance.new("TextButton")

            TextButton.Name = "WindowButton"
            TextButton.Size = UDim2.fromOffset(0, 0)
            TextButton.BackgroundTransparency = 1
            TextButton.BorderSizePixel = 0
            TextButton.Text = ""
            TextButton.AutoButtonColor = false
            TextButton.ClipsDescendants = false
            TextButton.Selectable = false
            TextButton.SelectionImageObject = p1.SelectionImageObject
            TextButton.SelectionGroup = true
            TextButton.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
            TextButton.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
            TextButton.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
            TextButton.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
            widgets.UIStroke(
                TextButton,
                p1._config.WindowBorderSize,
                p1._config.BorderColor,
                p1._config.BorderTransparency
            )
            TextButton.Parent = ScreenGui
            widgets.applyInputBegan(TextButton, function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Keyboard then
                    return
                end

                if thisWidget2.state.isUncollapsed.value then
                    p1.SetFocusedWindow(thisWidget2)
                end

                if not thisWidget2.arguments.NoMove and input.UserInputType == Enum.UserInputType.MouseButton1 then
                    v1 = thisWidget2
                    v2 = true
                    v3 = widgets.getMouseLocation() - thisWidget2.state.position.value
                end
            end)

            local Frame = Instance.new("Frame")

            Frame.Name = "Content"
            Frame.AnchorPoint = Vector2.new(0.5, 0.5)
            Frame.Position = UDim2.fromScale(0.5, 0.5)
            Frame.Size = UDim2.fromScale(1, 1)
            Frame.BackgroundTransparency = 1
            Frame.ClipsDescendants = true
            Frame.Parent = TextButton

            local v24 = widgets.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, 0))

            v24.HorizontalAlignment = Enum.HorizontalAlignment.Center
            v24.VerticalAlignment = Enum.VerticalAlignment.Top

            local ScrollingFrame = Instance.new("ScrollingFrame")

            ScrollingFrame.Name = "WindowContainer"
            ScrollingFrame.Size = UDim2.fromScale(1, 1)
            ScrollingFrame.BackgroundColor3 = p1._config.WindowBgColor
            ScrollingFrame.BackgroundTransparency = p1._config.WindowBgTransparency
            ScrollingFrame.BorderSizePixel = 0
            ScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
            ScrollingFrame.ScrollBarImageTransparency = p1._config.ScrollbarGrabTransparency
            ScrollingFrame.ScrollBarImageColor3 = p1._config.ScrollbarGrabColor
            ScrollingFrame.CanvasSize = UDim2.fromScale(0, 0)
            ScrollingFrame.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
            ScrollingFrame.TopImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.MidImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.BottomImage = widgets.ICONS.BLANK_SQUARE
            ScrollingFrame.LayoutOrder = thisWidget2.ZIndex + 65535
            ScrollingFrame.ClipsDescendants = true
            widgets.UIPadding(ScrollingFrame, p1._config.WindowPadding)
            ScrollingFrame.Parent = Frame

            local UIFlexItem = Instance.new("UIFlexItem")

            UIFlexItem.FlexMode = Enum.UIFlexMode.Fill
            UIFlexItem.ItemLineAlignment = Enum.ItemLineAlignment.End
            UIFlexItem.Parent = ScrollingFrame
            ScrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                thisWidget2.state.scrollDistance.value = ScrollingFrame.CanvasPosition.Y
            end)
            widgets.applyInputBegan(ScrollingFrame, function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Keyboard then
                    return
                end

                if thisWidget2.state.isUncollapsed.value then
                    p1.SetFocusedWindow(thisWidget2)
                end
            end)

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "TerminatingFrame"
            Frame2.Size = UDim2.fromOffset(0, p1._config.WindowPadding.Y + p1._config.FramePadding.Y)
            Frame2.BackgroundTransparency = 1
            Frame2.BorderSizePixel = 0
            Frame2.LayoutOrder = 2147483632
            widgets.UIListLayout(ScrollingFrame, Enum.FillDirection.Vertical, UDim.new(0, p1._config.ItemSpacing.Y)).VerticalAlignment = Enum.VerticalAlignment.Top
            Frame2.Parent = ScrollingFrame

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "TitleBar"
            Frame3.AutomaticSize = Enum.AutomaticSize.Y
            Frame3.Size = UDim2.fromScale(1, 0)
            Frame3.BorderSizePixel = 0
            Frame3.ClipsDescendants = true
            Frame3.Parent = Frame
            widgets.UIPadding(Frame3, Vector2.new(p1._config.FramePadding.X))
            widgets.UIListLayout(Frame3, Enum.FillDirection.Horizontal, UDim.new(0, p1._config.ItemInnerSpacing.X)).VerticalAlignment = Enum.VerticalAlignment.Center
            widgets.applyInputBegan(Frame3, function(input)
                if input.UserInputType == Enum.UserInputType.Touch and not thisWidget2.arguments.NoMove then
                    v1 = thisWidget2
                    v2 = true

                    local Position = input.Position

                    v3 = Vector2.new(Position.X, Position.Y) - thisWidget2.state.position.value
                end
            end)

            local v25 = p1._config.TextSize + (p1._config.FramePadding.Y - 1) * 2
            local TextButton2 = Instance.new("TextButton")

            TextButton2.Name = "CollapseButton"
            TextButton2.AutomaticSize = Enum.AutomaticSize.None
            TextButton2.AnchorPoint = Vector2.new(0, 0.5)
            TextButton2.Size = UDim2.fromOffset(v25, v25)
            TextButton2.Position = UDim2.fromScale(0, 0.5)
            TextButton2.BackgroundTransparency = 1
            TextButton2.BorderSizePixel = 0
            TextButton2.AutoButtonColor = false
            TextButton2.Text = ""
            widgets.UICorner(TextButton2)
            TextButton2.Parent = Frame3
            widgets.applyButtonClick(TextButton2, function()
                thisWidget2.state.isUncollapsed:set(not thisWidget2.state.isUncollapsed.value)
            end)
            widgets.applyInteractionHighlights("Background", TextButton2, TextButton2, {
                Transparency = 1,
                Color = p1._config.ButtonColor,
                HoveredColor = p1._config.ButtonHoveredColor,
                HoveredTransparency = p1._config.ButtonHoveredTransparency,
                ActiveColor = p1._config.ButtonActiveColor,
                ActiveTransparency = p1._config.ButtonActiveTransparency
            })

            local ImageLabel = Instance.new("ImageLabel")

            ImageLabel.Name = "Arrow"
            ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
            ImageLabel.Size = UDim2.fromOffset(math.floor(0.7 * v25), (math.floor(0.7 * v25)))
            ImageLabel.Position = UDim2.fromScale(0.5, 0.5)
            ImageLabel.BackgroundTransparency = 1
            ImageLabel.BorderSizePixel = 0
            ImageLabel.Image = widgets.ICONS.MULTIPLICATION_SIGN
            ImageLabel.ImageColor3 = p1._config.TextColor
            ImageLabel.ImageTransparency = p1._config.TextTransparency
            ImageLabel.Parent = TextButton2

            local TextButton3 = Instance.new("TextButton")

            TextButton3.Name = "CloseButton"
            TextButton3.AutomaticSize = Enum.AutomaticSize.None
            TextButton3.AnchorPoint = Vector2.new(1, 0.5)
            TextButton3.Size = UDim2.fromOffset(v25, v25)
            TextButton3.Position = UDim2.fromScale(1, 0.5)
            TextButton3.BackgroundTransparency = 1
            TextButton3.BorderSizePixel = 0
            TextButton3.Text = ""
            TextButton3.AutoButtonColor = false
            TextButton3.LayoutOrder = 2
            widgets.UICorner(TextButton3)
            widgets.applyButtonClick(TextButton3, function()
                thisWidget2.state.isOpened:set(false)
            end)
            widgets.applyInteractionHighlights("Background", TextButton3, TextButton3, {
                Transparency = 1,
                Color = p1._config.ButtonColor,
                HoveredColor = p1._config.ButtonHoveredColor,
                HoveredTransparency = p1._config.ButtonHoveredTransparency,
                ActiveColor = p1._config.ButtonActiveColor,
                ActiveTransparency = p1._config.ButtonActiveTransparency
            })
            TextButton3.Parent = Frame3

            local ImageLabel2 = Instance.new("ImageLabel")

            ImageLabel2.Name = "Icon"
            ImageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
            ImageLabel2.Size = UDim2.fromOffset(math.floor(0.7 * v25), (math.floor(0.7 * v25)))
            ImageLabel2.Position = UDim2.fromScale(0.5, 0.5)
            ImageLabel2.BackgroundTransparency = 1
            ImageLabel2.BorderSizePixel = 0
            ImageLabel2.Image = widgets.ICONS.MULTIPLICATION_SIGN
            ImageLabel2.ImageColor3 = p1._config.TextColor
            ImageLabel2.ImageTransparency = p1._config.TextTransparency
            ImageLabel2.Parent = TextButton3

            local TextLabel = Instance.new("TextLabel")

            TextLabel.Name = "Title"
            TextLabel.AutomaticSize = Enum.AutomaticSize.XY
            TextLabel.BorderSizePixel = 0
            TextLabel.BackgroundTransparency = 1
            TextLabel.LayoutOrder = 1
            TextLabel.ClipsDescendants = true
            widgets.UIPadding(TextLabel, Vector2.new(0, p1._config.FramePadding.Y))
            widgets.applyTextStyle(TextLabel)
            TextLabel.TextXAlignment = Enum.TextXAlignment[p1._config.WindowTitleAlign.Name]

            local UIFlexItem2 = Instance.new("UIFlexItem")

            UIFlexItem2.FlexMode = Enum.UIFlexMode.Fill
            UIFlexItem2.ItemLineAlignment = Enum.ItemLineAlignment.Center
            UIFlexItem2.Parent = TextLabel
            TextLabel.Parent = Frame3

            local v26 = p1._config.TextSize + p1._config.FramePadding.X
            local ImageButton = Instance.new("ImageButton")

            ImageButton.Name = "LeftResizeGrip"
            ImageButton.AnchorPoint = Vector2.yAxis
            ImageButton.Rotation = 180
            ImageButton.Position = UDim2.fromScale(0, 1)
            ImageButton.Size = UDim2.fromOffset(v26, v26)
            ImageButton.BackgroundTransparency = 1
            ImageButton.BorderSizePixel = 0
            ImageButton.Image = widgets.ICONS.BOTTOM_RIGHT_CORNER
            ImageButton.ImageColor3 = p1._config.ResizeGripColor
            ImageButton.ImageTransparency = 1
            ImageButton.AutoButtonColor = false
            ImageButton.ZIndex = 3
            ImageButton.Parent = TextButton
            widgets.applyInteractionHighlights("Image", ImageButton, ImageButton, {
                Transparency = 1,
                Color = p1._config.ResizeGripColor,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })
            widgets.applyButtonDown(ImageButton, function()
                if not v7 or v8 ~= thisWidget2 then
                    p1.SetFocusedWindow(thisWidget2)
                end

                v4 = true
                Top = Enum.TopBottom.Bottom
                Left = Enum.LeftRight.Left
                thisWidget = thisWidget2
            end)

            local ImageButton2 = Instance.new("ImageButton")

            ImageButton2.Name = "RightResizeGrip"
            ImageButton2.AnchorPoint = Vector2.one
            ImageButton2.Rotation = 90
            ImageButton2.Position = UDim2.fromScale(1, 1)
            ImageButton2.Size = UDim2.fromOffset(v26, v26)
            ImageButton2.BackgroundTransparency = 1
            ImageButton2.BorderSizePixel = 0
            ImageButton2.Image = widgets.ICONS.BOTTOM_RIGHT_CORNER
            ImageButton2.ImageColor3 = p1._config.ResizeGripColor
            ImageButton2.ImageTransparency = p1._config.ResizeGripTransparency
            ImageButton2.AutoButtonColor = false
            ImageButton2.ZIndex = 3
            ImageButton2.Parent = TextButton
            widgets.applyInteractionHighlights("Image", ImageButton2, ImageButton2, {
                Color = p1._config.ResizeGripColor,
                Transparency = p1._config.ResizeGripTransparency,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })
            widgets.applyButtonDown(ImageButton2, function()
                if not v7 or v8 ~= thisWidget2 then
                    p1.SetFocusedWindow(thisWidget2)
                end

                v4 = true
                Top = Enum.TopBottom.Bottom
                Left = Enum.LeftRight.Right
                thisWidget = thisWidget2
            end)

            local ImageButton3 = Instance.new("ImageButton")

            ImageButton3.Name = "LeftResizeBorder"
            ImageButton3.AnchorPoint = Vector2.new(1, 0.5)
            ImageButton3.Position = UDim2.fromScale(0, 0.5)
            ImageButton3.Size = UDim2.new(0, p1._config.WindowResizePadding.X, 1, 2 * p1._config.WindowBorderSize)
            ImageButton3.Transparency = 1
            ImageButton3.Image = widgets.ICONS.BORDER
            ImageButton3.ResampleMode = Enum.ResamplerMode.Pixelated
            ImageButton3.ScaleType = Enum.ScaleType.Slice
            ImageButton3.SliceCenter = Rect.new(0, 0, 1, 1)
            ImageButton3.ImageRectOffset = Vector2.new(2, 2)
            ImageButton3.ImageRectSize = Vector2.new(2, 1)
            ImageButton3.ImageTransparency = 1
            ImageButton3.AutoButtonColor = false
            ImageButton3.ZIndex = 4
            ImageButton3.Parent = TextButton

            local ImageButton4 = Instance.new("ImageButton")

            ImageButton4.Name = "RightResizeBorder"
            ImageButton4.AnchorPoint = Vector2.new(0, 0.5)
            ImageButton4.Position = UDim2.fromScale(1, 0.5)
            ImageButton4.Size = UDim2.new(0, p1._config.WindowResizePadding.X, 1, 2 * p1._config.WindowBorderSize)
            ImageButton4.Transparency = 1
            ImageButton4.Image = widgets.ICONS.BORDER
            ImageButton4.ResampleMode = Enum.ResamplerMode.Pixelated
            ImageButton4.ScaleType = Enum.ScaleType.Slice
            ImageButton4.SliceCenter = Rect.new(1, 0, 2, 1)
            ImageButton4.ImageRectOffset = Vector2.new(1, 2)
            ImageButton4.ImageRectSize = Vector2.new(2, 1)
            ImageButton4.ImageTransparency = 1
            ImageButton4.AutoButtonColor = false
            ImageButton4.ZIndex = 4
            ImageButton4.Parent = TextButton

            local ImageButton5 = Instance.new("ImageButton")

            ImageButton5.Name = "TopResizeBorder"
            ImageButton5.AnchorPoint = Vector2.new(0.5, 1)
            ImageButton5.Position = UDim2.fromScale(0.5, 0)
            ImageButton5.Size = UDim2.new(1, 2 * p1._config.WindowBorderSize, 0, p1._config.WindowResizePadding.Y)
            ImageButton5.Transparency = 1
            ImageButton5.Image = widgets.ICONS.BORDER
            ImageButton5.ResampleMode = Enum.ResamplerMode.Pixelated
            ImageButton5.ScaleType = Enum.ScaleType.Slice
            ImageButton5.SliceCenter = Rect.new(0, 0, 1, 1)
            ImageButton5.ImageRectOffset = Vector2.new(2, 2)
            ImageButton5.ImageRectSize = Vector2.new(1, 2)
            ImageButton5.ImageTransparency = 1
            ImageButton5.AutoButtonColor = false
            ImageButton5.ZIndex = 4
            ImageButton5.Parent = TextButton

            local ImageButton6 = Instance.new("ImageButton")

            ImageButton6.Name = "BottomResizeBorder"
            ImageButton6.AnchorPoint = Vector2.new(0.5, 0)
            ImageButton6.Position = UDim2.fromScale(0.5, 1)
            ImageButton6.Size = UDim2.new(1, 2 * p1._config.WindowBorderSize, 0, p1._config.WindowResizePadding.Y)
            ImageButton6.Transparency = 1
            ImageButton6.Image = widgets.ICONS.BORDER
            ImageButton6.ResampleMode = Enum.ResamplerMode.Pixelated
            ImageButton6.ScaleType = Enum.ScaleType.Slice
            ImageButton6.SliceCenter = Rect.new(0, 1, 1, 2)
            ImageButton6.ImageRectOffset = Vector2.new(2, 1)
            ImageButton6.ImageRectSize = Vector2.new(1, 2)
            ImageButton6.ImageTransparency = 1
            ImageButton6.AutoButtonColor = false
            ImageButton6.ZIndex = 4
            ImageButton6.Parent = TextButton
            widgets.applyInteractionHighlights("Image", ImageButton3, ImageButton3, {
                Transparency = 1,
                Color = p1._config.ResizeGripColor,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })
            widgets.applyInteractionHighlights("Image", ImageButton4, ImageButton4, {
                Transparency = 1,
                Color = p1._config.ResizeGripColor,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })
            widgets.applyInteractionHighlights("Image", ImageButton5, ImageButton5, {
                Transparency = 1,
                Color = p1._config.ResizeGripColor,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })
            widgets.applyInteractionHighlights("Image", ImageButton6, ImageButton6, {
                Transparency = 1,
                Color = p1._config.ResizeGripColor,
                HoveredColor = p1._config.ResizeGripHoveredColor,
                HoveredTransparency = p1._config.ResizeGripHoveredTransparency,
                ActiveColor = p1._config.ResizeGripActiveColor,
                ActiveTransparency = p1._config.ResizeGripActiveTransparency
            })

            local Frame4 = Instance.new("Frame")

            Frame4.Name = "ResizeBorder"
            Frame4.Position = UDim2.fromOffset(-p1._config.WindowResizePadding.X, -p1._config.WindowResizePadding.Y)
            Frame4.Size = UDim2.new(1, p1._config.WindowResizePadding.X * 2, 1, p1._config.WindowResizePadding.Y * 2)
            Frame4.BackgroundTransparency = 1
            Frame4.BorderSizePixel = 0
            Frame4.Active = false
            Frame4.Selectable = false
            Frame4.ClipsDescendants = false
            Frame4.Parent = TextButton
            widgets.applyMouseEnter(Frame4, function()
                if v8 == thisWidget2 then
                    v5 = true
                end
            end)
            widgets.applyMouseLeave(Frame4, function()
                if v8 == thisWidget2 then
                    v5 = false
                end
            end)
            widgets.applyInputBegan(Frame4, function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement
                    or input.UserInputType == Enum.UserInputType.Keyboard then
                    return
                end

                if thisWidget2.state.isUncollapsed.value then
                    p1.SetFocusedWindow(thisWidget2)
                end
            end)
            widgets.applyMouseEnter(TextButton, function()
                if v8 == thisWidget2 then
                    v6 = true
                end
            end)
            widgets.applyMouseLeave(TextButton, function()
                if v8 == thisWidget2 then
                    v6 = false
                end
            end)
            thisWidget2.ChildContainer = ScrollingFrame

            return ScreenGui
        end,
        GenerateState = function(thisWidget)
            if thisWidget.state.size == nil then
                thisWidget.state.size = p1._widgetState(thisWidget, "size", Vector2.new(400, 300))
            end

            if thisWidget.state.position == nil then
                thisWidget.state.position = p1._widgetState(
                    thisWidget,
                    "position",
                    if v7 and v8 then v8.state.position.value + Vector2.new(15, 45) else Vector2.new(150, 250)
                )
            end

            thisWidget.state.position.value = fitPositionToWindowBounds(thisWidget, thisWidget.state.position.value)
            thisWidget.state.size.value = fitSizeToWindowBounds(thisWidget, thisWidget.state.size.value)

            if thisWidget.state.isUncollapsed == nil then
                thisWidget.state.isUncollapsed = p1._widgetState(thisWidget, "isUncollapsed", true)
            end

            if thisWidget.state.isOpened == nil then
                thisWidget.state.isOpened = p1._widgetState(thisWidget, "isOpened", true)
            end

            if thisWidget.state.scrollDistance == nil then
                thisWidget.state.scrollDistance = p1._widgetState(thisWidget, "scrollDistance", 0)
            end
        end,
        Update = function(thisWidget)
            local Instance = thisWidget.Instance
            local ChildContainer = thisWidget.ChildContainer
            local WindowButton = Instance.WindowButton
            local Content = WindowButton.Content
            local TitleBar = Content.TitleBar
            local Title = TitleBar.Title
            local Iris_MenuBar = Content:FindFirstChild("Iris_MenuBar")
            local LeftResizeGrip = WindowButton.LeftResizeGrip
            local RightResizeGrip = WindowButton.RightResizeGrip
            local LeftResizeBorder = WindowButton.LeftResizeBorder
            local RightResizeBorder = WindowButton.RightResizeBorder
            local TopResizeBorder = WindowButton.TopResizeBorder
            local BottomResizeBorder = WindowButton.BottomResizeBorder

            if thisWidget.arguments.NoResize ~= true then
                LeftResizeGrip.Visible = true
                RightResizeGrip.Visible = true
                LeftResizeBorder.Visible = true
                RightResizeBorder.Visible = true
                TopResizeBorder.Visible = true
                BottomResizeBorder.Visible = true
            else
                LeftResizeGrip.Visible = false
                RightResizeGrip.Visible = false
                LeftResizeBorder.Visible = false
                RightResizeBorder.Visible = false
                TopResizeBorder.Visible = false
                BottomResizeBorder.Visible = false
            end

            if thisWidget.arguments.NoScrollbar then
                ChildContainer.ScrollBarThickness = 0
            else
                ChildContainer.ScrollBarThickness = p1._config.ScrollbarSize
            end

            if thisWidget.arguments.NoTitleBar then
                TitleBar.Visible = false
            else
                TitleBar.Visible = true
            end

            if Iris_MenuBar then
                if thisWidget.arguments.NoMenu then
                    Iris_MenuBar.Visible = false
                else
                    Iris_MenuBar.Visible = true
                end
            end

            if thisWidget.arguments.NoBackground then
                ChildContainer.BackgroundTransparency = 1
            else
                ChildContainer.BackgroundTransparency = p1._config.WindowBgTransparency
            end

            if thisWidget.arguments.NoCollapse then
                TitleBar.CollapseButton.Visible = false
            else
                TitleBar.CollapseButton.Visible = true
            end

            if thisWidget.arguments.NoClose then
                TitleBar.CloseButton.Visible = false
            else
                TitleBar.CloseButton.Visible = true
            end

            Title.Text = thisWidget.arguments.Title or ""
        end,
        UpdateState = function(thisWidget)
            local value = thisWidget.state.size.value
            local value2 = thisWidget.state.position.value
            local value3 = thisWidget.state.isUncollapsed.value
            local value4 = thisWidget.state.isOpened.value
            local value5 = thisWidget.state.scrollDistance.value
            local Instance = thisWidget.Instance
            local ChildContainer = thisWidget.ChildContainer
            local WindowButton = Instance.WindowButton
            local Content = WindowButton.Content
            local TitleBar = Content.TitleBar
            local Iris_MenuBar = Content:FindFirstChild("Iris_MenuBar")
            local LeftResizeGrip = WindowButton.LeftResizeGrip
            local RightResizeGrip = WindowButton.RightResizeGrip
            local LeftResizeBorder = WindowButton.LeftResizeBorder
            local RightResizeBorder = WindowButton.RightResizeBorder
            local TopResizeBorder = WindowButton.TopResizeBorder
            local BottomResizeBorder = WindowButton.BottomResizeBorder

            WindowButton.Size = UDim2.fromOffset(value.X, value.Y)
            WindowButton.Position = UDim2.fromOffset(value2.X, value2.Y)

            if value4 then
                if thisWidget.usesScreenGuis then
                    Instance.Enabled = true
                else
                    Instance.Visible = true
                end

                WindowButton.Visible = true
                thisWidget.lastOpenedTick = p1._cycleTick + 1
            else
                if thisWidget.usesScreenGuis then
                    Instance.Enabled = false
                else
                    Instance.Visible = false
                end

                WindowButton.Visible = false
                thisWidget.lastClosedTick = p1._cycleTick + 1
            end

            if value3 then
                TitleBar.CollapseButton.Arrow.Image = widgets.ICONS.DOWN_POINTING_TRIANGLE

                if Iris_MenuBar then
                    Iris_MenuBar.Visible = not thisWidget.arguments.NoMenu
                end

                ChildContainer.Visible = true

                if thisWidget.arguments.NoResize ~= true then
                    LeftResizeGrip.Visible = true
                    RightResizeGrip.Visible = true
                    LeftResizeBorder.Visible = true
                    RightResizeBorder.Visible = true
                    TopResizeBorder.Visible = true
                    BottomResizeBorder.Visible = true
                end

                WindowButton.AutomaticSize = Enum.AutomaticSize.None
                thisWidget.lastUncollapsedTick = p1._cycleTick + 1
            else
                local Y = TitleBar.AbsoluteSize.Y

                TitleBar.CollapseButton.Arrow.Image = widgets.ICONS.RIGHT_POINTING_TRIANGLE

                if Iris_MenuBar then
                    Iris_MenuBar.Visible = false
                end

                ChildContainer.Visible = false
                LeftResizeGrip.Visible = false
                RightResizeGrip.Visible = false
                LeftResizeBorder.Visible = false
                RightResizeBorder.Visible = false
                TopResizeBorder.Visible = false
                BottomResizeBorder.Visible = false
                WindowButton.Size = UDim2.fromOffset(value.X, Y)
                thisWidget.lastCollapsedTick = p1._cycleTick + 1
            end

            if value4 and value3 then
                p1.SetFocusedWindow(thisWidget)
            else
                TitleBar.BackgroundColor3 = p1._config.TitleBgCollapsedColor
                TitleBar.BackgroundTransparency = p1._config.TitleBgCollapsedTransparency
                WindowButton.UIStroke.Color = p1._config.BorderColor
                p1.SetFocusedWindow(nil)
            end

            if value5 and value5 ~= 0 then
                local v27 = #p1._postCycleCallbacks + 1
                local v28 = p1._cycleTick + 1

                p1._postCycleCallbacks[v27] = function()
                    if v28 <= p1._cycleTick then
                        if thisWidget.lastCycleTick ~= -1 then
                            ChildContainer.CanvasPosition = Vector2.new(0, value5)
                        end

                        p1._postCycleCallbacks[v27] = nil
                    end
                end
            end
        end,
        ChildAdded = function(thisWidget, thisChild)
            local Content = thisWidget.Instance.WindowButton.Content

            if thisChild.type ~= "MenuBar" then
                return thisWidget.ChildContainer
            end

            local ChildContainer = thisWidget.ChildContainer

            thisChild.Instance.ZIndex = ChildContainer.ZIndex + 1
            thisChild.Instance.LayoutOrder = ChildContainer.LayoutOrder - 1

            return Content
        end,
        Discard = function(thisWidget2)
            if v8 == thisWidget2 then
                v8 = nil
                v7 = false
            end

            if v1 == thisWidget2 then
                v1 = nil
                v2 = false
            end

            if thisWidget == thisWidget2 then
                thisWidget = nil
                v4 = false
            end

            t1[thisWidget2.ID] = nil
            thisWidget2.Instance:Destroy()
            widgets.discardState(thisWidget2)
        end
    })
end
