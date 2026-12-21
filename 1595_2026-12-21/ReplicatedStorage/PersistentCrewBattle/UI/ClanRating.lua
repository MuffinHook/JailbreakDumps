local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Flag = require(ReplicatedStorage.PersistentCrew.UI.Flag)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)

local function colorCompAvg(color: Color3)
    if not color then
        return 0
    end

    return (color.R + color.G + color.B) / 3
end

local ClanRating = Roact.PureComponent:extend("ClanRating")

function ClanRating.render(self)
    local aspectRatio = self.props.aspectRatio
    local paddingRatio = self.props.paddingRatio

    if typeof(self.props.clanRating) ~= "string" then
        error("clanRating must be a string but is: " .. typeof(self.props.clanRating) .. " " .. tostring(self.props.clanRating))
    end

    local clanRating = self.props.clanRating
    local clanFlagColor = self.props.clanFlagColor
    local color = if (if not clanFlagColor then 0 else (clanFlagColor.R + clanFlagColor.G + clanFlagColor.B) / 3) < 0.2 then Color3.new(1, 1, 1) elseif (if not clanFlagColor then 0 else (clanFlagColor.R + clanFlagColor.G + clanFlagColor.B) / 3) > 0.8 then Color3.new(0, 0, 0) else ColorUtils.brightenBy(clanFlagColor, -0.5)

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(55, 57, 62),
        Size = self.props.size,
        Position = self.props.position
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Container = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0,
            paddingBottom = 0,
            paddingLeft = 0,
            paddingRight = 0,
            aspectRatio = self.props.aspectRatio,
            verticalPaddingRatio = 1 / paddingRatio
        }, {
            Rank = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingTop = 1,
                paddingLeft = 1,
                paddingRight = 0.5,
                paddingBottom = 1,
                size = UDim2.fromScale(1 / aspectRatio, 1)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Font = Enum.Font.FredokaOne,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Text = tostring(self.props.index),
                    TextColor3 = Color3.new(1, 1, 1)
                })
            }),
            FlagContainer = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingLeft = 0.5,
                paddingRight = 0.5,
                size = UDim2.fromScale(1.5 / aspectRatio, 1),
                position = UDim2.fromScale(1 / aspectRatio, 0)
            }, {
                Flag = createElement(Flag, {
                    userId = self.props.ownerUserId,
                    flagColor = self.props.clanFlagColor
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.new(1, 1, 1)
                })
            }),
            ClanName2 = createElement(PaddedContainer, {
                backgroundTransparency = 1,
                paddingLeft = 0.5,
                paddingRight = 1,
                size = UDim2.fromScale(1 - 2.5 / aspectRatio - 0.2, 1),
                position = UDim2.fromScale(2.5 / aspectRatio, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    LineHeight = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = self.props.ownerName .. "'s " .. self.props.clanName,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Font = Enum.Font.Bangers,
                    TextColor3 = self.props.clanFlagColor
                }, {
                    UIStroke = createElement("UIStroke", {
                        Transparency = 0.6,
                        Thickness = 2,
                        Color = color
                    })
                })
            }),
            CrewView = self.props.showCrewView and createElement("Frame", {
                BackgroundTransparency = 1,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(0.1, 0, 1, 0),
                Position = UDim2.new(0.8, 0, 0, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                UIStroke = createElement("UIStroke", {
                    Transparency = 0.5,
                    Thickness = 2,
                    Color = Color3.new(1, 1, 1)
                }),
                Text = createElement("TextButton", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = "View Crew",
                    TextTransparency = 0.3,
                    Font = Enum.Font.FredokaOne,
                    LineHeight = 1,
                    TextScaled = true,
                    TextColor3 = Color3.new(1, 1, 1),
                    [Roact.Event.Activated] = function()
                        self.props.attemptViewClanId(self.props.ownerUserId)
                    end
                })
            }),
            Right = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.1, 0, 1, 0),
                Position = UDim2.new(0.9, 0, 0, 0)
            }, {
                UIStroke = createElement("UIStroke", {
                    Transparency = 0.5,
                    Thickness = 2,
                    Color = Color3.new(1, 1, 1)
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                Info = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    Title = createElement("Frame", {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 0.4, 0),
                        Position = UDim2.new(0, 0, 0, 0)
                    }, {
                        Text = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Text = "Rating",
                            TextTransparency = 0.3,
                            LineHeight = 1,
                            TextScaled = true,
                            Size = UDim2.new(1, 0, 1, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Font = Enum.Font.FredokaOne,
                            TextColor3 = Color3.new(0.6, 0.6, 0.6)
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
                            Text = clanRating,
                            Font = Enum.Font.FredokaOne,
                            TextColor3 = Color3.new(1, 1, 1)
                        })
                    })
                })
            })
        })
    })
end

return ClanRating
