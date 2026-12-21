local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PersistentCrewBattleUtils = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleUtils)
local Member = Roact.PureComponent:extend("Member")

function Member.init(self)
    self:setState({
        settingsOpen = false
    })
    self.toggleSettings = function()
        self:setState({
            settingsOpen = not self.state.settingsOpen
        })
    end
end

function Member.render(self)
    local index = self.props.index
    local aspectRatio = self.props.aspectRatio
    local paddingRatio = self.props.paddingRatio
    local props = {
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(62, 65, 78),
        Size = self.props.size,
        Position = self.props.position
    }
    local children = {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Avatar = createElement("ImageLabel", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            BackgroundColor3 = Color3.new(0, 1, 0),
            Image = "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. tostring(self.props.userId),
            Size = UDim2.fromScale(1 / aspectRatio - 2 * paddingRatio / aspectRatio, 1 - 2 * paddingRatio),
            Position = UDim2.fromScale(paddingRatio / aspectRatio, 1 * paddingRatio),
            AnchorPoint = Vector2.new(0, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            UIStroke = createElement("UIStroke", {
                Transparency = 0.5,
                Thickness = 2,
                Color = self.props.isOnline and Color3.fromRGB(80, 163, 97) or Color3.new(1, 1, 1)
            }),
            AdminBadge = self.props.isAdmin and createElement("ImageButton", {
                BackgroundTransparency = 1,
                Image = "rbxassetid://12385263946",
                Size = UDim2.fromScale(0.5, 0.5),
                Position = UDim2.fromScale(0.8, 0.8),
                AnchorPoint = Vector2.new(0.5, 0.5)
            })
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(0.7 - 1 / aspectRatio - 1 * paddingRatio / aspectRatio, 0, 1, 0),
            Position = UDim2.new(1 / aspectRatio + 1 * paddingRatio / aspectRatio, 0, 0, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 0.8, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.props.displayName,
                TextXAlignment = Enum.TextXAlignment.Left,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    }
    local middleProps = {
        BackgroundTransparency = 1,
        Size = UDim2.new(2 / aspectRatio, 0, 1, 0),
        Position = UDim2.new(1 - 4 / aspectRatio - paddingRatio / aspectRatio, 0, 0, 0)
    }
    local middleChildren = {
        UIListLayout = createElement("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder
        })
    }
    local showRequestAccept = self.props.showRequestAccept

    if showRequestAccept then
        local props = {
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            Size = UDim2.new(0.5, 0, 1, 0)
        }
        local children = {}
        local buttonProps = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = "rbxassetid://12385251660",
            [Roact.Event.Activated] = self.props.uncurryPropsIndex(self.props.onClickJoinRequestAccept, index)
        }

        buttonProps.ImageColor3 = if self.props.networkMutexLocked then Color3.new(0.5, 0.5, 0.5) else Color3.new(1, 1, 1)
        children.Button = createElement("ImageButton", buttonProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
        showRequestAccept = createElement("Frame", props, children)
    end

    middleChildren.JoinRequestAcceptContainer = showRequestAccept

    local showRequestDeny = self.props.showRequestDeny

    if showRequestDeny then
        local props = {
            BackgroundTransparency = 1,
            LayoutOrder = 10,
            Size = UDim2.new(0.5, 0, 1, 0)
        }
        local children = {}
        local buttonProps = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = "rbxassetid://12385265200",
            [Roact.Event.Activated] = self.props.uncurryPropsIndex(self.props.onClickJoinRequestDeny, index)
        }

        buttonProps.ImageColor3 = if self.props.networkMutexLocked then Color3.new(0.5, 0.5, 0.5) else Color3.new(1, 1, 1)
        children.Button = createElement("ImageButton", buttonProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
        showRequestDeny = createElement("Frame", props, children)
    end

    middleChildren.JoinRequestDenyContainer = showRequestDeny

    local showKick = self.props.showKick

    if showKick then
        local props = {
            BackgroundTransparency = 1,
            LayoutOrder = 10,
            Size = UDim2.new(0.5, 0, 1, 0)
        }
        local children = {}
        local buttonProps = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = "rbxassetid://12385265200",
            [Roact.Event.Activated] = self.props.uncurryPropsIndex(self.props.onClickKick, index)
        }

        buttonProps.ImageColor3 = if self.props.networkMutexLocked then Color3.new(0.5, 0.5, 0.5) else Color3.new(1, 1, 1)
        children.Button = createElement("ImageButton", buttonProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
        showKick = createElement("Frame", props, children)
    end

    middleChildren.KickContainer = showKick

    local showAdmin = self.props.showAdmin

    if showAdmin then
        local props = {
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            Size = UDim2.new(0.5, 0, 1, 0)
        }
        local children = {}
        local buttonProps = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = "rbxassetid://12385263946",
            [Roact.Event.Activated] = self.props.uncurryPropsIndex(self.props.onClickAdmin, index)
        }

        buttonProps.ImageColor3 = if self.props.networkMutexLocked then Color3.new(0.5, 0.5, 0.5) else Color3.new(1, 1, 1)
        children.Button = createElement("ImageButton", buttonProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
        showAdmin = createElement("Frame", props, children)
    end

    middleChildren.AdminContainer = showAdmin

    local showUnAdmin = self.props.showUnAdmin

    if showUnAdmin then
        local props = {
            BackgroundTransparency = 1,
            LayoutOrder = 5,
            Size = UDim2.new(0.5, 0, 1, 0)
        }
        local children = {}
        local buttonProps = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Image = "rbxassetid://12600006139",
            [Roact.Event.Activated] = self.props.uncurryPropsIndex(self.props.onClickUnAdmin, index)
        }

        buttonProps.ImageColor3 = if self.props.networkMutexLocked then Color3.new(0.5, 0.5, 0.5) else Color3.new(1, 1, 1)
        children.Button = createElement("ImageButton", buttonProps, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
        showUnAdmin = createElement("Frame", props, children)
    end

    middleChildren.UnAdminContainer = showUnAdmin
    children.Middle = createElement("Frame", middleProps, middleChildren)
    children.Right = not self.props.showRequests and createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(2 / aspectRatio, 0, 1, 0),
        Position = UDim2.new(1 - 2 / aspectRatio, 0, 0, 0)
    }, {
        UIStroke = createElement("UIStroke", {
            Transparency = 0.5,
            Thickness = 1,
            Color = Color3.new(1, 1, 1)
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Info = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            Left = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.5, 0, 1, 0)
            }, {
                Title = createElement("Frame", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 0.4, 0),
                    Position = UDim2.new(0, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Battles",
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.8, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                }),
                Value = createElement("Frame", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 0.6, 0),
                    Position = UDim2.new(0, 0, 0.4, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.8, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = tostring(self.props.battlesPlayed or 0),
                        Font = Enum.Font.FredokaOne,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                })
            }),
            Line = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 0.5,
                Size = UDim2.new(0, 1, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0),
                BackgroundColor3 = Color3.new(1, 1, 1)
            }),
            Right = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.5, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0, 0)
            }, {
                Title = createElement("Frame", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 0.4, 0),
                    Position = UDim2.new(0, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "W/L",
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.8, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                }),
                Value = createElement("Frame", {
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 0, 0),
                    Size = UDim2.new(1, 0, 0.6, 0),
                    Position = UDim2.new(0, 0, 0.4, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.8, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = PersistentCrewBattleUtils.calculateWLRatio(
                            self.props.battlesWon,
                            self.props.battlesPlayed
                        )
                            or "...",
                        Font = Enum.Font.FredokaOne,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                })
            })
        })
    })

    return createElement("Frame", props, children)
end

return Member
