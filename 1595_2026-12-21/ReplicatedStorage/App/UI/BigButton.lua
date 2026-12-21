local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ControllerImage = require(ReplicatedStorage.ControllerImage)
local CircularProgressBar = require(ReplicatedStorage.ActionButton.UI.CircularProgressBar)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local BigButton = Roact.PureComponent:extend("BigButton")

BigButton.defaultProps = {
    imageScale = 1,
    color = Color3.new(1, 0, 0),
    size = UDim2.new(1, 0, 1, 0)
}

function BigButton.render(self)
    local children = {}

    children.AspectRatio = createElement("UIAspectRatioConstraint", {
        AspectRatio = 1
    })
    children.UICorner = createElement("UICorner", {
        CornerRadius = UDim.new(1, 0)
    })

    local circularProgress = self.props.circularProgress
    local dailyCircularProgress = self.props.dailyCircularProgress

    if dailyCircularProgress and dailyCircularProgress > 0 then
        children.DailyProgressCircle = createElement(CircularProgressBar, {
            zIndex = 2,
            progressBinding = Roact.createBinding(dailyCircularProgress),
            size = UDim2.new(1, 0, 1, 0),
            color = Color3.fromRGB(119, 145, 163)
        })
    end

    if circularProgress and circularProgress > 0 then
        children.ProgressCircle = createElement(CircularProgressBar, {
            zIndex = 3,
            progressBinding = Roact.createBinding(circularProgress),
            size = UDim2.new(1, 0, 1, 0),
            color = Color3.fromRGB(255, 174, 0)
        })
    end

    if self.props.imageId then
        children.Icon = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1 * self.props.imageScale, 0, 1 * self.props.imageScale, 0),
            Image = ("rbxassetid://%d"):format(self.props.imageId),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0)
        })
    end

    if self.props.count then
        children.ContainerCount = createElement("Frame", {
            BackgroundTransparency = if circularProgress then 1 else 0.6,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0.5, 0, 0.5, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            Label = createElement("TextLabel", {
                BackgroundTransparency = 1,
                TextScaled = true,
                FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                Text = self.props.count,
                Size = UDim2.new(1, 0, 1, 0),
                TextColor3 = if circularProgress then Color3.new(0, 0, 0) else Color3.new(1, 1, 1),
                Rotation = if circularProgress then 14.5 else 0
            }, {
                Padding = circularProgress and createElement("UIPadding", {
                    PaddingTop = UDim.new(0.15, 0)
                })
            })
        })
    end

    local controllerKeybind = self.props.controllerKeybind

    if controllerKeybind then
        children.Input = ControllerImage:GetRoactImageLabel(controllerKeybind, "Dark", {
            ZIndex = 4,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.new(0.5599999999999999, 0, 0.5599999999999999, 0),
            Position = UDim2.new(0.8, 0, 0.8, 0)
        })
    end

    return createElement("TextButton", {
        Text = "",
        Size = self.props.size,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundTransparency = 0.4,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Visible = self.props.enabled,
        LayoutOrder = self.props.displayOrder,
        [Roact.Ref] = self.props.ref,
        [Roact.Event.MouseButton1Down] = self.props.onClick,
        [Roact.Change.GuiState] = function(p2)
            local GuiState = p2.GuiState
            local v1 = GuiState == Enum.GuiState.Hover

            if GuiState == Enum.GuiState.Press then
                p2.Rotation += 360
            end

            TweenService:Create(p2, tweenInfo, {
                Rotation = if v1 then 20 else 0
            }):Play()
        end
    }, children)
end

return BigButton
