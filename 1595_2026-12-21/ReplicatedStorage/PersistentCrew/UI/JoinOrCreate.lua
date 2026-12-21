local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.Std.Dictionary)
local PlayerUtils = require(ReplicatedStorage.Std.PlayerUtils)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local String = require(ReplicatedStorage.Std.String)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local ClanConsts = require(ReplicatedStorage.Clan.ClanConsts)
local TextButton = require(script.Parent.TextButton)
local horizontalSquareGrid = require(ReplicatedStorage.PersistentCrew.UI.horizontalSquareGrid)

local function colorComponent(props)
    local v1 = props.selectedColorName == props.name

    return createElement("TextButton", {
        BorderSizePixel = 0,
        BackgroundColor3 = props.color,
        Size = props.size,
        Position = props.position,
        Text = "",
        [Roact.Event.Activated] = function()
            props.setSelectedColorName(props.name)
        end
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Stroke = createElement("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Thickness = if v1 then 2 else 1,
            Color = ColorUtils.brightenBy(props.color, -0.3)
        }),
        Selected = v1 and createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "✓",
            TextScaled = true,
            Font = Enum.Font.SourceSansBold,
            TextColor3 = Color3.new(1, 1, 1),
            Size = UDim2.fromScale(1.2, 1.2),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5)
        })
    })
end

local JoinOrCreate = Roact.PureComponent:extend("JoinOrCreate")

function JoinOrCreate.init(self)
    self.playerTextBoxRef = Roact.createRef()
    self.onClickView = function()
        local value = self.playerTextBoxRef:getValue()
        local Text = value.Text

        value.Text = ""
        PlayerUtils.promiseUserIdFromName(Text):andThen(function(p3)
            self.props.attemptViewUserIdClan(p3)
        end)
    end
    self.playerTextBoxFocusLost = function(_, p5)
        if p5 then
            self.onClickView()
        end
    end

    local v2

    self.playerTextBoxTextChanged = function(p6)
        if v2 then
            task.cancel(v2)
            v2 = nil
        end

        local v3

        v3 = task.delay(0.5, function()
            local Text = p6.Text

            PlayerUtils.promiseUserIdFromName(Text):andThen(function(avatarUserId)
                if v2 == v3 then
                    self:setState({
                        avatarUserId = avatarUserId
                    })
                end
            end):catch(function()
                if v2 == v3 then
                    self:setState({
                        avatarUserId = Roact.None
                    })
                end
            end)
        end)
        v2 = v3
    end
    self.crewNameRef = Roact.createRef()
    self.onClickCreate = function()
        local value = self.crewNameRef:getValue()
        local Text = value.Text

        value.Text = ""
        self.props.attemptCreate(Text, self.state.selectedColorName)
    end
    self.crewNameTextBoxFocusLost = function(_, p8)
        if p8 then
            self.onClickCreate()
        end
    end
    self.setSelectedColorName = function(selectedColorName)
        self:setState({
            selectedColorName = selectedColorName
        })
    end
    self:setState({
        selectedColorName = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].name
    })
end

