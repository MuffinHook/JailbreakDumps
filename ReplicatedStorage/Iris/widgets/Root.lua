require(script.Parent.Parent.Types)

return function(Iris, p1)
    local n1 = 0

    Iris.WidgetConstructor("Root", {
        hasState = false,
        hasChildren = true,
        Args = {},
        Events = {},
        Generate = function(_)
            local Folder = Instance.new("Folder")

            Folder.Name = "Iris_Root"

            local UseScreenGUIs = Iris._config.UseScreenGUIs
            local ScreenGui

            if UseScreenGUIs then
                ScreenGui = Instance.new("ScreenGui")
                ScreenGui.ResetOnSpawn = false
                ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                ScreenGui.ScreenInsets = Iris._config.ScreenInsets
                ScreenGui.IgnoreGuiInset = Iris._config.IgnoreGuiInset
                ScreenGui.DisplayOrder = Iris._config.DisplayOrderOffset
            else
                ScreenGui = Instance.new("Frame")
                ScreenGui.AnchorPoint = Vector2.new(0.5, 0.5)
                ScreenGui.Position = UDim2.fromScale(0.5, 0.5)
                ScreenGui.Size = UDim2.fromScale(1, 1)
                ScreenGui.BackgroundTransparency = 1
                ScreenGui.ZIndex = Iris._config.DisplayOrderOffset
            end

            ScreenGui.Name = "PseudoWindowScreenGui"
            ScreenGui.Parent = Folder

            local UseScreenGUIs2 = Iris._config.UseScreenGUIs
            local ScreenGui2

            if UseScreenGUIs2 then
                ScreenGui2 = Instance.new("ScreenGui")
                ScreenGui2.ResetOnSpawn = false
                ScreenGui2.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                ScreenGui2.DisplayOrder = Iris._config.DisplayOrderOffset + 1024
                ScreenGui2.ScreenInsets = Iris._config.ScreenInsets
                ScreenGui2.IgnoreGuiInset = Iris._config.IgnoreGuiInset
            else
                ScreenGui2 = Instance.new("Frame")
                ScreenGui2.AnchorPoint = Vector2.new(0.5, 0.5)
                ScreenGui2.Position = UDim2.fromScale(0.5, 0.5)
                ScreenGui2.Size = UDim2.fromScale(1, 1)
                ScreenGui2.BackgroundTransparency = 1
                ScreenGui2.ZIndex = Iris._config.DisplayOrderOffset + 1024
            end

            ScreenGui2.Name = "PopupScreenGui"
            ScreenGui2.Parent = Folder

            local Frame = Instance.new("Frame")

            Frame.Name = "TooltipContainer"
            Frame.AutomaticSize = Enum.AutomaticSize.XY
            Frame.Size = UDim2.fromOffset(0, 0)
            Frame.BackgroundTransparency = 1
            Frame.BorderSizePixel = 0
            p1.UIListLayout(Frame, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.PopupBorderSize))
            Frame.Parent = ScreenGui2

            local Frame2 = Instance.new("Frame")

            Frame2.Name = "MenuBarContainer"
            Frame2.AutomaticSize = Enum.AutomaticSize.Y
            Frame2.Size = UDim2.fromScale(1, 0)
            Frame2.BackgroundTransparency = 1
            Frame2.BorderSizePixel = 0
            Frame2.Parent = ScreenGui2

            local Frame3 = Instance.new("Frame")

            Frame3.Name = "PseudoWindow"
            Frame3.AutomaticSize = Enum.AutomaticSize.XY
            Frame3.Size = UDim2.new(0, 0, 0, 0)
            Frame3.Position = UDim2.fromOffset(0, 22)
            Frame3.BackgroundTransparency = Iris._config.WindowBgTransparency
            Frame3.BackgroundColor3 = Iris._config.WindowBgColor
            Frame3.BorderSizePixel = Iris._config.WindowBorderSize
            Frame3.BorderColor3 = Iris._config.BorderColor
            Frame3.Selectable = false
            Frame3.SelectionGroup = true
            Frame3.SelectionBehaviorUp = Enum.SelectionBehavior.Stop
            Frame3.SelectionBehaviorDown = Enum.SelectionBehavior.Stop
            Frame3.SelectionBehaviorLeft = Enum.SelectionBehavior.Stop
            Frame3.SelectionBehaviorRight = Enum.SelectionBehavior.Stop
            Frame3.Visible = false
            p1.UIPadding(Frame3, Iris._config.WindowPadding)
            p1.UIListLayout(Frame3, Enum.FillDirection.Vertical, UDim.new(0, Iris._config.ItemSpacing.Y))
            Frame3.Parent = ScreenGui

            return Folder
        end,
        Update = function(thisWidget)
            if n1 > 0 then
                thisWidget.Instance.PseudoWindowScreenGui.PseudoWindow.Visible = true
            end
        end,
        Discard = function(thisWidget)
            n1 = 0
            thisWidget.Instance:Destroy()
        end,
        ChildAdded = function(thisWidget, thisChild)
            local Instance = thisWidget.Instance

            if thisChild.type == "Window" then
                return thisWidget.Instance
            end

            if thisChild.type == "Tooltip" then
                return Instance.PopupScreenGui.TooltipContainer
            end

            if thisChild.type == "MenuBar" then
                return Instance.PopupScreenGui.MenuBarContainer
            end

            local PseudoWindow = Instance.PseudoWindowScreenGui.PseudoWindow

            n1 += 1
            PseudoWindow.Visible = true

            return PseudoWindow
        end,
        ChildDiscarded = function(thisWidget, thisChild)
            if thisChild.type ~= "Window" and thisChild.type ~= "Tooltip" and thisChild.type ~= "MenuBar" then
                n1 -= 1

                if n1 == 0 then
                    thisWidget.Instance.PseudoWindowScreenGui.PseudoWindow.Visible = false
                end
            end
        end
    })
end
