local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local AccelTween = require(ReplicatedStorage.Std.AccelTween)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local SafeComponent = Roact.PureComponent:extend("SafeComponent")

SafeComponent.defaultProps = {
    static = false,
    selected = false,
    count = nil
}

function SafeComponent.init(self)
    self:setState({
        hover = false
    })
    self.maid = Maid.new()
    self.iconScale, self.updateIconScale = Roact.createBinding(1)
    self.iconScaleAccelTween = AccelTween.new(1000)
    self.iconScaleAccelTween.p = self.iconScale:getValue()
end

function SafeComponent.render(self)
    local backgroundColor3 = Color3.new(0.3, 0.3, 0.3)

    if not self.props.static and (self.state.hover or self.props.selected) then
        backgroundColor3 = ColorUtils.brightenBy(backgroundColor3, 0.5)
    end

    return createElement(
        "TextButton",
        {
            AutoButtonColor = false,
            Text = "",
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Size = self.props.size,
            Position = self.props.position,
            LayoutOrder = self.props.layoutOrder,
            [Roact.Event.MouseEnter] = function()
                self:setState({
                    hover = true
                })
            end,
            [Roact.Event.MouseLeave] = function()
                self:setState({
                    hover = false
                })
            end,
            [Roact.Event.SelectionGained] = function()
                self:setState({
                    hover = true
                })
            end,
            [Roact.Event.SelectionLost] = function()
                self:setState({
                    hover = false
                })
            end,
            [Roact.Event.Activated] = self.props.onSelect
        },
        Dictionary.merge(self.props[Roact.Children], {
            Bubble = createElement("Frame", {
                BackgroundColor3 = backgroundColor3,
                Size = UDim2.new(1 / self.props.aspectRatio, 0, 1, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                })
            }),
            Icon = createElement("ImageLabel", {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                ZIndex = 3,
                Size = self.iconScale:map(function(p4)
                    return UDim2.new(0.8 * p4 / self.props.aspectRatio, 0, 0.8 * p4, 0)
                end),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Image = if self.props.imageId then ("rbxassetid://%d"):format(self.props.imageId) else nil
            }, {
                Count = self.props.count and self.props.count > 0 and createElement("Frame", {
                    BorderSizePixel = 0,
                    BackgroundTransparency = 0,
                    ZIndex = 4,
                    BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),
                    Size = UDim2.new(0.3, 0, 0.3, 0),
                    Position = UDim2.new(0.85, 0, 0.15, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5)
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = UDim.new(1, 0)
                    }),
                    Title = createElement("Frame", {
                        BackgroundTransparency = 1,
                        BackgroundColor3 = Color3.new(1, 0, 0),
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0, 0, 0, 0)
                    }, {
                        Text = createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            LineHeight = 0.7,
                            TextScaled = true,
                            Size = UDim2.new(1, 0, 0.6, 0),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Text = self.props.count,
                            Font = Enum.Font.LuckiestGuy,
                            TextColor3 = Color3.new(1, 1, 1)
                        })
                    })
                })
            })
        })
    )
end

function SafeComponent._launchIconScaleUpdater(self)
    if self.props.static then
        self.updateIconScale(self.iconScaleAccelTween.t)
    else
        self.maid.iconScaleSpringUpdater = RunService.Heartbeat:Connect(function()
            local p = self.iconScaleAccelTween.p

            self.updateIconScale(p)

            if self.iconScaleAccelTween.rtime < 0.001 then
                self.maid.iconScaleSpringUpdater = nil
            end
        end)
    end
end

function SafeComponent._recalculateIconScale(self)
    local v1 = if self.state.hover or self.props.selected then 1.2 else 1

    if self.iconScaleAccelTween.t ~= v1 then
        self.iconScaleAccelTween.t = v1
        self.updateIconScale(self.iconScaleAccelTween.p)
        self:_launchIconScaleUpdater()
    end
end

function SafeComponent.didMount(self)
    self:_recalculateIconScale()
end

function SafeComponent.didUpdate(self, prevProps, prevState)
    if self.state.hover ~= prevState.hover or self.props.selected ~= prevProps.selected then
        self:_recalculateIconScale()
    end
end

function SafeComponent.willUnmount(self)
    self.maid:DoCleaning()
end

return SafeComponent