function JoinOrCreate.render(self)
    local items = {}

    for _, value in ClanConsts.CLAN_COLORS do
        table.insert(items, value)
    end

    local itemMetadata = {
        selectedColorName = self.state.selectedColorName,
        setSelectedColorName = self.setSelectedColorName
    }
    local t1 = {}

    t1.Title = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0,
        paddingTop = 0,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        size = UDim2.new(1, 0, 0.16666666666666666, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "Welcome to CREWS!",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(0.9, 0, 0.9, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.FredokaOne,
                TextColor3 = Color3.fromRGB(0, 162, 255)
            })
        })
    })
    t1.Body = createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingLeft = 0,
        paddingRight = 0,
        paddingTop = 0.5,
        paddingBottom = 0.5,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        size = UDim2.new(1, 0, 0.7222222222222223, 0),
        position = UDim2.new(0, 0, 0.16666666666666666, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }),
        Left = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
            Size = UDim2.new(0.4625, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }),
            Container = createElement(PaddedContainer, {
                backgroundTransparency = 1
            }, {
                ContainerTitle = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 0,
                    paddingLeft = 0,
                    paddingRight = 0,
                    paddingBottom = 0.5,
                    size = UDim2.new(1, 0, 0.25, 0)
                }, {
                    Title = createElement("Frame", {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 0.75, 0),
                        Position = UDim2.new(0.5, 0, 1, 0),
                        AnchorPoint = Vector2.new(0.5, 1)
                    }, {
                        Text = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Text = "VIEW A CREW",
                            LineHeight = 1,
                            TextScaled = true,
                            Size = UDim2.new(1, 0, 1, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Font = Enum.Font.Bangers,
                            TextColor3 = Color3.new(1, 1, 1)
                        })
                    })
                }),
                ContainerBody = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 0.5,
                    paddingLeft = 0,
                    paddingRight = 0,
                    paddingBottom = 0,
                    backgroundColor = Color3.new(1, 0, 0),
                    size = UDim2.new(1, 0, 0.75, 0),
                    position = UDim2.new(0, 0, 0.25, 0)
                }, {
                    UserIdContainer = createElement("Frame", {
                        BorderSizePixel = 0,
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 0.15, 0),
                        AnchorPoint = Vector2.new(0.5, 0),
                        Position = UDim2.new(0.5, 0, 0, 0)
                    }, {
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(1, 0)
                        }),
                        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                            AspectRatio = 10
                        }),
                        Input = createElement("TextBox", {
                            BackgroundTransparency = 1,
                            BackgroundColor3 = Color3.new(1, 0, 1),
                            BorderSizePixel = 0,
                            Size = UDim2.new(0.8, 0, 1, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            PlaceholderText = "Username of crew member...",
                            TextColor3 = Color3.new(0, 0, 0),
                            Text = "",
                            Font = Enum.Font.Bangers,
                            TextScaled = true,
                            [Roact.Ref] = self.playerTextBoxRef,
                            [Roact.Event.FocusLost] = self.playerTextBoxFocusLost,
                            [Roact.Change.Text] = self.playerTextBoxTextChanged
                        })
                    }),
                    Center = createElement("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 0.65, 0),
                        Position = UDim2.new(0, 0, 0.15, 0)
                    }, {
                        Avatar = createElement("ImageLabel", {
                            BorderSizePixel = 0,
                            BackgroundTransparency = 1,
                            BackgroundColor3 = Color3.new(1, 0, 0),
                            Image = "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. tostring(self.state.avatarUserId
                                or 1),
                            Size = UDim2.fromScale(0.9, 0.9),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5)
                        }, {
                            UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                                AspectRatio = 1,
                                AspectType = Enum.AspectType.FitWithinMaxSize,
                                DominantAxis = Enum.DominantAxis.Height
                            }),
                            UICorner = createElement("UICorner", {
                                CornerRadius = UDim.new(1, 0)
                            })
                        })
                    }),
                    RequestButton = createElement(TextButton, {
                        text = "VIEW",
                        size = UDim2.new(1, 0, 0.2, 0),
                        position = UDim2.new(0.5, 0, 1, 0),
                        anchorPoint = Vector2.new(0.5, 1),
                        backgroundColor = Color3.fromRGB(88, 172, 246),
                        onClick = self.onClickView,
                        disabled = self.props.networkMutexLocked
                    })
                })
            })
        }),
        LineTop = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(0.3, 0.3, 0.3),
            Size = UDim2.new(0, 1, 0.4375, 0),
            Position = UDim2.new(0.5, 0, 0, 0)
        }),
        LineBottom = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(0.3, 0.3, 0.3),
            Size = UDim2.new(0, 1, 0.4375, 0),
            Position = UDim2.new(0.5, 0, 0.5625, 0)
        }),
        OrText = createElement("TextLabel", {
            TextScaled = true,
            BackgroundTransparency = 1,
            Text = "OR",
            Font = Enum.Font.Bangers,
            TextColor3 = Color3.new(0.3, 0.3, 0.3),
            Size = UDim2.fromScale(0.1125, 0.1125),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5)
        }),
        Right = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
            Size = UDim2.new(0.4625, 0, 1, 0),
            Position = UDim2.new(0.5375, 0, 0, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }),
            Container = createElement(PaddedContainer, {
                backgroundTransparency = 1
            }, {
                ContainerTitle = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 0,
                    paddingLeft = 0,
                    paddingRight = 0,
                    paddingBottom = 0.5,
                    size = UDim2.new(1, 0, 0.25, 0)
                }, {
                    Title = createElement("Frame", {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 0.75, 0),
                        Position = UDim2.new(0.5, 0, 1, 0),
                        AnchorPoint = Vector2.new(0.5, 1)
                    }, {
                        Text = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Text = "CREATE YOUR OWN",
                            LineHeight = 1,
                            TextScaled = true,
                            Size = UDim2.new(1, 0, 1, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Font = Enum.Font.Bangers,
                            TextColor3 = Color3.new(1, 1, 1)
                        })
                    })
                }),
                ContainerBody = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 0.5,
                    paddingLeft = 0,
                    paddingRight = 0,
                    paddingBottom = 0,
                    backgroundColor = Color3.new(1, 0, 0),
                    size = UDim2.new(1, 0, 0.75, 0),
                    position = UDim2.new(0, 0, 0.25, 0)
                }, {
                    Center = createElement("Frame", {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 0.8, 0)
                    }, {
                        Container = createElement("Frame", {
                            BackgroundTransparency = 1,
                            Size = UDim2.new(1, 0, 0.2, 0)
                        }, {
                            UserIdContainer = createElement("Frame", {
                                BorderSizePixel = 0,
                                BackgroundColor3 = Color3.new(1, 1, 1),
                                Size = UDim2.new(1, 0, 1, 0),
                                AnchorPoint = Vector2.new(0.5, 1),
                                Position = UDim2.new(0.5, 0, 1, 0)
                            }, {
                                UICorner = createElement("UICorner", {
                                    CornerRadius = UDim.new(1, 0)
                                }),
                                UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                                    AspectRatio = 10
                                }),
                                Input = createElement("TextBox", {
                                    BackgroundTransparency = 1,
                                    BackgroundColor3 = Color3.new(1, 0, 1),
                                    BorderSizePixel = 0,
                                    Size = UDim2.new(0.8, 0, 1, 0),
                                    AnchorPoint = Vector2.new(0.5, 0.5),
                                    Position = UDim2.new(0.5, 0, 0.5, 0),
                                    PlaceholderText = "Name your crew...",
                                    Text = "",
                                    Font = Enum.Font.Bangers,
                                    TextScaled = true,
                                    TextColor3 = Color3.new(0, 0, 0),
                                    [Roact.Ref] = self.crewNameRef,
                                    [Roact.Event.FocusLost] = self.crewNameTextBoxFocusLost
                                })
                            })
                        }),
                        Colors = createElement("Frame", {
                            BackgroundTransparency = 1,
                            Size = UDim2.new(1, 0, 0.5, 0),
                            Position = UDim2.new(0, 0, 0.2, 0)
                        }, {
                            Title = createElement("Frame", {
                                BackgroundTransparency = 1,
                                BackgroundColor3 = Color3.new(1, 0, 0),
                                Size = UDim2.new(1, 0, 0.5, 0),
                                Position = UDim2.new(0.5, 0, 0, 0),
                                AnchorPoint = Vector2.new(0.5, 0)
                            }, {
                                Text = createElement("TextLabel", {
                                    BackgroundTransparency = 1,
                                    Text = "CREW COLOR",
                                    LineHeight = 1,
                                    TextScaled = true,
                                    Size = UDim2.new(1, 0, 0.5, 0),
                                    Position = UDim2.new(0.5, 0, 1, 0),
                                    AnchorPoint = Vector2.new(0.5, 1),
                                    Font = Enum.Font.Bangers,
                                    TextColor3 = Color3.new(0.7, 0.7, 0.7)
                                })
                            }),
                            ColorsContainer = createElement(PaddedContainer, {
                                paddingLeft = 0,
                                paddingRight = 0,
                                backgroundColor = Color3.new(1, 1, 1),
                                size = UDim2.fromScale(1, 0.5),
                                position = UDim2.fromScale(0, 0.5)
                            }, {
                                Corner = createElement("UICorner", {
                                    CornerRadius = UDim.new(1, 0)
                                }),
                                Grid = createElement(horizontalSquareGrid, {
                                    exposePaddedContainerProps = true,
                                    component = colorComponent,
                                    items = items,
                                    itemMetadata = itemMetadata
                                })
                            })
                        })
                    }),
                    CreateButton = createElement(TextButton, {
                        size = UDim2.new(1, 0, 0.2, 0),
                        position = UDim2.new(0.5, 0, 1, 0),
                        anchorPoint = Vector2.new(0.5, 1),
                        text = "CREATE for $" .. String.comma(ClanConsts.CLAN_CREATION_COST),
                        backgroundColor = Color3.fromRGB(116, 229, 156),
                        onClick = self.onClickCreate,
                        disabled = self.props.networkMutexLocked
                    })
                })
            })
        })
    })
    t1.Bottom = createElement(PaddedContainer, {
        backgroundTransparency = 0,
        paddingLeft = 0,
        paddingRight = 0,
        paddingTop = 0.5,
        paddingBottom = 0,
        backgroundColor = Color3.new(0.2, 0.2, 0.2),
        size = UDim2.new(1, 0, 0.1111111111111111, 0),
        position = UDim2.new(0, 0, 0.8888888888888888, 0)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        UIListLayout = createElement("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder
        }),
        CloseContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.new(0.15, 0, 1, 0)
        }, {
            Container = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingLeft = 0.5,
                paddingRight = 1
            }, {
                Button = createElement(TextButton, {
                    text = "CLOSE",
                    size = UDim2.new(1, 0, 1, 0),
                    position = UDim2.new(1, 0, 0, 0),
                    anchorPoint = Vector2.new(1, 0),
                    backgroundColor = Color3.fromRGB(233, 76, 64),
                    onClick = self.props.onClickClose
                })
            })
        })
    })

    return createElement(PaddedContainer, {
        backgroundTransparency = 1,
        backgroundColor = Color3.new(1, 1, 1),
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }, Dictionary.merge(self.props[Roact.Children], t1))
end

return JoinOrCreate
