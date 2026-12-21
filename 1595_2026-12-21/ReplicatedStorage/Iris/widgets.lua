require(script.Parent.Types)
local t1 = {}

return function(p1)
    t1.GuiService = game:GetService("GuiService")
    t1.RunService = game:GetService("RunService")
    t1.UserInputService = game:GetService("UserInputService")
    t1.ContextActionService = game:GetService("ContextActionService")
    t1.TextService = game:GetService("TextService")
    t1.ICONS = {
        BLANK_SQUARE = "rbxasset://textures/SurfacesDefault.png",
        RIGHT_POINTING_TRIANGLE = "rbxasset://textures/DeveloperFramework/button_arrow_right.png",
        DOWN_POINTING_TRIANGLE = "rbxasset://textures/DeveloperFramework/button_arrow_down.png",
        MULTIPLICATION_SIGN = "rbxasset://textures/AnimationEditor/icon_close.png",
        BOTTOM_RIGHT_CORNER = "rbxasset://textures/ui/InspectMenu/gr-item-selector-triangle.png",
        CHECK_MARK = "rbxasset://textures/AnimationEditor/icon_checkmark.png",
        BORDER = "rbxasset://textures/ui/InspectMenu/gr-item-selector.png",
        ALPHA_BACKGROUND_TEXTURE = "rbxasset://textures/meshPartFallback.png",
        UNKNOWN_TEXTURE = "rbxasset://textures/ui/GuiImagePlaceholder.png"
    }
    t1.IS_STUDIO = t1.RunService:IsStudio()

    function t1.getTime()
        if t1.IS_STUDIO then
            return os.clock()
        end

        return time()
    end

    t1.GuiOffset = if p1._config.IgnoreGuiInset then -t1.GuiService:GetGuiInset() else Vector2.zero
    t1.MouseOffset = if p1._config.IgnoreGuiInset then Vector2.zero else t1.GuiService:GetGuiInset()

    local connection

    connection = t1.GuiService:GetPropertyChangedSignal("TopbarInset"):Once(function()
        t1.MouseOffset = if p1._config.IgnoreGuiInset then Vector2.zero else t1.GuiService:GetGuiInset()
        t1.GuiOffset = if p1._config.IgnoreGuiInset then -t1.GuiService:GetGuiInset() else Vector2.zero
        connection:Disconnect()
    end)
    task.delay(5, function()
        connection:Disconnect()
    end)

    function t1.getMouseLocation()
        return t1.UserInputService:GetMouseLocation() - t1.MouseOffset
    end

    function t1.isPosInsideRect(rect: Vector2, p2: Vector2, p3: Vector2)
        return rect.X >= p2.X and rect.X <= p3.X and rect.Y >= p2.Y and rect.Y <= p3.Y
    end

    function t1.findBestWindowPosForPopup(p4: Vector2, p5: Vector2, p6: Vector2, p7: Vector2)
        if p4.X + p5.X + 20 > p7.X then
            if p4.Y + p5.Y + 20 > p7.Y then
                p4 += Vector2.new(0, -(20 + p5.Y))
            else
                p4 += Vector2.new(0, 20)
            end
        else
            p4 += Vector2.new(20)
        end

        return Vector2.new(
            math.max(math.min(p4.X + p5.X, p7.X) - p5.X, p6.X),
            (math.max(math.min(p4.Y + p5.Y, p7.Y) - p5.Y, p6.Y))
        )
    end

    function t1.getScreenSizeForWindow(window)
        if window.Instance:IsA("GuiBase2d") then
            return window.Instance.AbsoluteSize
        end

        local InstanceParent = window.Instance.Parent

        if InstanceParent:IsA("GuiBase2d") or InstanceParent.Parent:IsA("GuiBase2d") then
            return InstanceParent.AbsoluteSize
        end

        return workspace.CurrentCamera.ViewportSize
    end

    function t1.extend(p8, p9)
        local v1 = table.clone(p8)

        for key, value in p9 do
            v1[key] = value
        end

        return v1
    end

    function t1.UIPadding(parent, framePadding: Vector2)
        local UIPadding = Instance.new("UIPadding")

        UIPadding.PaddingLeft = UDim.new(0, framePadding.X)
        UIPadding.PaddingRight = UDim.new(0, framePadding.X)
        UIPadding.PaddingTop = UDim.new(0, framePadding.Y)
        UIPadding.PaddingBottom = UDim.new(0, framePadding.Y)
        UIPadding.Parent = parent

        return UIPadding
    end

    function t1.UIListLayout(parent, fillDirection, padding: UDim)
        local UIListLayout = Instance.new("UIListLayout")

        UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
        UIListLayout.Padding = padding
        UIListLayout.FillDirection = fillDirection
        UIListLayout.Parent = parent

        return UIListLayout
    end

    function t1.UIStroke(parent, thickness: number, color: Color3, transparency: number)
        local UIStroke = Instance.new("UIStroke")

        UIStroke.Thickness = thickness
        UIStroke.Color = color
        UIStroke.Transparency = transparency
        UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        UIStroke.LineJoinMode = Enum.LineJoinMode.Round
        UIStroke.Parent = parent

        return UIStroke
    end

    function t1.UICorner(parent, frameRounding: number?)
        local UICorner = Instance.new("UICorner")
        local v2 = if frameRounding then 0 else 1

        UICorner.CornerRadius = UDim.new(v2, frameRounding or 0)
        UICorner.Parent = parent

        return UICorner
    end

    function t1.UISizeConstraint(parent, p10: Vector2?, p11: Vector2?)
        local UISizeConstraint = Instance.new("UISizeConstraint")

        UISizeConstraint.MinSize = p10 or UISizeConstraint.MinSize
        UISizeConstraint.MaxSize = p11 or UISizeConstraint.MaxSize
        UISizeConstraint.Parent = parent

        return UISizeConstraint
    end

    function t1.applyTextStyle(p12)
        p12.FontFace = p1._config.TextFont
        p12.TextSize = p1._config.TextSize
        p12.TextColor3 = p1._config.TextColor
        p12.TextTransparency = p1._config.TextTransparency
        p12.TextXAlignment = Enum.TextXAlignment.Left
        p12.TextYAlignment = Enum.TextYAlignment.Center
        p12.RichText = p1._config.RichText
        p12.TextWrapped = p1._config.TextWrapped
        p12.AutoLocalize = false
    end

    function t1.applyInteractionHighlights(p13: string, p14, p15, p16: table)
        local v3 = false

        t1.applyMouseEnter(p14, function()
            p15[p13 .. "Color3"] = p16.HoveredColor
            p15[p13 .. "Transparency"] = p16.HoveredTransparency
            v3 = false
        end)
        t1.applyMouseLeave(p14, function()
            p15[p13 .. "Color3"] = p16.Color
            p15[p13 .. "Transparency"] = p16.Transparency
            v3 = true
        end)
        t1.applyInputBegan(p14, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Gamepad1 then
                return
            end

            p15[p13 .. "Color3"] = p16.ActiveColor
            p15[p13 .. "Transparency"] = p16.ActiveTransparency
        end)
        t1.applyInputEnded(p14, function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Gamepad1
                or v3 then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                p15[p13 .. "Color3"] = p16.HoveredColor
                p15[p13 .. "Transparency"] = p16.HoveredTransparency
            end

            if input.UserInputType == Enum.UserInputType.Gamepad1 then
                p15[p13 .. "Color3"] = p16.Color
                p15[p13 .. "Transparency"] = p16.Transparency
            end
        end)
        p14.SelectionImageObject = p1.SelectionImageObject
    end

    function t1.applyInteractionHighlightsWithMultiHighlightee(p17: string, p18, p19: table)
        local v4 = false

        t1.applyMouseEnter(p18, function()
            for _, value in p19 do
                value[1][p17 .. "Color3"] = value[2].HoveredColor
                value[1][p17 .. "Transparency"] = value[2].HoveredTransparency
                v4 = false
            end
        end)
        t1.applyMouseLeave(p18, function()
            for _, value in p19 do
                value[1][p17 .. "Color3"] = value[2].Color
                value[1][p17 .. "Transparency"] = value[2].Transparency
                v4 = true
            end
        end)
        t1.applyInputBegan(p18, function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Gamepad1 then
                for _, value in p19 do
                    value[1][p17 .. "Color3"] = value[2].ActiveColor
                    value[1][p17 .. "Transparency"] = value[2].ActiveTransparency
                end
            end
        end)
        t1.applyInputEnded(p18, function(input)
            if not (input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Gamepad1 or v4) then
                for _, value in p19 do
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        value[1][p17 .. "Color3"] = value[2].HoveredColor
                        value[1][p17 .. "Transparency"] = value[2].HoveredTransparency
                    end

                    if input.UserInputType == Enum.UserInputType.Gamepad1 then
                        value[1][p17 .. "Color3"] = value[2].Color
                        value[1][p17 .. "Transparency"] = value[2].Transparency
                    end
                end
            end
        end)
        p18.SelectionImageObject = p1.SelectionImageObject
    end

    function t1.applyFrameStyle(parent, p20: boolean?, p21: boolean?)
        local FrameBorderSize = p1._config.FrameBorderSize
        local FrameRounding = p1._config.FrameRounding

        parent.BorderSizePixel = 0

        if FrameBorderSize > 0 then
            t1.UIStroke(parent, FrameBorderSize, p1._config.BorderColor, p1._config.BorderTransparency)
        end

        if FrameRounding > 0 and not p21 then
            t1.UICorner(parent, FrameRounding)
        end

        if not p20 then
            t1.UIPadding(parent, p1._config.FramePadding)
        end
    end

    function t1.applyButtonClick(button, callback: (...any) -> ...any)
        button.MouseButton1Click:Connect(function()
            callback()
        end)
    end

    function t1.applyButtonDown(button, callback: (...any) -> ...any)
        button.MouseButton1Down:Connect(function(x: number, y: number)
            local v5 = Vector2.new(x, y) - t1.MouseOffset

            callback(v5.X, v5.Y)
        end)
    end

    function t1.applyMouseEnter(p22, callback: (...any) -> ...any)
        p22.MouseEnter:Connect(function(x: number, y: number)
            local v6 = Vector2.new(x, y) - t1.MouseOffset

            callback(v6.X, v6.Y)
        end)
    end

    function t1.applyMouseMoved(p23, callback: (...any) -> ...any)
        p23.MouseMoved:Connect(function(x: number, y: number)
            local v7 = Vector2.new(x, y) - t1.MouseOffset

            callback(v7.X, v7.Y)
        end)
    end

    function t1.applyMouseLeave(p24, callback: (...any) -> ...any)
        p24.MouseLeave:Connect(function(x: number, y: number)
            local v8 = Vector2.new(x, y) - t1.MouseOffset

            callback(v8.X, v8.Y)
        end)
    end

    function t1.applyInputBegan(p25, callback: (...any) -> ...any)
        p25.InputBegan:Connect(function(...)
            callback(...)
        end)
    end

    function t1.applyInputEnded(p26, callback: (...any) -> ...any)
        p26.InputEnded:Connect(function(...)
            callback(...)
        end)
    end

    function t1.discardState(p27)
        for _, value in p27.state do
            value.ConnectedWidgets[p27.ID] = nil
        end
    end

    function t1.registerEvent(p28: string, callback: (...any) -> ...any)
        table.insert(p1._initFunctions, function()
            table.insert(p1._connections, t1.UserInputService[p28]:Connect(callback))
        end)
    end

    t1.EVENTS = {
        hover = function(callback: (...any) -> ...any)
            return {
                Init = function(p29)
                    local v9 = callback(p29)

                    t1.applyMouseEnter(v9, function()
                        p29.isHoveredEvent = true
                    end)
                    t1.applyMouseLeave(v9, function()
                        p29.isHoveredEvent = false
                    end)
                    p29.isHoveredEvent = false
                end,
                Get = function(p30)
                    return p30.isHoveredEvent
                end
            }
        end,
        click = function(callback: (...any) -> ...any)
            return {
                Init = function(p31)
                    local button = callback(p31)

                    p31.lastClickedTick = -1
                    t1.applyButtonClick(button, function()
                        p31.lastClickedTick = p1._cycleTick + 1
                    end)
                end,
                Get = function(p32)
                    return p32.lastClickedTick == p1._cycleTick
                end
            }
        end,
        rightClick = function(callback: (...any) -> ...any)
            return {
                Init = function(p33)
                    local v10 = callback(p33)

                    p33.lastRightClickedTick = -1
                    v10.MouseButton2Click:Connect(function()
                        p33.lastRightClickedTick = p1._cycleTick + 1
                    end)
                end,
                Get = function(p34)
                    return p34.lastRightClickedTick == p1._cycleTick
                end
            }
        end,
        doubleClick = function(callback: (...any) -> ...any)
            return {
                Init = function(p35)
                    local button = callback(p35)

                    p35.lastClickedTime = -1
                    p35.lastClickedPosition = Vector2.zero
                    p35.lastDoubleClickedTick = -1
                    t1.applyButtonDown(button, function(x: number, y: number)
                        local time = t1.getTime()

                        if time - p35.lastClickedTime < p1._config.MouseDoubleClickTime
                            and (Vector2.new(x, y) - p35.lastClickedPosition).Magnitude < p1._config.MouseDoubleClickMaxDist then
                            p35.lastDoubleClickedTick = p1._cycleTick + 1
                        else
                            p35.lastClickedTime = time
                            p35.lastClickedPosition = Vector2.new(x, y)
                        end
                    end)
                end,
                Get = function(p36)
                    return p36.lastDoubleClickedTick == p1._cycleTick
                end
            }
        end,
        ctrlClick = function(callback: (...any) -> ...any)
            return {
                Init = function(p37)
                    local button = callback(p37)

                    p37.lastCtrlClickedTick = -1
                    t1.applyButtonClick(button, function()
                        if t1.UserInputService:IsKeyDown(Enum.KeyCode.LeftControl)
                            or t1.UserInputService:IsKeyDown(Enum.KeyCode.RightControl) then
                            p37.lastCtrlClickedTick = p1._cycleTick + 1
                        end
                    end)
                end,
                Get = function(p38)
                    return p38.lastCtrlClickedTick == p1._cycleTick
                end
            }
        end
    }
    p1._utility = t1
    require(script.Root)(p1, t1)
    require(script.Window)(p1, t1)
    require(script.Menu)(p1, t1)
    require(script.Format)(p1, t1)
    require(script.Text)(p1, t1)
    require(script.Button)(p1, t1)
    require(script.Checkbox)(p1, t1)
    require(script.RadioButton)(p1, t1)
    require(script.Image)(p1, t1)
    require(script.Tree)(p1, t1)
    require(script.Tab)(p1, t1)
    require(script.Input)(p1, t1)
    require(script.Combo)(p1, t1)
    require(script.Plot)(p1, t1)
    require(script.Table)(p1, t1)
end
