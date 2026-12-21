local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local Grid = require(ReplicatedStorage.EzUi.Grid)
local GridUtils = require(ReplicatedStorage.EzUi.GridUtils)
local rewardCardComponent = require(script.Parent.rewardCardComponent)
local RewardSpinnerConsts = require(ReplicatedStorage.RewardSpinner.RewardSpinnerConsts)
local RewardSpinner = Roact.PureComponent:extend("RewardSpinner")

RewardSpinner.defaultProps = {
    aspectRatio = 2.75,
    cornerPixel = 4,
    colsPerRow = 5.5,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0.5, 0, 0.5, 0),
    anchorPoint = Vector2.new(0.5, 0.5),
    primaryColor = Color3.fromRGB(215, 131, 255)
}

function RewardSpinner.init(self)
    self.maid = Maid.new()
    self.openMaid = Maid.new()
    self.index, self.updateIndex = Roact.createBinding((math.ceil(self.props.colsPerRow * 0.5 + 0.5)))
    self.ticked, self.updateTicked = Roact.createBinding(false)
    self.onFinished = function()
        local collectRewardRemote = ReplicatedStorage:FindFirstChild(RewardSpinnerConsts.COLLECT_REWARD_REMOTE_NAME)

        if collectRewardRemote then
            collectRewardRemote:FireServer(self.props.config.topic)
        end

        self.openMaid:GiveTask(task.delay(1, function()
            self.props.close()
        end))
    end
    self.playTick = function()
        if Players.LocalPlayer then
            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 156286438)
        end
    end
end

function RewardSpinner.render(self)
    if not self.props.config then
        return
    end

    local primaryColor = self.props.config.primaryColor or self.props.primaryColor
    local aspectRatio = self.props.aspectRatio
    local xScale = 1 - 0.03125 / aspectRatio
    local v1 = xScale / 0.1515625 * aspectRatio
    local v2 = 1 - 1 / v1 - 0.10309278350515465 / v1
    local v3 = v2 / 1 * v1
    local v4 = 1 - 0.03125 / aspectRatio
    local v5 = v4 / 0.8015625 * aspectRatio
    local v6 = 1 - 0.038986354775828465 / v5
    local v7 = 1.138568129330254 * (v6 / 0.9610136452241715 * v5)
    local colsPerRow = self.props.colsPerRow
    local v8 = 64 * v7 * 0.8015625 * 0.9610136452241715 * 0.8782961460446247
    local gridProps = {
        rowsPerPage = 1,
        infHorizontal = true,
        aspectRatio = v7,
        items = self.props.config.items,
        component = rewardCardComponent,
        verticalPaddingRatio = v8 / v7,
        colsPerRow = colsPerRow
    }

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, self.props.cornerPixel)
        }),
        Top = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Position = UDim2.new(0.015625 / aspectRatio, 0, 0.015625, 0),
            Size = UDim2.new(xScale, 0, 0.1515625, 0)
        }, {
            Icon = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1 / v1, 0, 1, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, self.props.cornerPixel)
                }),
                Circle = createElement("Frame", {
                    Size = UDim2.new(0.9, 0, 0.9, 0),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = primaryColor
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Image = createElement("ImageLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, 0, 1, 0),
                        Image = self.props.config.iconImageId
                            and "rbxassetid://" .. tostring(self.props.config.iconImageId)
                            or nil
                    })
                })
            }),
            Title = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(v2, 0, 1, 0),
                Position = UDim2.new(1 / v1 + 0.10309278350515465 / v1, 0, 0, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, self.props.cornerPixel)
                }),
                Container = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    Size = UDim2.new(0.5 - 0.10309278350515465 / v3, 0, 1, 0),
                    Position = UDim2.new(0.10309278350515465 / v3, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = self.props.config.title,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        Font = Enum.Font.Bangers,
                        TextColor3 = primaryColor
                    })
                })
            })
        }),
        Body = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Position = UDim2.new(0.015625 / aspectRatio, 0, 0.1828125, 0),
            Size = UDim2.new(v4, 0, 0.8015625, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, self.props.cornerPixel)
            }),
            InnerBody = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 0,
                Position = UDim2.new(0.019493177387914232 / v5, 0, 0.019493177387914232, 0),
                Size = UDim2.new(v6, 0, 0.9610136452241715, 0)
            }, {
                Container = createElement("Frame", {
                    BackgroundTransparency = 0,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    BackgroundColor3 = Color3.new(0.4, 0.4, 0.4),
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, self.props.cornerPixel)
                    }),
                    Slider = createElement("Frame", {
                        BorderSizePixel = 0,
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 0.8782961460446247, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = self.index:map(function(p3)
                            return UDim2.new(
                                -(p3 - colsPerRow * 0.5 - 0.5) * GridUtils.getScaleX(gridProps) - (p3 - colsPerRow * 0.5 - 0.5) / v8,
                                0,
                                0.5,
                                0
                            )
                        end)
                    }, {
                        Grid = createElement(Grid, gridProps)
                    })
                })
            }),
            ArrowTop = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.125 / v5, 0, 0.0625, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.019493177387914232, 0)
            }, {
                Icon = createElement("ImageLabel", {
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://10065704207",
                    Rotation = 180,
                    ImageColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0.5, 0)
                })
            }),
            ArrowBottom = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = UDim2.new(0.125 / v5, 0, 0.0625, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.9805068226120858, 0)
            }, {
                Icon = createElement("ImageLabel", {
                    BackgroundTransparency = 1,
                    Image = "rbxassetid://10065704207",
                    Rotation = 0,
                    ImageColor3 = Color3.new(0, 0, 0),
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, -0.5, 0)
                })
            })
        }),
        Bottom = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundTransparency = 1,
            Position = UDim2.new(0.005, 0, 1, 0),
            Size = UDim2.new(xScale, 0, 0.1515625, 0)
        }, {
            Title = self.props.config.extraText and createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 10)
                }),
                Container = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0, 0, 0, 0)
                }, {
                    Text = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        LineHeight = 1,
                        TextScaled = true,
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Text = self.props.config.extraText .. " ",
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Font = Enum.Font.Bangers,
                        TextColor3 = primaryColor
                    })
                })
            }) or nil
        })
    })
