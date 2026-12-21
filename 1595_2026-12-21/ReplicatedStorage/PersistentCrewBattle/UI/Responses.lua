local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Interval = require(ReplicatedStorage.Std.Interval)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Flag = require(ReplicatedStorage.PersistentCrew.UI.Flag)
local TextButton = require(ReplicatedStorage.PersistentCrew.UI.TextButton)
local horizontalSquareGrid = require(ReplicatedStorage.PersistentCrew.UI.horizontalSquareGrid)

local function avatarComponent(props)
    if props.RespondedAt then
        local UserId = props.UserId or 1

        return createElement("ImageLabel", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(0.9, 0.9, 0.9),
            Image = "rbxthumb://type=AvatarHeadShot&w=150&h=150&id=" .. tostring(UserId),
            Size = props.size,
            Position = props.position,
            AnchorPoint = Vector2.new(0, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            UIStroke = createElement("UIStroke", {
                Transparency = 0.5,
                Thickness = 1,
                Color = Color3.new(0, 0, 0)
            }),
            AdminBadge = props.IsAdmin and createElement("ImageButton", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Image = "rbxassetid://12385263946",
                Size = UDim2.fromScale(0.4, 0.4),
                Position = UDim2.fromScale(0.8, 0.8),
                AnchorPoint = Vector2.new(0.5, 0.5)
            })
        })
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0,
        BackgroundColor3 = if props.RespondedAt ~= nil then Color3.new(1, 1, 1) else Color3.new(0.4, 0.4, 0.4),
        Size = props.size,
        Position = props.position,
        ZIndex = props.zIndex
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        UIStroke = createElement("UIStroke", {
            Transparency = 0.5,
            Thickness = 1,
            Color = Color3.new(0, 0, 0)
        }),
        Q = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "?",
            TextScaled = true,
            Font = Enum.Font.FredokaOne,
            Size = UDim2.fromScale(1, 1),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            TextColor3 = Color3.new(0.2, 0.2, 0.2)
        })
    })
end

local Responses = Roact.PureComponent:extend("Responses")

Responses.defaultProps = {
    numPlayersPerTeam = 5,
    size = UDim2.new(1, 0, 0.3, 0),
    anchorPoint = Vector2.new(0.5, 0.5),
    position = UDim2.new(0.5, 0, 0.5, 0)
}

function Responses.init(self)
    self.maid = Maid.new()
    self:setState({
        dots = 0
    })
end

