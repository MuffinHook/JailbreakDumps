local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Interval = require(ReplicatedStorage.Std.Interval)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local CCTV = require(script.Parent.CCTV)
local CameraBinder = require(script.Parent.Parent.CameraBinder)
local Viewer = Roact.PureComponent:extend("Viewer")

function Viewer.init(self)
    self._maid = Maid.new()
    self:setState({
        index = 1
    })
    self:_updateCameraParts()
    self.flash, self.updateFlash = Roact.createBinding(1)
end

function Viewer._flash(self)
    local startTime = os.clock()

    self._maid.flash = RunService.Heartbeat:Connect(function()
        local alpha = (os.clock() - startTime) / 0.25

        if alpha > 1 then
            alpha = 1
            self._maid.flash = nil
        end

        local v1 = math.sin(3.141592653589793 * (alpha + 0.25) / 1.25)

        self.updateFlash(1 - v1)
    end)
end

function Viewer._updateCameraParts(self)
    local Tagged = CollectionService:GetTagged(self.props.cameraTag)

    self:setState({
        cameraParts = Tagged
    })

    local maid = Maid.new()

    self._maid.cameraPartMaid = maid

    for _, value in ipairs(Tagged) do
        maid:GiveTask(value:GetAttributeChangedSignal("CCTVDisabled"):Connect(function()
            self:_updateCameraParts()
        end))
    end
end

function Viewer.render(self)
    if not self.state.cameraParts or #self.state.cameraParts == 0 then
        return
    end

    local t1 = {}
    local t2 = {}
    local t3 = {}

    for i = 1, #self.state.cameraParts do
        local cameraPart = self.state.cameraParts[i]

        t1[i] = cameraPart.CFrame * CFrame.new(0, 0, -cameraPart.Size.Z * 0.5)
        t2[i] = cameraPart:GetAttribute("CCTVName")
        t3[i] = cameraPart:GetAttribute("CCTVDisabled") == true
    end

    local t4 = {}

    for i = 1, 3 do
        local v2 = (self.state.index + i - 1) % #t1 + 1

        t4[v2] = createElement(CCTV, {
            active = false,
            size = UDim2.new(1, 0, 1, 0),
            position = UDim2.new(0.5, 0, 0.5, 0),
            distance = self.props.distance,
            aspectRatio = self.props.aspectRatio,
            cameraCFrame = t1[v2],
            fieldOfView = self.props.fieldOfView,
            layoutOrder = i,
            disabled = t3[v2]
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
        Size = self.props.size,
        Position = self.props.position,
        LayoutOrder = self.props.layoutOrder,
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        Padding = createElement("UIPadding", {
            PaddingLeft = UDim.new(0.015625, 0),
            PaddingRight = UDim.new(0.015625, 0),
            PaddingTop = UDim.new(0.03359375, 0),
            PaddingBottom = UDim.new(0.03359375, 0)
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.015625, 0)
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 2.15
        }),
        Close = createElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://4933143781",
            AnchorPoint = Vector2.new(0.6, 0.6),
            ZIndex = 3,
            Position = UDim2.new(0, 0, 0),
            Size = UDim2.new(0.1, 0, 0.1, 0),
            Selectable = true,
            [Roact.Event.MouseButton1Down] = self.props.onClickClose
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        }),
        Main = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0.8, 0, 1, 0)
        }, {
            Padding = createElement("UIPadding", {
                PaddingRight = UDim.new(0.015625, 0)
            }),
            Camera = createElement(CCTV, {
                size = UDim2.new(1, 0, 1, 0),
                position = UDim2.new(0.5, 0, 0.5, 0),
                distance = self.props.distance,
                aspectRatio = self.props.aspectRatio,
                cameraCFrame = t1[self.state.index],
                fieldOfView = self.props.fieldOfView,
                disabled = t3[self.state.index],
                flash = self.flash,
                onCharacterEnter = function(p6)
                    CameraBinder:Get(self.state.cameraParts[self.state.index]):Spot(p6)
                    self:_flash()
                end
            }),
            Number = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                ZIndex = 3,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0.2, 0, 1, 0),
                AnchorPoint = Vector2.new(1, 1),
                Position = UDim2.new(0.98, 0, 0.98, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 3
                }),
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.6, 0),
                    TextColor3 = Color3.new(1, 1, 1),
                    Text = ("%02d/%02d"):format(self.state.index, #t1),
                    Font = Enum.Font.LuckiestGuy
                })
            }),
            Title = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                ZIndex = 3,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0.5, 0, 1, 0),
                AnchorPoint = Vector2.new(0, 0),
                Position = UDim2.new(0.02, 0, 0.02, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 8
                }),
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.6, 0),
                    TextColor3 = Color3.new(1, 1, 1),
                    Text = t2[self.state.index],
                    Font = Enum.Font.LuckiestGuy,
                    TextXAlignment = Enum.TextXAlignment.Left
                })
            })
        }),
        Side = createElement(
            "Frame",
            {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.2, 0, 1, 0),
                Position = UDim2.new(0.8, 0, 0, 0)
            },
            Dictionary.merge({
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Vertical,
                    Padding = UDim.new(0.0215, 0)
                }),
                Next = createElement("TextButton", {
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.new(0.3, 0.3, 0.3),
                    Size = UDim2.new(1, 0, 1, 0),
                    LayoutOrder = 100,
                    Text = "",
                    [Roact.Event.MouseButton1Down] = function()
                        self:setState({
                            index = (self.state.index + 1 - 1) % #t1 + 1
                        })
                    end
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 6
                    }),
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Text = "Next",
                        Size = UDim2.new(1, 0, 1, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.65, 0),
                        TextColor3 = Color3.new(1, 1, 1),
                        Font = Enum.Font.LuckiestGuy
                    })
                }),
                Prev = createElement("TextButton", {
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.new(0.3, 0.3, 0.3),
                    Size = UDim2.new(1, 0, 1, 0),
                    LayoutOrder = 101,
                    Text = "",
                    [Roact.Event.MouseButton1Down] = function()
                        self:setState({
                            index = (self.state.index - 1 - 1) % #t1 + 1
                        })
                    end
                }, {
                    AspectRatio = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 6
                    }),
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Text = "Prev",
                        Size = UDim2.new(1, 0, 1, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.65, 0),
                        TextColor3 = Color3.new(1, 1, 1),
                        Font = Enum.Font.LuckiestGuy
                    })
                })
            }, t4)
        )
    })
end

function Viewer.didMount(self)
    self.updateFlash(1)
    self._maid:GiveTask(CollectionService:GetInstanceAddedSignal(self.props.cameraTag):Connect(function()
        self:_updateCameraParts()
    end))
    self._maid:GiveTask(CollectionService:GetInstanceRemovedSignal(self.props.cameraTag):Connect(function()
        self:_updateCameraParts()
    end))

    if Players.LocalPlayer then
        local sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 9058379519, {
            Volume = 0.6,
            Looped = true
        })

        self._maid:GiveTask(sound)
    end

    if self.props.expireDistance then
        local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

        if rootPart then
            local Position = rootPart.Position

            self._maid:GiveTask(Interval.every(1):Connect(function()
                rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

                if not rootPart or (rootPart.Position - Position).Magnitude > self.props.expireDistance then
                    self.props.onClickClose()
                end
            end))
        end
    end
end

function Viewer.willUnmount(self)
    self._maid:DoCleaning()
end

return Viewer
