local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Grid = require(ReplicatedStorage.EzUi.Grid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

local function button(props)
    return createElement("TextButton", {
        BorderSizePixel = 1,
        BorderColor3 = Color3.new(0.3, 0.3, 0.3),
        BackgroundTransparency = 0,
        BackgroundColor3 = props.color or Color3.new(0.1, 0.1, 0.1),
        Size = props.size,
        Position = props.position,
        Text = "",
        Selectable = true,
        [Roact.Event.Activated] = props.onClicked
    }, {
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LineHeight = 0.7,
            TextScaled = true,
            ZIndex = 10,
            Size = UDim2.new(0.9, 0, 1, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Text = props.title,
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextColor3 = Color3.fromRGB(255, 255, 255)
        })
    })
end

local Keypad = Roact.PureComponent:extend("Keypad")

Keypad.defaultProps = {
    title = "Keypad",
    anchorPoint = Vector2.new(0.5, 0.5),
    position = UDim2.new(0.5, 0, 0.5, 0)
}

function Keypad.init(self)
    self:setState({
        code = ""
    })
end

function Keypad.render(self)
    local items = {}

    for i = 1, 9 do
        table.insert(items, {
            title = tostring(i),
            onClicked = function()
                if self.props.onClicked then
                    self.props.onClicked(i)
                end

                self:setState({
                    code = self.state.code .. tostring(i)
                })
            end
        })
    end

    table.insert(items, {
        title = "Clear",
        color = Color3.fromRGB(235, 60, 0),
        onClicked = function()
            if self.props.onClicked then
                self.props.onClicked(-2)
            end

            self:setState({
                code = ""
            })
        end
    })
    table.insert(items, {
        title = tostring(0),
        onClicked = function()
            if self.props.onClicked then
                self.props.onClicked(0)
            end

            self:setState({
                code = self.state.code .. tostring(0)
            })
        end
    })
    table.insert(items, {
        title = "Enter",
        color = Color3.fromRGB(25, 200, 53),
        onClicked = function()
            local code = self.state.code

            if self.props.onClicked then
                self.props.onClicked(-1)
            end

            if self.props.onSubmit then
                self.props.onSubmit(code)
            end

            self:setState({
                code = ""
            })
        end
    })

    return createElement("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.new(0.2, 0.2, 0.2),
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = 0.8333333333333333
        }),
        Close = createElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://4933143781",
            AnchorPoint = Vector2.new(0.5, 0.5),
            ZIndex = 3,
            Position = UDim2.new(0, 0, 0),
            Size = UDim2.new(0.1, 0, 0.1, 0),
            Selectable = true,
            [Roact.Event.MouseButton1Down] = self.props.onClickClose
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        }),
        Code = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0.08333333333333333, 0),
            Position = UDim2.new(0, 0, 0.9166666666666666, 0)
        }, {
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LineHeight = 0.7,
                TextScaled = true,
                ZIndex = 10,
                Size = UDim2.new(0.9, 0, 0.7, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.state.code,
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextColor3 = Color3.fromRGB(255, 255, 255)
            })
        }),
        Title = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Position = UDim2.new(0, 0, 0, 0)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 10
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LineHeight = 0.7,
                TextScaled = true,
                ZIndex = 10,
                Size = UDim2.new(0.9, 0, 0.7, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.props.title or "",
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextColor3 = Color3.fromRGB(255, 255, 255)
            }, {
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.new(0.1, 0.1, 0.1),
                    Enabled = self.props.active
                })
            })
        }),
        Buttons = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0.8333333333333333, 0),
            Position = UDim2.new(0, 0, 0.08333333333333333, 0)
        }, {
            Grid = Roact.createElement(Grid, {
                aspectRatio = 1,
                paddingRatio = 100,
                rowsPerPage = 4,
                colsPerRow = 3,
                component = button,
                items = items
            })
        })
    })
end

function Keypad.didMount(self)
    self:setState({
        code = ""
    })
end

return Keypad
