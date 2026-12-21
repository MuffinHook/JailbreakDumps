local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Maid = require(ReplicatedStorage.Std.Maid)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local ActionButtonDefaults = require(script.Parent.Parent.ActionButtonDefaults)
local ActionButtonLayoutService = require(script.Parent.Parent.ActionButtonLayoutService)
local EditMode = Roact.PureComponent:extend("EditMode")
local color = Color3.fromRGB(98, 222, 253)
local color2 = Color3.new(0.2, 0.2, 0.2)
local color3 = Color3.new(0.1, 0.1, 0.1)
local color4 = Color3.fromRGB(100, 100, 100)
local color5 = Color3.fromRGB(235, 60, 0)
local color6 = Color3.fromRGB(134, 195, 81)
local color7 = Color3.fromRGB(235, 60, 0)

local function cloneLayout(props)
    return {
        x = props.x,
        y = props.y,
        size = props.size
    }
end

local function humanizeName(str)
    local v1 = str:gsub("(%l)(%u)", "%1 %2")

    return v1:sub(1, 1):upper() .. v1:sub(2)
end

local function actionButton(props)
    return createElement("TextButton", {
        AutoButtonColor = true,
        Text = "",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = props.color,
        Size = props.size,
        Position = props.position,
        AnchorPoint = props.anchorPoint,
        LayoutOrder = props.layoutOrder,
        ZIndex = props.zIndex or 1,
        [Roact.Event.Activated] = props.onClick
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.9,
            TextScaled = true,
            Size = props.titleSize or UDim2.new(0.85, 0, 0.7, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = props.title,
            FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = (props.zIndex or 1) + 1
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            })
        })
    })
end

function EditMode.init(self)
    self._maid = Maid.new()
    self._rootRef = Roact.createRef()

    local drafts = {}
    local configured = {}

    for _, button in ipairs(ActionButtonDefaults.buttons) do
        local layout = ActionButtonLayoutService.getLayout(button.name)

        if layout then
            configured[button.name] = true
            drafts[button.name] = {
                x = layout.x,
                y = layout.y,
                size = layout.size
            }
        else
            local name = button.name
            local spawnLayout = ActionButtonLayoutService.getSpawnLayout(button.name)

            drafts[name] = {
                x = spawnLayout.x,
                y = spawnLayout.y,
                size = spawnLayout.size
            }
        end
    end

    self:setState({
        selectedName = nil,
        baseline = nil,
        hoveredListName = nil,
        drafts = drafts,
        configured = configured
    })
end

function EditMode._getDraft(self, p4)
    return self.state.drafts[p4]
end

function EditMode._inputToNormalized(self, input)
    local value = self._rootRef:getValue()
    local AbsolutePosition, v2

    if value then
        AbsolutePosition = value.AbsolutePosition
        v2 = value.AbsoluteSize
    else
        AbsolutePosition = Vector2.zero
        v2 = workspace.CurrentCamera.ViewportSize
    end

    if v2.X <= 0 or v2.Y <= 0 then
        return 0.5, 0.5
    end

    return (input.Position.X - AbsolutePosition.X) / v2.X, (input.Position.Y - AbsolutePosition.Y) / v2.Y
end

function EditMode._beginDrag(self, input, draft)
    local v3, v4 = self:_inputToNormalized(input)

    self._dragOffsetX = v3 - draft.x
    self._dragOffsetY = v4 - draft.y
    self._dragging = true
end

function EditMode._setDraft(self, selectedName, p8)
    local drafts = TableUtils.deepCopy(self.state.drafts)

    drafts[selectedName] = ActionButtonDefaults.clampLayout(p8)
    self:setState({
        drafts = drafts
    })
end

function EditMode._deselect(self)
    self:setState({
        selectedName = Roact.None,
        baseline = Roact.None
    })
end

function EditMode._cancel(self)
    local selectedName = self.state.selectedName

    if not selectedName or not self.state.baseline then
        self:_deselect()
    else
        local drafts = TableUtils.deepCopy(self.state.drafts)
        local baseline = self.state.baseline

        drafts[selectedName] = {
            x = baseline.x,
            y = baseline.y,
            size = baseline.size
        }
        self:setState({
            drafts = drafts,
            selectedName = Roact.None,
            baseline = Roact.None
        })
    end
end

function EditMode._set(self)
    local selectedName = self.state.selectedName

    if not selectedName then
        return
    end

    local draft = self:_getDraft(selectedName)

    ActionButtonLayoutService.setLayout(selectedName, draft)

    local configured = TableUtils.deepCopy(self.state.configured)

    configured[selectedName] = true
    self:setState({
        configured = configured,
        selectedName = Roact.None,
        baseline = Roact.None
    })
end

