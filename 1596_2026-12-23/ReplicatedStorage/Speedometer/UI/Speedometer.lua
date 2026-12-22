local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local HyperChromeConsts = require(ReplicatedStorage.HyperChrome.HyperChromeConsts)
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local SpeedometerUtils = require(ReplicatedStorage.Speedometer.SpeedometerUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local createElement = Roact.createElement

local function comma(p1)
    local v1, v2, v3 = string.match(p1, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

local t1 = {}

table.insert(t1, NumberSequenceKeypoint.new(0, 0))

for i = 1, 3 do
    local v4 = i * 0.25

    table.insert(t1, NumberSequenceKeypoint.new(v4 - 0.007, 0))
    table.insert(t1, NumberSequenceKeypoint.new(v4 - 0.006, 1))
    table.insert(t1, NumberSequenceKeypoint.new(v4 + 0.006, 1))
    table.insert(t1, NumberSequenceKeypoint.new(v4 + 0.007, 0))
end

table.insert(t1, NumberSequenceKeypoint.new(1, 0))

local sequence = NumberSequence.new(t1)
local Speedometer = Roact.PureComponent:extend("Speedometer")

Speedometer.defaultProps = {
    metric = "MPH",
    locked = false,
    lockEnabled = true,
    ejectEnabled = true,
    missilesEnabled = false,
    showMissileCount = false,
    missileCount = 0,
    missileMax = 10,
    weaponLabel = "MISSILE",
    weaponCooldownStart = 0,
    weaponCooldownEnd = 0,
    enabled = true,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function Speedometer.init(self)
    self:setState({
        ejectOpen = false
    })
    self.color_strokeRef = Roact.createRef()
    self.color_frameRef = Roact.createRef()
    self.color_frame2Ref = Roact.createRef()
    self.weaponReloadRatio, self.setWeaponReloadRatio = Roact.createBinding(1)
end

function Speedometer._updateWeaponReloadRatio(self)
    local weaponCooldownStart = self.props.weaponCooldownStart
    local weaponCooldownEnd = self.props.weaponCooldownEnd
    local v5 = if weaponCooldownStart < weaponCooldownEnd then math.clamp((os.clock() - weaponCooldownStart) / (weaponCooldownEnd - weaponCooldownStart), 0, 1) else 1

    if v5 ~= self.weaponReloadRatio:getValue() then
        self.setWeaponReloadRatio(v5)
    end
end

function Speedometer.didMount(self)
    self.maid = Maid.new()
    self:_updateWeaponReloadRatio()
    self.maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_updateWeaponReloadRatio()
    end))

    local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()

    assert(LocalVehicleModel, "No local vehicle model")
    self.maid:GiveTask(VehicleUtils.getTireHealthChangedSignal(LocalVehicleModel):Connect(function()
        self:setState({
            _c = math.random()
        })
    end))
    self.maid:GiveTask(VehicleUtils.getTireMaxHealthChangedSignal(LocalVehicleModel):Connect(function()
        self:setState({
            _c = math.random()
        })
    end))

    local function setColor(color)
        local value = self.color_strokeRef:getValue()
        local value2 = self.color_frameRef:getValue()
        local value3 = self.color_frame2Ref:getValue()

        if value then
            value.Color = color
        end

        if value2 then
            value2.BackgroundColor3 = color
        end

        if value3 then
            value3.BackgroundColor3 = color
        end
    end

    local function hyperChromeUpdated()
        if LocalVehicleModel:GetAttribute(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME) == HyperChromeConsts.COLOR_SHIFT_NAME then
            self.maid.hyperShiftParticleRainbowHeartbeat = RunService.Heartbeat:Connect(function()
                local h = os.clock() % HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME / HyperChromeConsts.RAINBOW_ANIMATION_CYCLE_TIME
                local color = Color3.fromHSV(h, 1, 1)
                local value = self.color_strokeRef:getValue()
                local value2 = self.color_frameRef:getValue()
                local value3 = self.color_frame2Ref:getValue()

                if value then
                    value.Color = color
                end

                if value2 then
                    value2.BackgroundColor3 = color
                end

                if value3 then
                    value3.BackgroundColor3 = color
                end
            end)
        else
            self.maid.hyperShiftParticleRainbowHeartbeat = nil

            local color = self.props.color
            local value = self.color_strokeRef:getValue()
            local value2 = self.color_frameRef:getValue()
            local value3 = self.color_frame2Ref:getValue()

            if value then
                value.Color = color
            end

            if value2 then
                value2.BackgroundColor3 = color
            end

            if value3 then
                value3.BackgroundColor3 = color
            end
        end
    end

    task.spawn(hyperChromeUpdated)
    self.maid:GiveTask(LocalVehicleModel:GetAttributeChangedSignal(HyperChromeConsts.HYPERCHROME_NAME_ATTRIBUTE_NAME):Connect(hyperChromeUpdated))
end

function Speedometer.render(self)
    if not self.props.enabled then
        return
    end

    local LocalVehicleModel = VehicleUtils.GetLocalVehicleModel()

    if not LocalVehicleModel then
        return
    end

    local tireHealth = VehicleUtils.getTireHealth(LocalVehicleModel)
    local tireMaxHealth = VehicleUtils.getTireMaxHealth(LocalVehicleModel)

    if RunService:IsRunning() then
        assert(tireHealth and tireMaxHealth, "No health or maxHealth")
    else
        tireHealth = 75
        tireMaxHealth = 150
    end

    local xScale = tireHealth / tireMaxHealth
    local v6 = self.props.missileCount / math.max(self.props.missileMax, 1)
    local t2 = {}
    local passengers = self.props.passengers and #self.props.passengers > 0

    if self.state.ejectOpen and self.props.passengers then
        for i, passenger in ipairs(self.props.passengers) do
            local Name = passenger.Name

            t2[Name] = createElement("TextButton", {
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, 0, 0.7, 0),
                AnchorPoint = Vector2.new(0, 0),
                Text = "",
                LayoutOrder = 10 - i,
                [Roact.Event.MouseButton1Down] = function()
                    self:setState({
                        ejectOpen = false
                    })

                    if self.props.onClickEjectName then
                        self.props.onClickEjectName(Name)
                    end
                end
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.25, 0)
                }),
                Title = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Text = passenger.DisplayName or Name,
                    Font = Enum.Font.Oswald,
                    TextColor3 = Color3.new(1, 1, 1),
                    Size = UDim2.new(1, 0, 1, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0)
                })
            })
        end
    end

    local props = {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }
    local children = {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 3.653
        }),
        Layout = createElement("UIListLayout", {
            Padding = UDim.new(0.1, 0),
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder
        }),
        Top = createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 2,
            Size = UDim2.new(1, 0, 0.622, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            Layout = createElement("UIListLayout", {
                Padding = UDim.new(0.02, 0),
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center
            }),
            SpeedFrame = createElement("Frame", {
                BackgroundTransparency = 0.4,
                LayoutOrder = 2,
                BackgroundColor3 = Color3.new(0, 0, 0),
                AnchorPoint = Vector2.new(1, 0),
                Size = UDim2.fromScale(1, 1)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 3.65
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.2, 0)
                }),
                HealthBar = xScale < 1 and createElement("TextLabel", {
                    BackgroundTransparency = 0,
                    Text = "",
                    TextScaled = true,
                    BackgroundColor3 = Color3.fromHex("cb342a"),
                    Size = UDim2.new(0.85, 0, 0.1, 0),
                    Position = UDim2.new(0.5, 0, 0.05, 0),
                    AnchorPoint = Vector2.new(0.5, 0),
                    TextColor3 = Color3.new(1, 1, 1),
                    TextXAlignment = Enum.TextXAlignment.Right
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Inner = createElement("Frame", {
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                        Size = UDim2.new(xScale, 0, 1, 0)
                    }, {
                        Value = createElement("Frame", {
                            BackgroundTransparency = 0,
                            BackgroundColor3 = Color3.new(1, 1, 1),
                            Size = UDim2.new(math.min(1 / xScale, 2), 0, 1, 0)
                        }, {
                            UICorner = createElement("UICorner", {
                                CornerRadius = UDim.new(1, 0)
                            }),
                            UIGradient = createElement("UIGradient", {
                                Rotation = 90,
                                Color = ColorSequence.new({
                                    ColorSequenceKeypoint.new(0, Color3.fromRGB(101, 216, 99)),
                                    ColorSequenceKeypoint.new(1, Color3.fromRGB(89, 201, 113))
                                }),
                                Offset = Vector2.new(0, 0)
                            })
                        })
                    })
                }),
                Frame = createElement("Frame", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.fromScale(1, 1)
                }, {
                    UIScale = createElement("UIScale", {
                        Scale = 1.12
                    }),
                    Speed = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.448, 0, 1, 0),
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(0.56, 0, 0, 0),
                        TextColor3 = Color3.new(1, 1, 1),
                        Text = self.props.speed:map(function(p6)
                            return ("%03d"):format(if self.props.metric == "KMH" then SpeedometerUtils.miToKm(p6) else p6)
                        end),
                        FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold)
                    }),
                    Metric = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        TextScaled = true,
                        Size = UDim2.new(0.446, 0, 1, 0),
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(0.946, 0, 0, 0),
                        TextColor3 = Color3.new(1, 1, 1),
                        Text = self.props.metric,
                        FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold)
                    })
                })
            }),
            Lock = createElement("ImageButton", {
                BackgroundTransparency = 0.4,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Image = if self.props.locked then "rbxassetid://71577520827873" else "rbxassetid://86590101205504",
                Size = UDim2.new(1, 0, 1, 0),
                Visible = true,
                LayoutOrder = 0,
                [Roact.Event.MouseButton1Down] = self.props.onClickLock
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 1
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                })
            }),
            Eject = createElement("ImageButton", {
                BackgroundTransparency = 0.4,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Image = if passengers then "rbxassetid://103872829713949" else "rbxassetid://79742487381595",
                ImageColor3 = if self.state.ejectOpen then Color3.fromRGB(214, 77, 87) else Color3.new(1, 1, 1),
                Size = UDim2.new(1, 0, 1, 0),
                Visible = true,
                LayoutOrder = 1,
                AutoButtonColor = passengers == true,
                [Roact.Event.MouseButton1Down] = if passengers then function()
                    local ejectOpen = not self.state.ejectOpen

                    self:setState({
                        ejectOpen = ejectOpen
                    })

                    if self.props.onClickEject then
                        self.props.onClickEject(ejectOpen)
                    end
                end else nil
            }, {
                Analog = not passengers and createElement("Frame", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(1, 1),
                    Rotation = self.props.speed:map(function(p7)
                        return math.lerp(-135, 135, (math.clamp(p7 / 300, 0, 1))) + 90
                    end)
                }, {
                    Line = createElement("Frame", {
                        BackgroundColor3 = Color3.fromRGB(210, 66, 94),
                        AnchorPoint = Vector2.new(0.92, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromScale(0.5, 1)
                    }, {
                        AspectRatio = createElement("UIAspectRatioConstraint", {
                            AspectRatio = 9
                        }),
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(1, 0)
                        })
                    })
                }),
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 1
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                List = createElement(
                    "Frame",
                    {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(2, 0, 0.8, 0),
                        Position = UDim2.new(1, 0, -0.2, 0),
                        AnchorPoint = Vector2.new(1, 1),
                        Visible = self.props.ejectOpen
                    },
                    Dictionary.merge({
                        ListLayout = createElement("UIListLayout", {
                            HorizontalAlignment = Enum.HorizontalAlignment.Center,
                            VerticalAlignment = Enum.VerticalAlignment.Bottom,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            FillDirection = Enum.FillDirection.Vertical,
                            Padding = UDim.new(0.2, 0)
                        })
                    }, t2)
                )
            })
        }),
        Bottom = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 0.317, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.23, 0)
            }),
            Amount = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                Size = UDim2.fromScale(1, 1),
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(0.98, 0, 0.45, 0),
                TextColor3 = Color3.new(1, 1, 1),
                Text = self.props.distance:map(function(p8)
                    local isKMH = self.props.metric == "KMH"
                    local v7 = if isKMH then SpeedometerUtils.miToKm(p8) else p8
                    local v8 = if isKMH then "km" else "mi"
                    local v9 = math.floor(v7 + 0.5)
                    local v10, v11, v12 = string.match(v9, "^([^%d]*%d)(%d*)(.-)$")

                    return ("%s %s"):format(v10 .. v11:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v12, v8)
                end),
                Font = Enum.Font.Oswald,
                TextXAlignment = Enum.TextXAlignment.Right
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 3.41
                })
            }),
            Meter = createElement("Frame", {
                BackgroundTransparency = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0.65, 0, 0.3, 0),
                Position = UDim2.new(0.015, 0, 0.1, 0),
                AnchorPoint = Vector2.new(0, 0)
            }, {
                UIGradient = createElement("UIGradient", {
                    Transparency = sequence
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                Inner = createElement("Frame", {
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Size = self.props.accelRatio:map(function(xScale)
                        return UDim2.new(xScale, 0, 1, 0)
                    end)
                }, {
                    Value = createElement("Frame", {
                        BackgroundTransparency = 0,
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Size = self.props.accelRatio:map(function(p9)
                            return UDim2.new(1 / p9, 0, 1, 0)
                        end)
                    }, {
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(1, 0)
                        }),
                        UIGradient = createElement("UIGradient", {
                            Rotation = 0,
                            Transparency = sequence,
                            Offset = Vector2.new(0, 0)
                        })
                    })
                })
            }),
            NitroBar = createElement("TextButton", {
                BackgroundTransparency = 0,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(0.65, 0, 0.3, 0),
                Position = UDim2.new(0.015, 0, 0.6, 0),
                AnchorPoint = Vector2.new(0, 0),
                Text = "",
                [Roact.Event.MouseButton1Down] = self.props.onClickBar
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                Inner = createElement("Frame", {
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Size = self.props.barRatio:map(function(xScale)
                        return UDim2.new(xScale, 0, 1, 0)
                    end)
                }, {
                    Value = createElement("Frame", {
                        BackgroundTransparency = 0,
                        BackgroundColor3 = Color3.new(1, 1, 1),
                        Size = self.props.barRatio:map(function(p10)
                            return UDim2.new(math.min(1 / p10, 2), 0, 1, 0)
                        end)
                    }, {
                        UICorner = createElement("UICorner", {
                            CornerRadius = UDim.new(1, 0)
                        }),
                        UIGradient = createElement("UIGradient", {
                            Rotation = 90,
                            Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0, Color3.fromRGB(204, 105, 207)),
                                ColorSequenceKeypoint.new(1, Color3.fromRGB(164, 65, 167))
                            }),
                            Offset = Vector2.new(0, 0)
                        })
                    })
                })
            })
        })
    }

    children.Missiles = self.props.missilesEnabled and createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.2, 0)
    }, {
        BarHolder = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, -0.3, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.4, 0)
            }),
            Amount = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                Size = UDim2.fromScale(1, 1),
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0.03, 0, 0.45, 0),
                TextColor3 = Color3.new(1, 1, 1),
                Text = if self.props.showMissileCount then ("MISSILES %02d of %02d"):format(self.props.missileCount, self.props.missileMax) else self.weaponReloadRatio:map(function(p11)
                    if p11 >= 1 then
                        return (("%s READY"):format(self.props.weaponLabel))
                    end

                    return "RELOADING"
                end),
                FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                TextXAlignment = Enum.TextXAlignment.Left
            }),
            MissilesBar = createElement("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                AnchorPoint = Vector2.new(0, 0)
            }, {
                UIPadding = createElement("UIPadding", {
                    PaddingBottom = UDim.new(0.1, 0),
                    PaddingTop = UDim.new(0.1, 0),
                    PaddingLeft = UDim.new(0.01, 0),
                    PaddingRight = UDim.new(0.01, 0)
                }),
                Inner = createElement("Frame", {
                    BackgroundTransparency = 0,
                    ClipsDescendants = true,
                    Size = if self.props.showMissileCount then UDim2.new(v6, 0, 1, 0) else self.weaponReloadRatio:map(function(xScale)
                        return UDim2.new(xScale, 0, 1, 0)
                    end),
                    BackgroundColor3 = Color3.fromRGB(131, 47, 54)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(0.4, 0)
                    })
                })
            })
        })
    })

    return createElement("Frame", props, children)
end

function Speedometer.willUnmount(self)
    self.maid:Destroy()
end

return Speedometer
