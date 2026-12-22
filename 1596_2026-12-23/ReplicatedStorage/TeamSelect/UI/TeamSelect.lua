local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ControllerImage = require(ReplicatedStorage.ControllerImage)
require(ReplicatedStorage.EzUi.Countdown)
require(ReplicatedStorage.EzUi.EzUtils)
require(ReplicatedStorage.EzUi.PaddedContainer)
require(ReplicatedStorage.EzUi.paddedScrollingGrid)
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)
local AllUpdateText = require(ReplicatedStorage.TeamSelect.AllUpdateText)
local TeamSelectImageAssets = require(ReplicatedStorage.TeamSelect.TeamSelectImageAssets)
local createElement = Roact.createElement
local Localization = require(ReplicatedStorage.Module.Localization)
local Settings = require(ReplicatedStorage.Resource.Settings)
require(ReplicatedStorage.Std.ColorUtils)
require(ReplicatedStorage.Std.Interval)
require(ReplicatedStorage.TeamSelect.TeamSelectConsts)
local _ = {
    Police = "rbxassetid://126029642561403",
    Criminal = "rbxassetid://76768027667374",
    Prison = "rbxassetid://92321803810937"
}
local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TeamSelect = Roact.PureComponent:extend("TeamSelect")

TeamSelect.defaultProps = {
    aspectRatio = 1.75,
    verticalPaddingRatio = 64,
    size = UDim2.fromScale(1, 1),
    position = UDim2.fromScale(0.5, 0.5),
    anchorPoint = Vector2.new(0.5, 0.5)
}

function TeamSelect.init(self)
    self.maid = Maid.new()
end