function EditMode._resetSelected(self)
    local selectedName = self.state.selectedName

    if not selectedName then
        return
    end

    local spawnLayout = ActionButtonLayoutService.getSpawnLayout(selectedName)
    local drafts = TableUtils.deepCopy(self.state.drafts)

    drafts[selectedName] = {
        x = spawnLayout.x,
        y = spawnLayout.y,
        size = spawnLayout.size
    }

    local configured = TableUtils.deepCopy(self.state.configured)

    configured[selectedName] = nil
    self:setState({
        drafts = drafts,
        configured = configured,
        selectedName = Roact.None,
        baseline = Roact.None
    })
    ActionButtonLayoutService.clearLayout(selectedName)
end

function EditMode._nudgeSize(self, p14)
    local selectedName = self.state.selectedName

    if not selectedName then
        return
    end

    local draft = self:_getDraft(selectedName)
    local t1 = {
        x = draft.x,
        y = draft.y,
        size = draft.size
    }

    t1.size += p14
    self:_setDraft(selectedName, t1)
end

function EditMode._isConfigured(self, name)
    return self.state.configured[name] == true
end

function EditMode._shouldShowPlaceholder(self, name)
    return self.state.selectedName == name or self:_isConfigured(name)
end

function EditMode.didMount(self)
    self._maid:GiveTask(UserInputService.InputChanged:Connect(function(input)
        if not self._dragging
            or not self.state.selectedName
            or input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end

        local x, y = self:_inputToNormalized(input)

        x -= self._dragOffsetX or 0
        y -= self._dragOffsetY or 0

        local draft = self:_getDraft(self.state.selectedName)
        local t2 = {
            x = draft.x,
            y = draft.y,
            size = draft.size
        }

        t2.x = x
        t2.y = y
        self:_setDraft(self.state.selectedName, ActionButtonDefaults.clampLayout(t2))
    end))
    self._maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            self._dragging = false
            self._dragOffsetX = nil
            self._dragOffsetY = nil
        end
    end))
end

function EditMode.willUnmount(self)
    self._maid:Destroy()
end

function EditMode._renderListItem(self, button)
    local v5 = self.state.selectedName == button.name
    local v6 = self.state.hoveredListName == button.name
    local v7 = self:_isConfigured(button.name)
    local v8 = v5 or v6
    local v9 = button.name:gsub("(%l)(%u)", "%1 %2")
    local v10 = v9:sub(1, 1):upper() .. v9:sub(2)

    return createElement("TextButton", {
        BackgroundTransparency = if v8 then 0 else 1,
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = v5 and color or color2,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 36),
        LayoutOrder = button.order,
        [Roact.Event.MouseEnter] = function()
            self:setState({
                hoveredListName = button.name
            })
        end,
        [Roact.Event.MouseLeave] = function()
            if self.state.hoveredListName == button.name then
                self:setState({
                    hoveredListName = Roact.None
                })
            end
        end,
        [Roact.Event.Activated] = function()
            if v5 then
                return
            end

            local drafts = TableUtils.deepCopy(self.state.drafts)

            if self.state.selectedName and self.state.baseline then
                local selectedName = self.state.selectedName
                local baseline = self.state.baseline

                drafts[selectedName] = {
                    x = baseline.x,
                    y = baseline.y,
                    size = baseline.size
                }
            end

            local t3 = {
                drafts = drafts,
                selectedName = button.name
            }
            local draft = drafts[button.name]

            t3.baseline = {
                x = draft.x,
                y = draft.y,
                size = draft.size
            }
            self:setState(t3)
        end
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            Size = UDim2.new(1, -16, 0.7, 0),
            Position = UDim2.new(0, 8, 0.5, 0),
            AnchorPoint = Vector2.new(0, 0.5),
            Text = v7 and v10 .. " *" or v10,
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = v5 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1),
            TextXAlignment = Enum.TextXAlignment.Left
        })
    })
end

