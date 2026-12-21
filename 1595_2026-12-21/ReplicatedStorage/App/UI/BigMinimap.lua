local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local Maid = require(ReplicatedStorage.Std.Maid)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local MinimapUtils = require(script.Parent.MinimapUtils)
local Minimap = require(script.Parent.Minimap)
local BigMinimap = Roact.PureComponent:extend("BigMinimap")

BigMinimap.defaultProps = {
    visible = true,
    mapScale = 1
}

function BigMinimap.init(self)
    self.horizontalRef = Roact.createRef()
    self.verticalRef = Roact.createRef()
    self.maid = Maid.new()

    if self.props.containerSize then
        local containerSize = self.props.containerSize
        local updateContainerSize = self.props.updateContainerSize

        self.containerSize = containerSize
        self.updateContainerSize = updateContainerSize
    else
        self.containerSize, self.updateContainerSize = Roact.createBinding(Vector2.new(512, 512))
    end

    if self.props.containerRef then
        self.containerRef = self.props.containerRef
    else
        self.containerRef = Roact.createRef()
    end

    self:setState({
        crossHairEnabled = false,
        inputType = Enum.UserInputType.Keyboard
    })
    self.x = 0
    self.y = 0
end

function BigMinimap.render(self)
    if not self.props.visible then
        return
    end

    return createElement(
        Minimap,
        Dictionary.merge(self.props, {
            containerSize = self.containerSize,
            updateContainerSize = self.updateContainerSize,
            containerRef = self.containerRef,
            containerChildren = {
                LineHorizontal = createElement("Frame", {
                    BackgroundTransparency = 0,
                    Size = UDim2.new(1, 0, 0, 2),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 1,
                    BorderColor3 = Color3.new(0.4, 0.4, 0.4),
                    ZIndex = 4,
                    Visible = self.state.crossHairEnabled,
                    [Roact.Ref] = self.horizontalRef
                }),
                LineVertical = createElement("Frame", {
                    BackgroundTransparency = 0,
                    Size = UDim2.new(0, 2, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 1,
                    BorderColor3 = Color3.new(0.4, 0.4, 0.4),
                    ZIndex = 4,
                    Visible = self.state.crossHairEnabled,
                    [Roact.Ref] = self.verticalRef
                })
            }
        }),
        {
            Buttons = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0.05, 0),
                Position = UDim2.new(0, 0, 1, 4)
            }, {
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 4)
                }),
                Waypoint = createElement("TextButton", {
                    BackgroundColor3 = self.props.color,
                    Size = UDim2.new(1, 0, 1, 0),
                    Text = "",
                    LayoutOrder = 1,
                    Selectable = true,
                    [Roact.Event.Activated] = function()
                        if #self.props.waypoints == 0 then
                            self:setState({
                                crossHairEnabled = true
                            })

                            if self.state.inputType == Enum.UserInputType.Gamepad1 then
                                GuiService.SelectedObject = nil

                                local AbsoluteSize = self.containerRef:getValue().AbsoluteSize

                                self:_setXY(AbsoluteSize.X * 0.5, AbsoluteSize.Y * 0.5)
                            end
                        else
                            self.props.onSetWaypoint(nil)
                        end
                    end
                }, {
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        LineHeight = 0.7,
                        TextScaled = true,
                        ZIndex = 10,
                        Size = UDim2.new(0.9, 0, 0.9, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = if #self.props.waypoints == 0 then "Add Waypoint" else "Remove Waypoint",
                        Font = Enum.Font.LuckiestGuy,
                        TextXAlignment = Enum.TextXAlignment.Center,
                        TextYAlignment = Enum.TextYAlignment.Center,
                        TextColor3 = Color3.fromRGB(255, 255, 255)
                    }),
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 8
                    }),
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0.25, 0)
                    })
                })
            })
        }
    )
end

function BigMinimap._setXY(self, x, y)
    local AbsoluteSize = self.containerRef:getValue().AbsoluteSize

    self.x = math.clamp(x, 0, AbsoluteSize.X)
    self.y = math.clamp(y, 0, AbsoluteSize.Y)

    local value = self.horizontalRef:getValue()
    local value2 = self.verticalRef:getValue()

    if self.state.crossHairEnabled then
        value.Position = UDim2.new(0, 0, 0, self.y)
        value2.Position = UDim2.new(0, self.x, 0, 0)
    end
end

