local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local RunService = game:GetService("RunService")
require(ReplicatedStorage.App.MinimapConsts)
local Roact = require(ReplicatedStorage.Roact)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement
local MinimapUtils = require(script.Parent.MinimapUtils)
local Minimap = Roact.PureComponent:extend("Minimap")

Minimap.defaultProps = {
    visible = true,
    open = true,
    mapScale = 1,
    showToggleButton = true,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function Minimap.init(self)
    self._maid = Maid.new()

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
        trackVisible = false
    })
end

local function makeMinimap(self, p3, mapImageId, zIndex, p4, backgroundTransparency)
    return createElement("ImageLabel", {
        Image = ("rbxassetid://%d"):format(mapImageId),
        ImageColor3 = self.props.mapImageColor3,
        BackgroundTransparency = backgroundTransparency,
        Position = p3:map(function(p5)
            local v1, v2, v3 = MinimapUtils.computeOffsetXY(
                p5[2],
                p5[1],
                self.props.mapWorldWidth,
                self.props.mapWorldHeight,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapImageWidth * p4,
                self.props.mapImageHeight * p4,
                self.props.mapScale
            )

            if not v1 then
                return UDim2.new(0, 0, 0, 0)
            end

            return UDim2.new(0, -v2, 0, -v3)
        end),
        Size = p3:map(function(p6)
            local v4, _, _, v5 = MinimapUtils.computeOffsetXY(
                p6[2],
                p6[1],
                self.props.mapWorldWidth,
                self.props.mapWorldHeight,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapImageWidth * p4,
                self.props.mapImageHeight * p4,
                self.props.mapScale
            )

            if not v4 then
                return UDim2.new(1, 0, 1, 0)
            end

            local xOffset = self.props.mapImageWidth * p4 * v5
            local yOffset = self.props.mapImageHeight * p4 * v5

            return UDim2.new(0, xOffset, 0, yOffset)
        end),
        ImageRectSize = p3:map(function(p7)
            local v6, _, _, v8 = MinimapUtils.computeOffsetXY(
                p7[2],
                p7[1],
                self.props.mapWorldWidth,
                self.props.mapWorldHeight,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapImageWidth * p4,
                self.props.mapImageHeight * p4,
                self.props.mapScale
            )

            if v6 then
                return nil
            end

            local v7 = p7[1]

            if not v7 then
                return
            end

            return v7 / v8
        end),
        ImageRectOffset = p3:map(function(p8)
            local v9, x, y, v10 = MinimapUtils.computeOffsetXY(
                p8[2],
                p8[1],
                self.props.mapWorldWidth,
                self.props.mapWorldHeight,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapImageWidth * p4,
                self.props.mapImageHeight * p4,
                self.props.mapScale
            )

            return if not v9 then Vector2.new(x, y) / v10 else nil
        end),
        ZIndex = zIndex
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        })
    })
end

function Minimap.didMount(self)
    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = os.clock()

        if self.props.points then
            for _, point in ipairs(self.props.points) do
                if point._position and point.part then
                    point._updatePosition(point.part.Position)
                end

                if point._visible then
                    if point.flash then
                        if point.nextVisibleToggle < now then
                            local v11 = not point._visible:getValue()
                            local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

                            if (if rootPart and point._position then (rootPart.Position - point._position:getValue()).Magnitude else (1/0)) > 700 then
                                v11 = false
                            end

                            if v11 then
                                point.nextVisibleToggle = now + 0.3333333333333333
                            else
                                point.nextVisibleToggle = now + (point.invisibilityTimeFunc
                                    and point.invisibilityTimeFunc() or 3)
                            end

                            point._updateVisible(v11)
                        end
                    elseif not point._visible:getValue() then
                        point._updateVisible(true)
                    end
                end
            end
        end
    end))
    self._maid:GiveTask(workspace:GetAttributeChangedSignal("RaceTrackActive"):Connect(function()
        self:setState({
            trackVisible = workspace:GetAttribute("RaceTrackActive") == true
        })
    end))

    if self.state.trackVisible ~= workspace:GetAttribute("RaceTrackActive") == true then
        self:setState({
            trackVisible = workspace:GetAttribute("RaceTrackActive") == true
        })
    end