function Responses.render(self)
    local xScale = 0.385 / self.props.aspectRatio * 1.5
    local backgroundColor = Color3.new(0.2, 0.2, 0.2)
    local text = ("."):rep(self.state.dots - 1) .. ("ASSEMBLING %dv%d BATTLE"):format(
        self.props.numPlayersPerTeam,
        self.props.numPlayersPerTeam
    ) .. ("."):rep(self.state.dots - 1)
    local clanColorOurs = self.props.clanColorOurs
    local clanColorTheirs: string = self.props.clanColorTheirs
    local v1 = ("rgb(%d, %d, %d)"):format(clanColorOurs.r * 255, clanColorOurs.g * 255, clanColorOurs.b * 255)
    local v2 = if clanColorTheirs then ("rgb(%d, %d, %d)"):format(clanColorTheirs.r * 255, clanColorTheirs.g * 255, clanColorTheirs.b * 255) else "rgb(255, 255, 255)"
    local v3 = ("<font color=\"" .. v1 .. "\">%s</font>"):format(self.props.clanNameOurs)
    local v4 = ("<font color=\"" .. v2 .. "\">%s</font>"):format(self.props.clanNameTheirs or "")

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        UICorners = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        Container = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            aspectRatio = self.props.aspectRatio,
            verticalPaddingRatio = self.props.verticalPaddingRatio
        }, {
            TitleContainer = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingTop = 0,
                paddingBottom = 1,
                paddingLeft = 0,
                paddingRight = 0,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                size = UDim2.new(1, 0, 0.13, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                TextContainer = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 1,
                    paddingBottom = 1,
                    paddingLeft = 1,
                    paddingRight = 1,
                    size = UDim2.fromScale(0.5, 1),
                    position = UDim2.fromScale(0.25, 0)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    }),
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Text = text,
                        TextColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 1, 0),
                        Font = Enum.Font.Bangers,
                        TextXAlignment = Enum.TextXAlignment.Center
                    })
                }),
                CrewTitleAContainer = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 1,
                    paddingBottom = 1,
                    paddingLeft = 1,
                    paddingRight = 1,
                    size = UDim2.fromScale(0.5, 1),
                    position = UDim2.fromScale(0, 0)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    }),
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        RichText = true,
                        TextScaled = true,
                        Text = v3,
                        TextColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 1, 0),
                        Font = Enum.Font.Bangers,
                        TextXAlignment = Enum.TextXAlignment.Left
                    })
                }),
                CrewTitleBContainer = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 1,
                    paddingBottom = 1,
                    paddingLeft = 1,
                    paddingRight = 1,
                    size = UDim2.fromScale(0.5, 1),
                    position = UDim2.fromScale(0.5, 0)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    }),
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        RichText = true,
                        TextScaled = true,
                        Text = v4,
                        TextColor3 = Color3.new(1, 1, 1),
                        Size = UDim2.new(1, 0, 1, 0),
                        Font = Enum.Font.Bangers,
                        TextXAlignment = Enum.TextXAlignment.Right
                    })
                })
            }),
            ClanAFlag = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingTop = 0,
                paddingBottom = 0.5,
                paddingLeft = 0,
                paddingRight = 0.5,
                backgroundColor = backgroundColor,
                size = UDim2.new(xScale, 0, 0.385, 0),
                position = UDim2.new(0, 0, 0.13, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1
                }, {
                    Flag = createElement(Flag, {
                        flagColor = clanColorOurs,
                        userId = self.props.clanOwnerOurs
                    })
                })
            }),
            ClanA = createElement(PaddedContainer, {
                paddingTop = 0,
                paddingBottom = 0.5,
                paddingLeft = 0.5,
                paddingRight = 0,
                backgroundColor = backgroundColor,
                size = UDim2.new(1 - xScale, 0, 0.385, 0),
                position = UDim2.new(xScale, 0, 0.13, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Grid = createElement(horizontalSquareGrid, {
                    exposePaddedContainerProps = true,
                    component = avatarComponent,
                    items = self.props.clanMembersOurs,
                    numItems = self.props.numPlayersPerTeam
                })
            }),
            ClanBFlag = createElement(PaddedContainer, {
                paddingTop = 0.5,
                paddingBottom = 0,
                paddingLeft = 0,
                paddingRight = 0.5,
                backgroundColor = backgroundColor,
                size = UDim2.new(xScale, 0, 0.385, 0),
                position = UDim2.new(0, 0, 0.515, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1
                }, {
                    Flag = createElement(Flag, {
                        flagColor = clanColorTheirs,
                        userId = self.props.clanOwnerTheirs
                    })
                })
            }),
            ClanB = createElement(PaddedContainer, {
                paddingTop = 0.5,
                paddingBottom = 0,
                paddingLeft = 0.5,
                paddingRight = 0,
                backgroundColor = backgroundColor,
                size = UDim2.new(1 - xScale, 0, 0.385, 0),
                position = UDim2.new(xScale, 0, 0.515, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Grid = createElement(horizontalSquareGrid, {
                    exposePaddedContainerProps = true,
                    component = avatarComponent,
                    items = self.props.clanMembersTheirs,
                    numItems = self.props.numPlayersPerTeam
                })
            }),
            FooterContainer = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingTop = 1,
                paddingBottom = 0,
                paddingLeft = 0,
                paddingRight = 0,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                size = UDim2.new(1, 0, 0.1, 0),
                position = UDim2.fromScale(0, 0.9)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                UnacceptMatchmaking = createElement(TextButton, {
                    text = "UNACCEPT BATTLE",
                    cornerRadius = 4,
                    backgroundColor = Color3.fromRGB(255, 58, 43),
                    size = UDim2.fromScale(1, 1),
                    onClick = self.props.onUnAcceptBattleInvite
                })
            })
        })
    })
end

function Responses.didMount(self)
    self.maid:GiveTask(Interval.every(0.5):Connect(function()
        self:setState({
            dots = self.state.dots % 4 + 1
        })
    end))
end

function Responses.willUnmount(self)
    self.maid:DoCleaning()
end

return Responses
