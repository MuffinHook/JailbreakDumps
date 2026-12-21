local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local ReportCrew = Roact.PureComponent:extend("ReportCrew")

ReportCrew.defaultProps = {
    position = UDim2.fromScale(0.5, 0.5),
    size = UDim2.fromScale(0.9, 0.9)
}

function ReportCrew.init(self)
    self.explainBoxRef = Roact.createRef()
    self.reportButtons = PersistentCrewBattleConsts.CLAN_REPORT_OPTIONS
    self:setState({
        selectedButton = Roact.None
    })
    self.close = function()
        self.explainBoxRef:getValue().Text = ""
        self:setState({
            selectedButton = Roact.None
        })
        self.props.onClose()
    end
    self.attemptSubmit = function()
        if self.state.selectedButton == nil then
            return
        end

        local Text = self.explainBoxRef:getValue().Text

        self.props.onSubmit(self.state.selectedButton.name, Text)
        self.close()
    end
end

function ReportCrew.render(self)
    local backgroundColor = Color3.new(0.2, 0.2, 0.2)

    local function button(props)
        return createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0.5,
            paddingBottom = 0.5,
            paddingLeft = 0.5,
            paddingRight = 0.5,
            size = props.size,
            position = props.position
        }, {
            Button = createElement("TextButton", {
                AutoButtonColor = not props.disabled,
                BackgroundColor3 = props.bgColor,
                BackgroundTransparency = 0,
                Size = UDim2.fromScale(1, 1),
                Position = UDim2.fromScale(0, 0.5),
                AnchorPoint = Vector2.new(0, 0.5),
                Text = "",
                TextScaled = true,
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextXAlignment = Enum.TextXAlignment.Left,
                Selectable = true,
                [Roact.Event.Activated] = props.onClicked
            }, {
                Stroke = createElement("UIStroke", {
                    Thickness = 1.5,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = Color3.new(0.1, 0.1, 0.1)
                }),
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 8)
                }),
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 1,
                    paddingBottom = 1,
                    paddingLeft = 2,
                    paddingRight = 2
                }, {
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Size = UDim2.fromScale(1, 0.9),
                        Position = UDim2.fromScale(0, 0.5),
                        AnchorPoint = Vector2.new(0, 0.5),
                        Text = props.text,
                        LineHeight = props.lineHeight,
                        Font = props.font,
                        TextColor3 = Color3.fromRGB(255, 255, 255)
                    })
                })
            })
        })
    end

    local buttonsChildren = {}

    for key, reportButton in self.reportButtons do
        local v1 = self.state.selectedButton == reportButton

        table.insert(
            buttonsChildren,
            button({
                size = UDim2.fromScale(1, 1 / #self.reportButtons),
                position = UDim2.fromScale(0, 1 / #self.reportButtons * (key - 1)),
                text = reportButton.title,
                font = Enum.Font.FredokaOne,
                bgColor = if v1 then Color3.fromRGB(251, 121, 121) else Color3.fromRGB(88, 172, 246),
                onClicked = function()
                    self:setState({
                        selectedButton = reportButton
                    })
                end
            })
        )
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = Vector2.new(0.5, 0.5)
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 0.75
        }),
        Container = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            aspectRatio = 0.75,
            verticalPaddingRatio = 85.33333333333333,
            paddingNone = true
        }, {
            Header = createElement(PaddedContainer, {
                paddingBottom = 0.5,
                backgroundColor = backgroundColor,
                size = UDim2.fromScale(1, 0.15)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 2,
                    paddingBottom = 2,
                    paddingLeft = 2,
                    paddingRight = 2
                }, {
                    Title = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Report Crew?",
                        LineHeight = 0.7,
                        TextScaled = true,
                        Size = UDim2.fromScale(1, 0.9),
                        Position = UDim2.fromScale(0, 0.5),
                        AnchorPoint = Vector2.new(0, 0.5),
                        Font = Enum.Font.LuckiestGuy,
                        TextColor3 = Color3.fromRGB(255, 255, 255),
                        TextXAlignment = Enum.TextXAlignment.Left
                    })
                })
            }),
            Body = createElement(PaddedContainer, {
                paddingTop = 0.5,
                paddingBottom = 0.5,
                backgroundColor = backgroundColor,
                size = UDim2.fromScale(1, 0.7),
                position = UDim2.fromScale(0, 0.15)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Inner = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 2,
                    paddingBottom = 2,
                    paddingLeft = 2,
                    paddingRight = 2
                }, {
                    Buttons = createElement(PaddedContainer, {
                        backgroundTransparency = 1,
                        paddingBottom = 0.25,
                        paddingTop = 0.5,
                        paddingRight = 0.5,
                        paddingLeft = 0.5,
                        size = UDim2.fromScale(1, 0.75)
                    }, buttonsChildren),
                    Explain = createElement(PaddedContainer, {
                        backgroundTransparency = 0,
                        paddingTop = 0.5,
                        backgroundColor = Color3.fromRGB(150, 150, 150),
                        size = UDim2.fromScale(1, 0.25),
                        position = UDim2.fromScale(0, 0.75)
                    }, {
                        Corner = createElement("UICorner", {
                            CornerRadius = UDim.new(0, 4)
                        }),
                        Inner = createElement(PaddedContainer, {
                            backgroundTransparency = 1,
                            paddingTop = 2,
                            paddingBottom = 2,
                            paddingLeft = 2,
                            paddingRight = 2
                        }, {
                            Box = createElement("TextBox", {
                                BackgroundTransparency = 1,
                                BorderSizePixel = 0,
                                Size = UDim2.fromScale(1, 1),
                                Font = Enum.Font.FredokaOne,
                                TextScaled = true,
                                ClearTextOnFocus = false,
                                Text = "",
                                TextWrapped = true,
                                PlaceholderText = "Tell us more...",
                                TextXAlignment = Enum.TextXAlignment.Left,
                                TextYAlignment = Enum.TextYAlignment.Top,
                                TextColor3 = Color3.fromRGB(255, 255, 255),
                                [Roact.Ref] = self.explainBoxRef
                            }, {
                                TextSizeConstraint = createElement("UITextSizeConstraint", {
                                    MinTextSize = 1,
                                    MaxTextSize = 20
                                })
                            })
                        })
                    })
                })
            }),
            Footer = createElement(PaddedContainer, {
                paddingTop = 0.5,
                backgroundColor = backgroundColor,
                size = UDim2.fromScale(1, 0.15),
                position = UDim2.fromScale(0, 0.85)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Buttons = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingTop = 0.5,
                    paddingBottom = 0.5,
                    paddingLeft = 0.5,
                    paddingRight = 0.5,
                    size = UDim2.fromScale(1, 0.7)
                }, {
                    NevermindButton = button({
                        text = "Nevermind",
                        lineHeight = 0.7,
                        size = UDim2.fromScale(0.6, 1),
                        font = Enum.Font.LuckiestGuy,
                        bgColor = Color3.fromRGB(88, 172, 246),
                        onClicked = self.close
                    }),
                    SubmitButton = button({
                        text = "Submit",
                        lineHeight = 0.7,
                        size = UDim2.fromScale(0.4, 1),
                        position = UDim2.fromScale(0.6, 0),
                        font = Enum.Font.LuckiestGuy,
                        disabled = self.state.selectedButton == nil,
                        bgColor = if self.state.selectedButton ~= nil then Color3.fromRGB(251, 121, 121) else Color3.new(0.5, 0.5, 0.5),
                        onClicked = self.attemptSubmit
                    })
                }),
                Help = createElement(PaddedContainer, {
                    backgroundTransparency = 1,
                    paddingNone = true,
                    size = UDim2.fromScale(1, 0.3),
                    position = UDim2.fromScale(0, 0.7)
                }, {
                    Inner = createElement(PaddedContainer, {
                        backgroundTransparency = 1,
                        paddingNone = true
                    }, {
                        Title = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Text = "All reports must be honest. If you are caught abusing this system, you may be banned from the game.",
                            TextScaled = true,
                            Size = UDim2.fromScale(0.8, 1.6),
                            Position = UDim2.fromScale(0.5, 0.3),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Font = Enum.Font.FredokaOne,
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            TextXAlignment = Enum.TextXAlignment.Center
                        })
                    })
                })
            })
        })
    })
end

return ReportCrew