end

function RewardSpinner._spin(self)
    local n1 = 0
    local duration = self.props.config.duration
    local startTime = os.clock()
    local v9 = false
    local v10 = math.ceil(self.props.colsPerRow * 0.5 + 0.5)
    local v11 = #self.props.config.items - math.floor(self.props.colsPerRow * 0.5 + 0.5)
    local winIndex = self.props.config.winIndex

    if v11 < winIndex then
        warn("winIndex is > maxVisibleIndex, player will see empty space")
    end

    winIndex += math.clamp(math.random() - 0.5, -0.48, 0.48)
    self.maid.spinHeartbeat = RunService.Heartbeat:Connect(function()
        local alpha = (os.clock() - startTime) / duration

        if alpha >= 1 then
            alpha = 1

            if not v9 then
                v9 = true
                self.onFinished()

                if self.props.onFinished then
                    self.props.onFinished()
                end

                self.maid.spinHeartbeat = nil
            end
        else
            v9 = false
        end

        local v12 = v10 + (winIndex - v10) * (1 - math.pow(1 - alpha, 2))
        local v13 = v12 % 1
        local v14 = n1 % 1
        local v15 = v12 - n1 > 0

        if v15 and v13 > 0.5 and v14 < 0.5 or not v15 and v13 < 0.5 and v14 > 0.5 then
            self.playTick()
        end

        n1 = v12
        self.updateIndex(v12)
    end)
end

function RewardSpinner.didMount(self)
    if self.props.config then
        self:_spin()
    end
end

function RewardSpinner.didUpdate(self, prevProps, _)
    if self.props.config ~= prevProps.config then
        self.openMaid:DoCleaning()

        if self.props.config then
            self:_spin()
        end
    end
end

function RewardSpinner.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        config = state.rewardSpinnerConfig
    }
end, function(dispatch)
    return {
        close = function()
            dispatch({
                type = "setRewardSpinnerConfig",
                items = nil
            })
        end
    }
end)(RewardSpinner)