function EditMode._renderPlaceholder(self, button)
    local draft = self:_getDraft(button.name)
    local v11 = self.state.selectedName == button.name
    local v12 = self.state.selectedName == nil
    local v13 = self.state.selectedName ~= nil and not v11
    local ViewportSize = workspace.CurrentCamera.ViewportSize
    local v14 = math.min(ViewportSize.X, ViewportSize.Y)
    local v15 = draft.size * v14
    local v16 = button.name:gsub("(%l)(%u)", "%1 %2")
    local text = v16:sub(1, 1):upper() .. v16:sub(2)

    return createElement("TextButton", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = if v13 then 0.85 else 0.45,
        Size = UDim2.fromOffset(v15, v15),
        Position = UDim2.fromScale(draft.x, draft.y),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Text = "",
        Active = v11 or v12,
        ZIndex = if v11 then 20 else 10,
        [Roact.Event.InputBegan] = function(_, input)
            if input.UserInputType ~= Enum.UserInputType.Touch
                and input.UserInputType ~= Enum.UserInputType.MouseButton1 then
                return
            end

            if v12 then
                self:setState({
                    selectedName = button.name,
                    baseline = {
                        x = draft.x,
                        y = draft.y,
                        size = draft.size
                    }
                })
            elseif v11 then
                self:_beginDrag(input, draft)
            end
        end
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 0.7,
            TextScaled = true,
            Size = UDim2.new(0.85, 0, 0.45, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = text,
            Font = Enum.Font.LuckiestGuy,
            TextColor3 = Color3.new(1, 1, 1),
            TextTransparency = if v13 then 0.7 else 0,
            ZIndex = if v11 then 21 else 11
        }, {
            UIStroke = createElement("UIStroke", {
                Thickness = 1,
                Color = Color3.new(0, 0, 0),
                Transparency = if v13 then 0.7 else 0
            })
        }),
        SizeControls = v11 and createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 21,
            Size = UDim2.new(1.4, 0, 0.45, 0),
            Position = UDim2.new(0.5, 0, 0, -8),
            AnchorPoint = Vector2.new(0.5, 1)
        }, {
            Layout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0.08, 0)
            }),
            Minus = actionButton({
                title = "-",
                zIndex = 22,
                color = color4,
                size = UDim2.new(0.45, 0, 1, 0),
                titleSize = UDim2.new(1.4, 0, 1.4, 0),
                onClick = function()
                    self:_nudgeSize(-ActionButtonDefaults.SIZE_STEP)
                end
            }),
            Plus = actionButton({
                title = "+",
                zIndex = 22,
                color = color4,
                size = UDim2.new(0.45, 0, 1, 0),
                titleSize = UDim2.new(1.4, 0, 1.4, 0),
                onClick = function()
                    self:_nudgeSize(ActionButtonDefaults.SIZE_STEP)
                end
            })
        }) or nil
    })
end

function EditMode.render(self)
    local t4 = {}
    local placeholdersChildren = {}

    for _, button in ipairs(ActionButtonDefaults.buttons) do
        t4[button.name] = self:_renderListItem(button)

        if self:_shouldShowPlaceholder(button.name) then
            placeholdersChildren[button.name] = self:_renderPlaceholder(button)
        end
    end

    return createElement("Frame", {
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.35,
        Size = UDim2.fromScale(1, 1),
        ZIndex = 100,
        [Roact.Ref] = self._rootRef
    }, {
        ListPanel = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            ZIndex = 101,
            BackgroundColor3 = color3,
            Size = UDim2.new(0.22, 0, 0.7, 0),
            Position = UDim2.new(0.02, 0, 0.15, 0)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Scroll = createElement(
                "ScrollingFrame",
                {
                    BackgroundTransparency = 1,
                    ScrollBarThickness = 4,
                    BorderSizePixel = 0,
                    ZIndex = 102,
                    Size = UDim2.new(1, -12, 1, -12),
                    Position = UDim2.new(0, 6, 0, 6),
                    CanvasSize = UDim2.new(0, 0, 0, #ActionButtonDefaults.buttons * 42)
                },
                Dictionary.merge({
                    Layout = createElement("UIListLayout", {
                        Padding = UDim.new(0, 6),
                        SortOrder = Enum.SortOrder.LayoutOrder
                    })
                }, t4)
            )
        }),
        CloseUnderList = createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 102,
            Size = UDim2.new(0.22, 0, 0, 52),
            Position = UDim2.new(0.02, 0, 0.85, 8),
            AnchorPoint = Vector2.new(0, 0)
        }, {
            Button = actionButton({
                title = "EXIT",
                zIndex = 103,
                color = color7,
                size = UDim2.new(1, 0, 1, -8),
                onClick = function()
                    ActionButtonLayoutService.exitEditMode()
                end
            })
        }),
        Placeholders = createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 100,
            Size = UDim2.fromScale(1, 1)
        }, placeholdersChildren),
        BottomBar = self.state.selectedName and createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 110,
            Size = UDim2.new(0.55, 0, 0.08, 0),
            Position = UDim2.new(0.5, 0, 0.94, 0),
            AnchorPoint = Vector2.new(0.5, 0.5)
        }, {
            Layout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0.03, 0)
            }),
            Cancel = actionButton({
                title = "CANCEL",
                zIndex = 111,
                color = color4,
                size = UDim2.new(0.3, 0, 1, 0),
                onClick = function()
                    self:_cancel()
                end
            }),
            Reset = actionButton({
                title = "REMOVE",
                zIndex = 111,
                color = color5,
                size = UDim2.new(0.3, 0, 1, 0),
                onClick = function()
                    self:_resetSelected()
                end
            }),
            Set = actionButton({
                title = "SET",
                zIndex = 111,
                color = color6,
                size = UDim2.new(0.3, 0, 1, 0),
                onClick = function()
                    self:_set()
                end
            })
        }) or nil
    })
end

return EditMode
