local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local MinimapRodux = require(script.Parent.MinimapRodux)
local color = Color3.new(0, 0, 0)
local udim = UDim.new(0, 2)
local v1 = UDim.new(0, 6)
local color2 = Color3.fromRGB(79, 109, 252)
local color3 = Color3.fromRGB(220, 60, 60)
local SidebarMinimapHolder = Roact.PureComponent:extend("SidebarMinimapHolder")

function SidebarMinimapHolder.render(self)
    local v2 = self.props.controlsEnabled ~= false
    local v3 = self.props.isTopbar == true
    local mapProps = Dictionary.merge(
        Dictionary.merge({
            showToggleButton = false,
            square = true,
            anchorPoint = Vector2.new(0.5, 0.5),
            position = UDim2.new(0.5, 0, 0.5, 0),
            size = UDim2.new(1, 0, 1, 0)
        }, self.props.minimapProps or {}),
        {
            showToggleButton = false,
            square = true,
            noBorder = true,
            anchorPoint = Vector2.new(0.5, 0.5),
            position = UDim2.new(0.5, 0, 0.5, 0),
            size = UDim2.new(1, 0, 1, 0),
            time = Dictionary.None
        }
    )
    local open = mapProps.open
    local yScale = if open then 0.82 else 0
    local v4 = if open then 0.18000000000000005 else 1
    local mapSlotChildren = {}

    if open then
        mapSlotChildren.MapShell = createElement("Frame", {
            BackgroundTransparency = 1,
            ZIndex = 2,
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            Map = createElement(MinimapRodux, mapProps)
        })
    end

    return createElement("Frame", {
        BackgroundTransparency = 0.4,
        BackgroundColor3 = color,
        LayoutOrder = self.props.displayOrder,
        Size = self.props.size or UDim2.new(1, 0, 1, 0),
        Visible = self.props.enabled ~= false
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = if open then 0.82 else 4,
            DominantAxis = Enum.DominantAxis.Width
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = v1
        }),
        Padding = createElement("UIPadding", {
            PaddingBottom = udim,
            PaddingLeft = udim,
            PaddingRight = udim,
            PaddingTop = udim
        }),
        Column = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            ListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 0),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Top
            }),
            MapSlot = createElement("Frame", {
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                LayoutOrder = if v3 then 3 else 1,
                Size = UDim2.new(1, 0, yScale, 0)
            }, mapSlotChildren),
            BottomBar = createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, v4, 0)
            }, {
                Row = createElement("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0)
                }, {
                    Time = createElement("TextLabel", {
                        Active = false,
                        BackgroundTransparency = 1,
                        TextStrokeTransparency = 1,
                        TextScaled = true,
                        ZIndex = 1,
                        FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                        Text = self.props.time,
                        TextColor3 = Color3.fromRGB(241, 241, 241),
                        Position = UDim2.new(0, 0, 0, 0),
                        Size = UDim2.new(0.9, 0, 0.97, 0)
                    }, {}),
                    Toggle = createElement("TextButton", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        AutoButtonColor = true,
                        BackgroundColor3 = if open then color3 else color2,
                        Interactable = v2 and mapProps.onToggle ~= nil,
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        Text = "",
                        ZIndex = 2,
                        [Roact.Event.Activated] = function()
                            if v2 and mapProps.onToggle then
                                mapProps.onToggle(not open)
                            end
                        end
                    }, {
                        Aspect = createElement("UIAspectRatioConstraint", {
                            AspectRatio = 1,
                            DominantAxis = Enum.DominantAxis.Height
                        }),
                        Corner = createElement("UICorner", {
                            CornerRadius = v1
                        }),
                        Plus = createElement("ImageLabel", {
                            BackgroundTransparency = 1,
                            Image = "rbxassetid://111688800829935",
                            Size = UDim2.new(1, 0, 1, 0),
                            Rotation = if open then 45 else 0
                        })
                    })
                })
            })
        })
    })
end

return SidebarMinimapHolder