function BigMinimap._hookVisible(self, visible)
    if visible then
        local maid = Maid.new()

        self.maid.visibleMaid = maid

        local GuiInset = GuiService:GetGuiInset()

        maid:GiveTask(RunService.Heartbeat:Connect(function()
            local value = self.containerRef:getValue()

            if self.state.inputType == Enum.UserInputType.Keyboard then
                local v1 = UserInputService:GetMouseLocation() - GuiInset
                local AbsolutePosition = value.AbsolutePosition
                local x = v1.X - AbsolutePosition.X
                local y = v1.Y - AbsolutePosition.Y

                self:_setXY(x, y)
            end
        end))
        maid:GiveTask(UserInputService.InputBegan:Connect(function(input)
            if not self.state.crossHairEnabled then
                return
            end

            if input.UserInputType ~= Enum.UserInputType.MouseButton1
                and input.UserInputType ~= Enum.UserInputType.Touch
                and (input.UserInputType ~= Enum.UserInputType.Gamepad1 or input.KeyCode ~= Enum.KeyCode.ButtonA) then
                return
            end

            local value = self.containerRef:getValue()
            local AbsoluteSize = value.AbsoluteSize

            if input.UserInputType == Enum.UserInputType.Touch then
                local AbsolutePosition = value.AbsolutePosition

                self.x = input.Position.X - AbsolutePosition.X
                self.y = input.Position.Y - AbsolutePosition.Y
            end

            local x = self.x
            local y = self.y

            if x < 0 or y < 0 or AbsoluteSize.X < x or AbsoluteSize.Y < y then
                return
            end

            local v2, z = MinimapUtils.computeWorldXY(
                x,
                y,
                self.props.worldPosition:getValue(),
                self.containerSize:getValue(),
                self.props.mapWorldWidth,
                self.props.mapWorldHeight,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapImageWidth,
                self.props.mapImageHeight,
                self.props.mapScale
            )

            if self.props.onSetWaypoint then
                self.props.onSetWaypoint((Vector3.new(v2, 50, z)))
            end

            if self.props.onToggle then
                self.props.onToggle(false)
            end

            self:setState({
                crossHairEnabled = false
            })
        end))
    else
        self.maid.visibleMaid = nil
    end
end

function BigMinimap.didMount(self)
    local function updateInputType()
        local LastInputType = UserInputService:GetLastInputType()

        if (LastInputType == Enum.UserInputType.Gamepad1
            or LastInputType == Enum.UserInputType.Keyboard
            or LastInputType == Enum.UserInputType.Touch) and self.state.inputType ~= LastInputType then
            self:setState({
                inputType = LastInputType
            })
        end
    end

    updateInputType()
    self.maid:GiveTask(UserInputService.LastInputTypeChanged:Connect(updateInputType))
end

function BigMinimap.didUpdate(self, prevProps, prevState)
    if self.state.crossHairEnabled ~= prevState.crossHairEnabled then
        self:_hookGamepad(self.state.crossHairEnabled)
    end

    if self.props.visible ~= prevProps.visible then
        self:_hookVisible(self.props.visible)
    end
end

function BigMinimap._hookGamepad(self, crossHairEnabled)
    if crossHairEnabled then
        ContextActionService:BindActionAtPriority("sinkThumb1", function()
            return Enum.ContextActionResult.Sink
        end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Thumbstick1)
        ContextActionService:BindActionAtPriority("sinkJump", function()
            return Enum.ContextActionResult.Sink
        end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.ButtonA)

        local input

        self.maid.selectionDragListen = UserInputService.InputChanged:Connect(function(input2)
            if input2.UserInputType == Enum.UserInputType.Gamepad1 and input2.KeyCode == Enum.KeyCode.Thumbstick1 then
                input = input2
            end
        end)
        self.maid.dragHeartbeat = RunService.Heartbeat:Connect(function(_)
            if input then
                local X = input.Position.X
                local Y = input.Position.Y

                if math.abs(X) > 0.1 or math.abs(Y) > 0.1 then
                    self:_setXY(self.x + X * 10, self.y - Y * 10, true)
                end
            end
        end)
    else
        ContextActionService:UnbindAction("sinkThumb1")
        ContextActionService:UnbindAction("sinkJump")
        self.maid.selectionDragListen = nil
        self.maid.dragHeartbeat = nil
    end
end

function BigMinimap.willUnmount(self)
    self:_hookGamepad(false)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        labels = state.minimapLabels,
        waypoints = state.minimapWaypoints,
        points = state.minimapPoints,
        circles = state.minimapCircles
    }
end, function(dispatch)
    return {
        onSetWaypoint = function(p11)
            if p11 then
                if MinimapService._addWaypointRemote then
                    MinimapService._addWaypointRemote:FireServer(p11.X, p11.Z)
                end
            else
                dispatch({
                    type = "removeWaypointCurrent"
                })
            end
        end
    }
end)(BigMinimap)
