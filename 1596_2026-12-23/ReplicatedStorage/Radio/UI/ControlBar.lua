local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RadioTheme = require(ReplicatedStorage.Radio.UI.RadioTheme)
local RadioIcons = require(ReplicatedStorage.Radio.UI.RadioIcons)
local PillSlider = require(ReplicatedStorage.Radio.UI.PillSlider)
local createElement = Roact.createElement
local ControlBar = Roact.PureComponent:extend("ControlBar")

ControlBar.defaultProps = {
    width = 558,
    height = 52
}

function ControlBar.init(self)
    self.textBoxRef = Roact.createRef()
end

function ControlBar._renderPlayButton(self)
    local props = self.props

    return createElement("TextButton", {
        Text = "",
        AutoButtonColor = true,
        BorderSizePixel = 0,
        BackgroundColor3 = RadioTheme.BLUE_EDGE,
        Position = UDim2.fromOffset(4, 5),
        Size = UDim2.fromOffset(49, 46),
        [Roact.Event.Activated] = props.onPlayToggled
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        }),
        Face = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.BLUE,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4)
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = RadioTheme.SMALL_CORNER
            }),
            Icon = if props.isPlaying then RadioIcons.pause({
                size = UDim2.fromOffset(20, 26),
                position = UDim2.fromScale(0.5, 0.5),
                anchorPoint = Vector2.new(0.5, 0.5)
            }) else RadioIcons.play({
                width = 26,
                height = 30,
                size = UDim2.fromOffset(26, 30),
                position = UDim2.new(0.5, 2, 0.5, 0),
                anchorPoint = Vector2.new(0.5, 0.5)
            })
        })
    })
end

function ControlBar._renderSongId(self)
    local props = self.props
    local t1 = {
        Position = UDim2.fromOffset(58, 5),
        Size = UDim2.fromOffset(226, 46)
    }

    if not props.hasRadioPass then
        return createElement("TextButton", {
            Text = "",
            AutoButtonColor = true,
            BorderSizePixel = 0,
            BackgroundColor3 = RadioTheme.BLUE_EDGE,
            Position = t1.Position,
            Size = t1.Size,
            [Roact.Event.Activated] = props.onUpgrade
        }, {
            Corner = createElement("UICorner", {
                CornerRadius = RadioTheme.PANEL_CORNER
            }),
            Border = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = RadioTheme.WHITE,
                Position = UDim2.fromOffset(1, 1),
                Size = UDim2.new(1, -2, 1, -2)
            }, {
                Corner = createElement("UICorner", {
                    CornerRadius = RadioTheme.SMALL_CORNER
                }),
                Face = createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundColor3 = RadioTheme.BLUE,
                    Position = UDim2.fromOffset(2, 2),
                    Size = UDim2.new(1, -4, 1, -4)
                }, {
                    Corner = createElement("UICorner", {
                        CornerRadius = UDim.new(0, 3)
                    }),
                    Label = createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Text = "Upgrade your Radio",
                        TextSize = 29,
                        Position = UDim2.fromOffset(5, 0),
                        Size = UDim2.new(1, -40, 1, 0),
                        FontFace = RadioTheme.FONT_REGULAR,
                        TextColor3 = RadioTheme.WHITE,
                        TextXAlignment = Enum.TextXAlignment.Left
                    }),
                    Robux = RadioIcons.robux({
                        size = UDim2.fromOffset(28, 28),
                        position = UDim2.new(1, -5, 0.5, 0),
                        anchorPoint = Vector2.new(1, 0.5)
                    })
                })
            })
        })
    end

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = RadioTheme.TEXTBOX_BG,
        Position = t1.Position,
        Size = t1.Size
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        }),
        Box = createElement("TextBox", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(6, 0),
            Size = UDim2.new(1, -11, 1, 0),
            FontFace = RadioTheme.FONT_REGULAR,
            Text = props.songIdText or "",
            PlaceholderText = "Song ID",
            PlaceholderColor3 = RadioTheme.TEXTBOX_TEXT:Lerp(RadioTheme.TEXTBOX_BG, 0.5),
            TextColor3 = RadioTheme.TEXTBOX_TEXT,
            TextSize = 43,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            [Roact.Ref] = self.textBoxRef,
            [Roact.Change.Text] = function(p4)
                local text = p4.Text:gsub("%D+", "")

                if text ~= p4.Text then
                    p4.Text = text
                elseif props.onSongIdChanged then
                    props.onSongIdChanged(text)
                end
            end,
            [Roact.Event.FocusLost] = function(p5, p6)
                if p6 and props.onSongIdSubmitted then
                    props.onSongIdSubmitted(p5.Text)
                end
            end
        })
    })
end

function ControlBar.render(self)
    local props = self.props

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundColor3 = RadioTheme.BLACK,
        Position = props.position,
        Size = UDim2.fromOffset(props.width, props.height)
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = RadioTheme.PANEL_CORNER
        }),
        Play = self:_renderPlayButton(),
        SongId = self:_renderSongId(),
        Volume = createElement(PillSlider, {
            width = 154,
            height = 46,
            position = UDim2.fromOffset(287, 5),
            value = props.volume,
            onChanged = props.onVolumeChanged,
            icon = RadioIcons.speaker({
                size = UDim2.fromOffset(33, 26),
                position = UDim2.new(1, 0, 0.5, 0),
                anchorPoint = Vector2.new(1, 0.5)
            })
        }),
        Bass = createElement(PillSlider, {
            width = 106,
            height = 46,
            position = UDim2.fromOffset(448, 5),
            value = props.bass,
            onChanged = props.onBassChanged,
            icon = RadioIcons.bass({
                size = UDim2.fromOffset(37, 23),
                position = UDim2.new(1, -3, 0.5, 0),
                anchorPoint = Vector2.new(1, 0.5)
            })
        })
    })
end

return ControlBar
