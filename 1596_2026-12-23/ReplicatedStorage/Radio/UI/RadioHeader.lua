local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local createElement = Roact.createElement

local function RadioHeader(props)
    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = RadioTheme.BLACK,
        Position = props.position,
        Size = props.size
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(8, 3),
            Size = UDim2.new(1, -80, 1, 0)
        }, {
            Layout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Bottom,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 19)
            }),
            Radio = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextSize = 96,
                LayoutOrder = 1,
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 100),
                FontFace = RadioTheme.FONT,
                Text = props.title or "Radio",
                TextColor3 = RadioTheme.WHITE,
                TextYAlignment = Enum.TextYAlignment.Bottom
            }, {
                Padding = createElement("UIPadding", {
                    PaddingBottom = UDim.new(0, -8)
                })
            }),
            Station = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextSize = 52,
                LayoutOrder = 2,
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 70),
                FontFace = RadioTheme.FONT,
                Text = "/ " .. (props.stationTitle or ""),
                TextColor3 = RadioTheme.SUBTITLE,
                TextYAlignment = Enum.TextYAlignment.Bottom
            }, {
                Padding = createElement("UIPadding", {
                    PaddingBottom = UDim.new(0, 2)
                })
            })
        }),
        Close = createElement("TextButton", {
            AutoButtonColor = true,
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.RED,
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -4, 0, 4),
            Size = UDim2.fromOffset(50, 50),
            FontFace = RadioTheme.CLOSE_FONT,
            Text = "X",
            TextColor3 = RadioTheme.WHITE,
            TextSize = 46,
            [Roact.Event.Activated] = props.onClose
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = RadioTheme.PANEL_CORNER
            })
        })
    })
end

return RadioHeader