function TeamSelect.render(self)
    local function buttonComponent(serverButton, key)
        return createElement("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.4,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            LayoutOrder = key or 0,
            [Roact.Event.Activated] = serverButton.onClicked,
            [Roact.Change.GuiState] = function(p3)
                local GuiState = p3.GuiState
                local UIScale = p3.UIScale
                local v6 = GuiState == Enum.GuiState.Hover
                local v7 = GuiState == Enum.GuiState.Press

                TweenService:Create(UIScale, tweenInfo, {
                    Scale = v6 and 1.05 or v7 and 0.95 or 1
                }):Play()
            end
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                AspectRatio = 6.51
            }),
            ImageLabel = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Image = "rbxassetid://" .. tostring(serverButton.image or 0),
                Position = UDim2.fromScale(0.921913, 0.5),
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1)
            }, {
                UIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
                UIScale = createElement("UIScale", {
                    Scale = 0.9
                })
            }),
            TextLabel = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                Size = UDim2.fromScale(0.815, 1),
                Text = serverButton.text,
                TextColor3 = serverButton.textColor or Color3.new(1, 1, 1),
                TextXAlignment = Enum.TextXAlignment.Right
            }, {
                UIPadding = createElement("UIPadding", {
                    PaddingTop = UDim.new(-0.1, 0)
                })
            }),
            UIPadding = createElement("UIPadding", {
                PaddingBottom = UDim.new(0, 1),
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 3),
                PaddingTop = UDim.new(0, 1)
            }),
            UIScale = createElement("UIScale"),
            Gamepad = self.props.isGamepad and serverButton.gamepadKey and ControllerImage:GetRoactImageLabel(serverButton.gamepadKey, "Dark", {
                ZIndex = 4,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.fromScale(-0.01, 0.5),
                Size = UDim2.fromScale(1.2, 1.2)
            })
        })
    end

    local scrollingFrameChildren = {}
    local t1 = {}
    local t2 = {}
    local v1
    local v2 = AllUpdateText:split("\n")
    local v3 = false

    for key, value in v2 do
        local v8 = value:gsub("^%s+", "")

        if v8:sub(1, 9) == "[version:" or key == #v2 then
            if v1 ~= nil then
                table.insert(t1, v1)
            end

            v1 = ""
            v3 = false
        elseif not v3 then
            table.insert(t2, v8)
            v3 = true
        elseif v1 == "" then
            v1 = v8
        else
            v1 ..= "\n" .. v8
        end
    end

    assert(#t1 == #t2)

    local t3 = {}
    local t4 = {}

    for i = #t1, 1, -1 do
        table.insert(t3, t1[i])
        table.insert(t4, t2[i])
    end

    for key, _ in t3 do
        local str = t3[key]
        local text = t4[key]
        local _, v9 = str:gsub("\n", "")
        local v10 = v9 + 1

        table.insert(
            scrollingFrameChildren,
            createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                TextScaled = true,
                Size = UDim2.fromScale(0.9, 0.21),
                Text = text,
                LayoutOrder = key * 3,
                Font = Enum.Font.SourceSansBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.new(1, 1, 1)
            }, {
                Stroke = createElement("UIStroke", {
                    Thickness = 1,
                    Color = Color3.new(0.4, 0.2, 0.2),
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
                })
            })
        )
        table.insert(
            scrollingFrameChildren,
            createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                RichText = true,
                TextScaled = true,
                Size = UDim2.fromScale(0.95, 0.17 * v10),
                Text = str,
                LayoutOrder = key * 3 + 1,
                Font = Enum.Font.SourceSansBold,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Color3.new(1, 1, 1)
            })
        )
        table.insert(
            scrollingFrameChildren,
            createElement("Frame", {
                BorderSizePixel = 0,
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Color3.new(1, 1, 1),
                LayoutOrder = key * 3 + 2
            })
        )
    end

    scrollingFrameChildren.ListLayout = createElement("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(0, 3)
    })

    Color3.fromHex("6687ce")
    Color3.fromHex("de4833")
    Color3.fromRGB(253, 123, 49)

    local function getText(text, _)
        return createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0.5),
            FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
            Position = UDim2.fromScale(0.5, 0.47),
            Size = UDim2.fromScale(1, 0.3),
            Text = text,
            TextColor3 = Color3.new(1, 1, 1)
        })
    end

    local function getNumPlayers(p5)
        if not p5 then
            p5 = 0
        end

        local text = p5 .. " Player" .. (if p5 == 1 then "" else "s")

        return createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            TextTransparency = 0.3,
            AnchorPoint = Vector2.new(0.5, 1),
            FontFace = Font.fromEnum(Enum.Font.Oswald),
            Position = UDim2.fromScale(0.5, 0.99),
            Size = UDim2.fromScale(1, 0.19),
            Text = text,
            TextColor3 = Color3.new(1, 1, 1)
        })
    end

    local function getButton(p6, str, backgroundColor3, p7, p8, p9)
        local image = if p6 == Settings.EnumTeam.Police then "rbxassetid://126029642561403" else "rbxassetid://76768027667374"

        return createElement("TextButton", {
            BackgroundColor3 = backgroundColor3,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(1, 0, 1, 0),
            Text = "",
            [Roact.Event.Activated] = function()
                self.props.onTeamSelected(p6)
            end,
            [Roact.Change.GuiState] = function(p10)
                local GuiState = p10.GuiState
                local UIScale = p10.UIScale
                local BG = p10.BG
                local v11 = GuiState == Enum.GuiState.Hover
                local v12 = GuiState == Enum.GuiState.Press

                TweenService:Create(UIScale, tweenInfo, {
                    Scale = v11 and 1.05 or v12 and 0.95 or 1
                }):Play()
                TweenService:Create(BG, tweenInfo, {
                    ImageTransparency = if v11 then 0.7 else 0.8
                }):Play()
            end,
            Selectable = true,
            LayoutOrder = p8 or 0
        }, {
            UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                AspectRatio = 0.97
            }),
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.1, 0)
            }),
            UIScale = createElement("UIScale", {
                Scale = 1
            }),
            BG = createElement("ImageLabel", {
                BackgroundTransparency = 1,
                ImageTransparency = 0.8,
                Image = image,
                ScaleType = Enum.ScaleType.Crop,
                Size = UDim2.fromScale(1, 1)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.1, 0)
                })
            }),
            Text = getText(str:upper()),
            NumPlayers = getNumPlayers(p7),
            Gamepad = self.props.isGamepad and ControllerImage:GetRoactImageLabel(p9, "Dark", {
                ZIndex = 4,
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(0.5, 0, 0.55, 0),
                Size = UDim2.fromScale(0.35, 0.35)
            })
        })
    end

    local innerChildren = {}

    for key, serverButton in self.props.serverButtons do
        table.insert(innerChildren, buttonComponent(serverButton, key))
    end

    innerChildren.UIListLayout = createElement("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0.02, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center
    })

    local props = {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    }
    local children = {
        BadimoLogo = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.05, 0.05),
            Position = UDim2.new(0, 5, 1, -5),
            AnchorPoint = Vector2.new(0, 1),
            Image = TeamSelectImageAssets.BadimoLogo
        }, {
            UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
                AspectRatio = 2
            })
        }),
        RightContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(0.99, 0.6),
            Size = UDim2.fromScale(0.25, 1)
        }, {
            Inner = createElement("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.fromScale(0.856, 1)
            }, innerChildren),
            uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
        })
    }
    local frameProps = {
        BackgroundTransparency = 1,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }
    local frameChildren = {}
    local middleContainerProps = {
        BackgroundTransparency = 0.4,
        Size = UDim2.new(0.28, 0, 0.267, 0),
        Position = UDim2.new(0.5, 0, 0.481, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Color3.new(0, 0, 0)
    }
    local middleContainerChildren = {
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = 1.998
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.1, 0)
        })
    }
    local jailbreakLogoProps = {
        BackgroundTransparency = 1
    }
    local y = if self.props.ismallScreen then 0.7 else 1

    jailbreakLogoProps.AnchorPoint = Vector2.new(0.5, y)
    jailbreakLogoProps.Image = TeamSelectImageAssets.JailbreakLogo
    jailbreakLogoProps.Position = UDim2.fromScale(0.5, -0.274973)
    jailbreakLogoProps.Size = UDim2.fromScale(0.686338, 0.624126)
    jailbreakLogoProps.ScaleType = Enum.ScaleType.Fit
    middleContainerChildren.JailbreakLogo = createElement("ImageLabel", jailbreakLogoProps, {
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = 2.2
        }),
        UIScale = createElement("UIScale", {
            Scale = if self.props.ismallScreen then 1 else 1.5
        })
    })

    local containerProps = {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 0.5)
    }
    local containerChildren = {
        UIListLayout = createElement("UIListLayout", {
            Padding = UDim.new(0.07, 0),
            SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center
        }),
        UIScale = createElement("UIScale", {
            Scale = 0.91
        }),
        Police = getButton(
            Settings.EnumTeam.Police,
            Localization:FormatByKey("Teams.TeamPolice"),
            Color3.fromRGB(0, 138, 251),
            self.props.numPolice,
            nil,
            Enum.KeyCode.ButtonL1
        )
    }
    local v4 = self.props.allowCriminal == true
    local str2 = Localization:FormatByKey("Teams.TeamCriminal")
    local v5 = if v4 then Settings.EnumTeam.Criminal else Settings.EnumTeam.Prisoner

    containerChildren.Criminal = getButton(
        v5,
        str2,
        Color3.fromRGB(255, 149, 7),
        self.props.numCriminals,
        1,
        Enum.KeyCode.ButtonR1
    )
    middleContainerChildren.Container = createElement("Frame", containerProps, containerChildren)
    middleContainerChildren.UpdateContainer = createElement("Frame", {
        BackgroundTransparency = 0.4,
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        Position = UDim2.fromScale(0.5, 1.1),
        Size = UDim2.fromScale(0.96875, 1.05)
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0.1, 0)
        }),
        Frame = createElement("Frame", {
            BackgroundTransparency = 0.4,
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundColor3 = Color3.new(),
            Position = UDim2.fromScale(0.5, 0.170874),
            Size = UDim2.fromScale(0.96, 0.776072)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.1, 0)
            }),
            ScrollingFrame = createElement("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 10,
                BackgroundColor3 = Color3.new(1, 1, 1),
                ScrollBarImageColor3 = Color3.new(1, 1, 1),
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                ElasticBehavior = Enum.ElasticBehavior.Always,
                VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Right,
                VerticalScrollBarInset = Enum.ScrollBarInset.None
            }, scrollingFrameChildren)
        }),
        Text = createElement("TextLabel", {
            BackgroundTransparency = 1,
            Text = "UPDATES",
            TextScaled = true,
            ZIndex = 2,
            AnchorPoint = Vector2.new(0.5, 0),
            FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
            Position = UDim2.fromScale(0.5, 1.85261e-7),
            Size = UDim2.fromScale(1, 0.170874),
            TextColor3 = Color3.new(1, 1, 1)
        })
    })
    frameChildren.MiddleContainer = createElement("Frame", middleContainerProps, middleContainerChildren)
    children.Frame = createElement("Frame", frameProps, frameChildren)

    return createElement("Frame", props, children)
end

function TeamSelect.willUnmount(self)
    self.maid:Destroy()
end

return TeamSelect
