local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Dictionary = require(ReplicatedStorage.Std.Dictionary)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement
local Elapsed = require(script.Parent.Elapsed)
local BattleRobberyStatus = require(script.Parent.BattleRobberyStatus)
local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)
local BattleCrewInfo = Roact.PureComponent:extend("BattleCrewInfo")

BattleCrewInfo.defaultProps = {
    attacking = false,
    backgroundColor = Color3.new(0, 0, 0),
    size = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5),
    position = UDim2.fromScale(0.5, 0.5)
}

function BattleCrewInfo.render(self)
    local t1 = {}
    local n1 = 0
    local backgroundColor = ColorUtils.saturateBy(self.props.backgroundColor, -0.9)

    for rowIndex, value in self.props.robberiesCompleted do
        if value.robberyCompleted then
            n1 += 1
        end

        local robberyType = value.robberyType
        local element = createElement(BattleRobberyStatus, {
            rowIndex = rowIndex,
            robberyType = value.robberyType,
            robberyCompleted = value.robberyCompleted,
            backgroundColor = backgroundColor
        })

        t1["Robbery_" .. tostring(robberyType)] = element
    end

    return createElement(
        "Frame",
        {
            BorderSizePixel = 0,
            BackgroundColor3 = self.props.backgroundColor,
            Size = self.props.size,
            AnchorPoint = self.props.anchorPoint,
            Position = self.props.position
        },
        Dictionary.merge(self.props[Roact.Children], {
            UICorners = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            TitleContainer = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Font = Enum.Font.Bangers,
                    Text = self.props.clanName,
                    TextColor3 = ColorUtils.brightenBy(self.props.backgroundColor, -0.5)
                })
            }),
            TakenContainer = self.props.attacking and createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = self.props.backgroundColor,
                Size = UDim2.new(0.5, -2, 0.8, 0),
                AnchorPoint = Vector2.new(0, 0),
                Position = UDim2.new(0, 0, 1, 4)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                ElapsedContainer = createElement(Elapsed, {
                    prefix = "Time Taken: ",
                    font = Enum.Font.FredokaOne,
                    textColor = ColorUtils.brightenBy(self.props.backgroundColor, -0.5),
                    createdAt = self.props.createdAt,
                    elapsed = self.props.elapsed,
                    disabled = self.props.disabled
                })
            }),
            RobberyList = self.props.attacking and createElement(
                "Frame",
                {
                    BorderSizePixel = 0,
                    BackgroundColor3 = self.props.backgroundColor,
                    Size = UDim2.new(0.5, -2, 0.8, 0),
                    AnchorPoint = Vector2.new(0, 0),
                    Position = UDim2.new(0.5, 2, 1, 4)
                },
                Dictionary.merge({
                    UICorners = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 4)
                    }),
                    TitleContainer = createElement("Frame", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0)
                    }, {
                        Text = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            LineHeight = 1,
                            TextScaled = true,
                            Size = UDim2.new(0.9, 0, 0.8, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Font = Enum.Font.FredokaOne,
                            Text = ("Checklist (%d/%d)"):format(
                                n1,
                                PersistentCrewBattleConsts.NUM_ROBBERIES_TO_FINISH_ROUND
                            ),
                            TextColor3 = ColorUtils.brightenBy(self.props.backgroundColor, -0.5)
                        })
                    })
                }, t1)
            ),
            BeatContainer = not self.props.attacking and createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = self.props.backgroundColor,
                Size = UDim2.new(0.5, -2, 0.8, 0),
                AnchorPoint = Vector2.new(0, 0),
                Position = UDim2.new(0, 0, 1, 4)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                ElapsedContainer = createElement(Elapsed, {
                    prefix = "Time Taken: ",
                    font = Enum.Font.FredokaOne,
                    textColor = ColorUtils.brightenBy(self.props.backgroundColor, -0.5),
                    createdAt = self.props.createdAt,
                    elapsed = self.props.elapsed,
                    disabled = self.props.disabled
                })
            }),
            Help = not self.props.attacking and createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = self.props.backgroundColor,
                Size = UDim2.new(0.5, -2, 0.8, 0),
                AnchorPoint = Vector2.new(0, 0),
                Position = UDim2.new(0.5, 2, 1, 4)
            }, {
                UICorners = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 4)
                }),
                TitleContainer = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Beat their time!",
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.9, 0, 0.8, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Font = Enum.Font.FredokaOne,
                        TextColor3 = ColorUtils.brightenBy(self.props.backgroundColor, -0.5)
                    })
                })
            })
        })
    )
end

return BattleCrewInfo