end

function Minimap.render(self)
    if not self.props.visible then
        return
    end

    local pointsChildren = self.props.pointsChildren or {}

    if self.props.points then
        for _, point in ipairs(self.props.points) do
            if not point._position then
                local worldPosition = point.worldPosition or point.part and point.part.Position

                if not worldPosition then
                    if typeof(point._debugStr) == "string" then
                        warn("^ debug str: " .. point._debugStr)
                    end

                    worldPosition = Vector3.new(0, 0, 0)
                end

                point._position, point._updatePosition = Roact.createBinding(worldPosition)
            end

            if not point._visible then
                point.nextVisibleToggle = os.clock()
                point._visible, point._updateVisible = Roact.createBinding(not point.flash)
            end

            local size = point.size or UDim2.new(0, 16, 0, 16)

            if self.props.isSmallScreen then
                size = UDim2.new(0, size.X.Offset / 2, 0, size.Y.Offset / 2)
            end

            pointsChildren[point.name] = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://4903883144",
                ZIndex = 3,
                ImageColor3 = point.color,
                Size = size,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Visible = point._visible,
                Position = point._position:map(function(p11)
                    return MinimapUtils.worldToScale(
                        p11.X,
                        p11.Z,
                        self.props.mapWorldCenterX,
                        self.props.mapWorldCenterY,
                        self.props.mapWorldWidth,
                        self.props.mapWorldHeight
                    )
                end)
            })
        end
    end

    if self.props.labels then
        for _, label in ipairs(self.props.labels) do
            local v12 = ("label_%s"):format(label.title)
            local position

            if typeof(label.position) == "Vector3" then
                local position2 = label.position

                position = MinimapUtils.worldToScale(
                    position2.X,
                    position2.Z,
                    self.props.mapWorldCenterX,
                    self.props.mapWorldCenterY,
                    self.props.mapWorldWidth,
                    self.props.mapWorldHeight
                )
            elseif typeof(label.position) == "table" and label.position.map then
                position = label.position:map(function(p12)
                    return MinimapUtils.worldToScale(
                        p12.X,
                        p12.Z,
                        self.props.mapWorldCenterX,
                        self.props.mapWorldCenterY,
                        self.props.mapWorldWidth,
                        self.props.mapWorldHeight
                    )
                end)
            end

            local v13
            local props = {
                BackgroundTransparency = 1,
                ZIndex = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = position
            }
            local children = {}

            if label.imageId then
                v13 = "ImageLabel"
                props.Image = "rbxassetid://2819326547"
                props.Size = self.containerSize:map(function(p13)
                    return UDim2.new(0, p13.X * 0.03, 0, p13.X * 0.03)
                end)
                props.ImageColor3 = label.markerColor
                children = {
                    Icon = createElement("ImageLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        ImageColor3 = Color3.fromRGB(0, 0, 0),
                        Image = ("rbxassetid://%s"):format(label.imageId)
                    }),
                    UIScale = label.scale and createElement("UIScale", {
                        Scale = label.scale
                    })
                }
            elseif label.title then
                v13 = "TextLabel"
                props.Size = self.containerSize:map(function(p14)
                    return UDim2.new(0, p14.X * 0.1, 0, p14.X * 0.02)
                end)
                props.Font = Enum.Font.GothamBlack
                props.TextColor3 = Color3.new(1, 1, 1)
                props.Text = label.title
                props.TextScaled = true
                props.ZIndex = 2
                children.UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.new(0, 0, 0)
                })
            end

            assert(v13, "missing classname for label")
            pointsChildren[v12] = createElement(v13, props, children)
        end
    end

    pointsChildren._you = createElement("ImageLabel", {
        BackgroundTransparency = 1,
        Image = "rbxassetid://4903882925",
        ZIndex = 5,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = self.containerSize:map(function(p15)
            return UDim2.new(0, math.min(20, p15.X * 0.1), 0, (math.min(20, p15.X * 0.1)))
        end),
        ImageColor3 = self.props.color,
        Position = self.props.worldPosition:map(function(p16)
            return MinimapUtils.worldToScale(
                p16.X,
                p16.Z,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapWorldWidth,
                self.props.mapWorldHeight
            )
        end),
        Rotation = self.props.worldDirection:map(function(p17)
            return -math.deg(math.atan2(-p17.Z, p17.X) - 1.5707963267948966)
        end)
    })

    if self.props.waypoint then
        local waypoint = self.props.waypoint

        pointsChildren._waypoint = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://8971844725",
            ZIndex = 3,
            ImageColor3 = Color3.new(1, 1, 1),
            Size = self.props.isSmallScreen and UDim2.new(0, 24, 0, 24) or UDim2.new(0, 48, 0, 48),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = MinimapUtils.worldToScale(
                waypoint.X,
                waypoint.Z,
                self.props.mapWorldCenterX,
                self.props.mapWorldCenterY,
                self.props.mapWorldWidth,
                self.props.mapWorldHeight
            )
        })
    end

    local children = self.props[Roact.Children] or {}

    if self.props.square then
        children.AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1
        })
    end

    if self.props.time ~= nil then
        local timeProps = {
            BackgroundTransparency = 1,
            Image = "rbxassetid://4903944433",
            ZIndex = 2,
            ImageColor3 = self.props.color,
            Size = UDim2.new(0.5, 0, 1, 0),
            AnchorPoint = self.props.open and Vector2.new(0.9, 0.5) or Vector2.new(0, 0)
        }
        local xScale = self.props.open and 1 or self.props.isSmallScreen and 0.05 or 0
        local yScale = self.props.open and 1 or self.props.isSmallScreen and 0.05 or 0

        timeProps.Position = UDim2.new(xScale, 0, yScale, 0)
        children.Time = createElement("ImageLabel", timeProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 3
            }),
            SizeConstraint = createElement("UISizeConstraint", {
                MaxSize = Vector2.new(200, 50)
            }),
            Time = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                Font = Enum.Font.LuckiestGuy,
                Text = self.props.time,
                TextColor3 = Color3.new(1, 1, 1),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.new(0.7, 0, 0.7, 0),
                Position = UDim2.new(0.5, 0, 0.58, 0)
            })
        })
    end

    if self.props.showToggleButton then
        children.Toggle = createElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://4933143781",
            AnchorPoint = Vector2.new(0.4, 0.4),
            ZIndex = 3,
            Position = UDim2.new(0, 0, 0, 0),
            Size = self.props.isSmallScreen and UDim2.new(0.2, 0, 0.2, 0) or UDim2.new(0.1, 0, 0.1, 0),
            [Roact.Event.MouseButton1Down] = function()
                if self.props.onToggle then
                    self.props.onToggle(not self.props.open)
                end
            end
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            }),
            SizeConstraint = createElement("UISizeConstraint", {
                MaxSize = Vector2.new(30, 30)
            })
        })
    end

    local t1 = {}

    if self.props.circles then
        for _, circle in self.props.circles do
            if not circle.worldRadiusBinding then
                error("circle missing worldRadiusBinding")
            end

            if not circle.worldPositionBinding then
                error("circle missing worldPositionBinding")
            end

            if not circle.name then
                error("circle missing name")
            end

            local v14 = ("circle_%s"):format(circle.name)

            if t1[v14] then
                error(("duplicate circle name %s"):format(circle.name))
            end

            local size = circle.worldRadiusBinding:map(function(p18)
                local v15 = 2 * p18
                local v16 = 2 * p18

                return (MinimapUtils.relativeWorldToScale(v15, v16, self.props.mapWorldWidth, self.props.mapWorldHeight))
            end)
            local position = circle.worldPositionBinding:map(function(p19)
                return MinimapUtils.worldToScale(
                    p19.X,
                    p19.Z,
                    self.props.mapWorldCenterX,
                    self.props.mapWorldCenterY,
                    self.props.mapWorldWidth,
                    self.props.mapWorldHeight
                )
            end)
            local color = circle.color or Color3.new(1, 1, 1)

            if circle.invert then
                t1[v14] = createElement("Frame", {
                    BorderSizePixel = 0,
                    ZIndex = 1,
                    BackgroundTransparency = circle.transparency or 0,
                    BackgroundColor3 = color,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = position,
                    Size = size
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    StrokeOuter = createElement("UIStroke", {
                        Thickness = 500,
                        Transparency = 0,
                        Color = color
                    }),
                    Fake = createElement("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0)
                    }, {
                        Corner = createElement("UICorner", {
                            CornerRadius = UDim.new(1, 0)
                        }),
                        Stroke = createElement("UIStroke", {
                            Thickness = 2,
                            Color = ColorUtils.brightenBy(color, -0.2)
                        })
                    })
                })
            else
                t1[v14] = createElement("Frame", {
                    BorderSizePixel = 0,
                    ZIndex = 1,
                    BackgroundTransparency = circle.transparency or 0,
                    BackgroundColor3 = color,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = position,
                    Size = size
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Stroke = createElement("UIStroke", {
                        Thickness = 2,
                        Color = ColorUtils.brightenBy(color, -0.2)
                    })
                })
            end
        end
    end

    if self.props.open then
        local v17 = Roact.joinBindings({ self.containerSize, self.props.worldPosition })

        children.Map = createElement("TextButton", {
            AutoButtonColor = false,
            Text = "",
            BackgroundTransparency = if self.props.noBorder then 1 else 0,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = self.props.color,
            [Roact.Event.Activated] = self.props.onClick
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Container = createElement(
                "Frame",
                {
                    BackgroundColor3 = self.props.mapImageColor3 and self.props.mapImageColor3:map(function(p20)
                        return Color3.fromRGB(84 * p20.r, 128 * p20.g, 178 * p20.b)
                    end) or Color3.new(0.1, 0.1, 0.1),
                    BackgroundTransparency = 0,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Size = UDim2.new(1, -4, 1, -4),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    ClipsDescendants = true,
                    [Roact.Ref] = self.containerRef,
                    [Roact.Change.AbsoluteSize] = function(gui)
                        if gui then
                            self.updateContainerSize(gui.AbsoluteSize)
                        end
                    end
                },
                Dictionary.merge({
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    }),
                    Points = createElement("Frame", {
                        BackgroundTransparency = 1,
                        ZIndex = 2,
                        AnchorPoint = Vector2.new(0, 0),
                        Position = v17:map(function(p21)
                            local _, v18, v19 = MinimapUtils.computeOffsetXY(
                                p21[2],
                                p21[1],
                                self.props.mapWorldWidth,
                                self.props.mapWorldHeight,
                                self.props.mapWorldCenterX,
                                self.props.mapWorldCenterY,
                                self.props.mapImageWidth,
                                self.props.mapImageHeight,
                                self.props.mapScale
                            )

                            return UDim2.new(0, -v18, 0, -v19)
                        end),
                        Size = v17:map(function(p22)
                            local _, _, _, v20 = MinimapUtils.computeOffsetXY(
                                p22[2],
                                p22[1],
                                self.props.mapWorldWidth,
                                self.props.mapWorldHeight,
                                self.props.mapWorldCenterX,
                                self.props.mapWorldCenterY,
                                self.props.mapImageWidth,
                                self.props.mapImageHeight,
                                self.props.mapScale
                            )
                            local xOffset = self.props.mapImageWidth * v20
                            local yOffset = self.props.mapImageHeight * v20

                            return UDim2.new(0, xOffset, 0, yOffset)
                        end)
                    }, Dictionary.merge(pointsChildren, t1)),
                    Render = makeMinimap(self, v17, self.props.mapImageId, 0, 1, 0),
                    RenderTrack = self.state.trackVisible and makeMinimap(self, v17, 106966740654302, 1, 2, 1) or nil
                }, self.props.containerChildren)
            )
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint,
        LayoutOrder = self.props.displayOrder
    }, children)
end

function Minimap.willUnmount(self)
    self._maid:DoCleaning()
end

return Minimap
