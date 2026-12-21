local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local TextButton = require(ReplicatedStorage.PersistentCrew.UI.TextButton)
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local Welcome = Roact.PureComponent:extend("Welcome")

function Welcome.render(self)
    return createElement("Frame", {
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        Size = UDim2.new(0.36363636363636365, 0, 1, 0),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1.7777777777777777
        }),
        UICorners = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        ContainerMessage = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            verticalPaddingRatio = 96,
            aspectRatio = 1.7777777777777777
        }, {
            Topbar = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingTop = 0,
                paddingLeft = 0,
                paddingRight = 0,
                paddingBottom = 0.5,
                zIndex = 2,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                size = UDim2.new(1, 0, 0.25, 0)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Icon = createElement("ImageLabel", {
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://12598895668",
                    ZIndex = 3,
                    Size = UDim2.new(1, 0, 1.3, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0, 0.5)
                }, {
                    UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                        AspectRatio = 2
                    })
                }),
                TitleContainer = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingLeft = 2,
                    paddingRight = 2,
                    paddingTop = 2,
                    paddingBottom = 2,
                    size = UDim2.new(0.5, 0, 1, 0),
                    position = UDim2.new(0.15, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Welcome!",
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                })
            }),
            Body = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingTop = 0.5,
                paddingLeft = 0,
                paddingRight = 0,
                paddingBottom = 0.5,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                size = UDim2.new(1, 0, 0.6, 0),
                position = UDim2.new(0, 0, 0.25, 0)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                BodyContainer = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingLeft = 2,
                    paddingRight = 2,
                    paddingTop = 2,
                    paddingBottom = 2,
                    size = UDim2.new(1, 0, 1, 0),
                    position = UDim2.new(0, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        RichText = true,
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Text = (" - One crew becomes <font color=\"rgb(252, 40, 47)\">CRIMINALS</font>, the other <font color=\"rgb(42, 204, 255)\">POLICE</font>.\n- <font color=\"rgb(252, 40, 47)\">CRIMINALS</font>, rob <u>%d</u> of the <u>%d</u> locations listed!\n- <font color=\"rgb(42, 204, 255)\">POLICE</font>, slow them down!\n- Arrests & deaths count as <u>time penalties</u>.\n- Teams switch next round.\n- The quickest crew to speedrun will claim victory & climb the ranks!"):format(
                            PersistentCrewBattleConsts.NUM_ROBBERIES_TO_FINISH_ROUND,
                            PersistentCrewBattleConsts.NUM_ROBBERIES_AVAILABLE
                        ),
                        TextColor3 = Color3.new(1, 1, 1)
                    })
                })
            }),
            Footer = createElement(PaddedContainer, {
                backgroundTransparency = 0,
                paddingTop = 0.5,
                paddingLeft = 0,
                paddingRight = 0,
                paddingBottom = 0,
                backgroundColor = Color3.new(0.2, 0.2, 0.2),
                position = UDim2.new(0, 0, 0.85, 0),
                size = UDim2.new(1, 0, 0.15, 0)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                UIListLayout = createElement("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    SortOrder = Enum.SortOrder.LayoutOrder
                }),
                CloseContainer = createElement("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 10,
                    Size = UDim2.new(0.2, 0, 1, 0)
                }, {
                    Container = createElement(PaddedContainer, {
                        backgroundTransparency = 1
                    }, {
                        Button = createElement(TextButton, {
                            text = "READY",
                            size = UDim2.new(1, 0, 1, 0),
                            position = UDim2.new(1, 0, 0, 0),
                            anchorPoint = Vector2.new(1, 0),
                            backgroundColor = Color3.fromRGB(88, 172, 246),
                            onClick = self.props.onClickClose
                        })
                    })
                })
            })
        })
    })
end

return Welcome
