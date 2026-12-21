local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local Roact = require(ReplicatedStorage.Roact)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement
local PlacerButton = Roact.PureComponent:extend("PlacerButton")

function PlacerButton.init(self)
    self:setState({
        hovered = false,
        pressed = false
    })
    self.onMouseEnter = function()
        self:setState({
            hovered = true
        })
    end
    self.onMouseLeave = function()
        self:setState({
            hovered = false
        })
    end
    self.onMouseDown = function()
        self:setState({
            pressed = true
        })

        if self.props.onMouseDown then
            self.props.onMouseDown()
        end
    end
    self.onMouseUp = function()
        self:setState({
            pressed = false
        })

        if self.props.onMouseUp then
            self.props.onMouseUp()
        end
    end
end

function PlacerButton.render(self)
    local state = self.state
    local bgColor = self.props.bgColor

    if state.pressed then
        bgColor = ColorUtils.brightenBy(bgColor, -0.2)
    elseif state.hovered then
        bgColor = ColorUtils.brightenBy(bgColor, -0.1)
    end

    return createElement(PaddedContainer, {
        paddingTop = 0.5,
        paddingBottom = 0.5,
        paddingLeft = 0.5,
        paddingRight = 0.5,
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio,
        backgroundColor = bgColor,
        size = self.props.size,
        position = self.props.position
    }, {
        Icon = self.props.icon and createElement("ImageButton", {
            BackgroundTransparency = 1,
            Image = self.props.icon,
            Size = UDim2.fromScale(1, 1),
            ImageColor3 = ColorUtils.brightenBy(bgColor, -0.7),
            Selectable = true,
            [Roact.Event.Activated] = self.props.onClick,
            [Roact.Event.MouseEnter] = self.onMouseEnter,
            [Roact.Event.MouseLeave] = self.onMouseLeave,
            [Roact.Event.SelectionGained] = self.onMouseEnter,
            [Roact.Event.SelectionLost] = self.onMouseLeave,
            [Roact.Event.MouseButton1Down] = self.onMouseDown,
            [Roact.Event.MouseButton1Up] = self.onMouseUp
        }),
        Button = self.props.text and createElement("TextButton", {
            BackgroundTransparency = 1,
            Text = "",
            Size = UDim2.fromScale(1, 1),
            Selectable = true,
            [Roact.Event.Activated] = self.props.onClick,
            [Roact.Event.MouseEnter] = self.onMouseEnter,
            [Roact.Event.MouseLeave] = self.onMouseLeave,
            [Roact.Event.SelectionGained] = self.onMouseEnter,
            [Roact.Event.SelectionLost] = self.onMouseLeave,
            [Roact.Event.MouseButton1Down] = self.onMouseDown,
            [Roact.Event.MouseButton1Up] = self.onMouseUp
        }, {
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 0.7,
                TextScaled = true,
                Text = self.props.text,
                Size = UDim2.fromScale(0.8, 0.8),
                Position = UDim2.fromScale(0.5, 0.5),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.LuckiestGuy,
                TextColor3 = ColorUtils.brightenBy(self.props.bgColor, -0.7)
            })
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        KeyCodeContext = self.props.keyCode and createElement("TextLabel", {
            BackgroundTransparency = 1,
            TextScaled = true,
            ZIndex = 3,
            Text = tostring(self.props.keyCode),
            Font = Enum.Font.SourceSansBold,
            TextColor3 = ColorUtils.brightenBy(self.props.bgColor, -0.5),
            Size = UDim2.fromScale(0.4, 0.4),
            Position = UDim2.fromScale(1, 1),
            AnchorPoint = Vector2.new(1, 1)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1
            })
        })
    })
end

local function buttons(props)
    return createElement(PaddedContainer, {
        backgroundTransparency = 1,
        paddingTop = 0,
        paddingBottom = 0,
        paddingLeft = 0,
        paddingRight = 0,
        aspectRatio = props.aspectRatio,
        verticalPaddingRatio = props.verticalPaddingRatio
    }, {
        Left = createElement(PlacerButton, {
            exposePaddedContainerProps = true,
            icon = "rbxassetid://6535451691",
            keyCode = "Q",
            bgColor = props.bgColor,
            onMouseDown = props.onDownLeft,
            onMouseUp = props.onUpLeft,
            size = UDim2.fromScale(1 / props.aspectRatio, 1),
            position = UDim2.fromScale(0, 0)
        }),
        Right = createElement(PlacerButton, {
            exposePaddedContainerProps = true,
            icon = "rbxassetid://6535451364",
            keyCode = "E",
            bgColor = props.bgColor,
            onMouseDown = props.onDownRight,
            onMouseUp = props.onUpRight,
            size = UDim2.fromScale(1 / props.aspectRatio, 1),
            position = UDim2.fromScale(1 - 1 / props.aspectRatio, 0)
        }),
        Delete = createElement(PlacerButton, {
            exposePaddedContainerProps = true,
            text = "Delete",
            bgColor = props.bgColor,
            onClick = props.onClickDelete,
            size = if props.showPlace then UDim2.fromScale(0.5 - 1 / props.aspectRatio, 1) else UDim2.fromScale(1 - 2 / props.aspectRatio, 1),
            position = UDim2.fromScale(1 / props.aspectRatio, 0)
        }),
        Place = props.showPlace and createElement(PlacerButton, {
            exposePaddedContainerProps = true,
            text = "Place",
            bgColor = props.bgColor,
            onClick = props.onClickPlace,
            size = UDim2.fromScale(0.5 - 1 / props.aspectRatio, 1),
            position = UDim2.fromScale(0.5, 0)
        })
    })
end

local PlacerApp = Roact.PureComponent:extend("PlacerApp")

function PlacerApp.init(_)
end

function PlacerApp.render(self)
    return createElement(PaddedContainer, {
        backgroundTransparency = 0.8,
        paddingTop = 0,
        paddingBottom = 0,
        paddingLeft = 0,
        paddingRight = 0,
        backgroundColor = Color3.new(0, 0, 0),
        aspectRatio = self.props.aspectRatio,
        verticalPaddingRatio = self.props.verticalPaddingRatio
    }, {
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = self.props.aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Buttons = createElement(PaddedContainer, {
            backgroundTransparency = 1,
            paddingTop = 0.5,
            paddingBottom = 0.5,
            paddingLeft = 0.5,
            paddingRight = 0.5
        }, {
            Buttons = createElement(buttons, {
                exposePaddedContainerProps = true,
                bgColor = Color3.fromRGB(255, 202, 11),
                onDownLeft = self.props.onDownLeft,
                onUpLeft = self.props.onUpLeft,
                onDownRight = self.props.onDownRight,
                onUpRight = self.props.onUpRight,
                onClickDelete = self.props.onClickDelete,
                onClickPlace = self.props.onClickPlace,
                showPlace = self.props.showPlace
            })
        })
    })
end

return PlacerApp
