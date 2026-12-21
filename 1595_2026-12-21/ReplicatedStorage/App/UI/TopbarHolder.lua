local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local BigButton = require(script.Parent.BigButton)
local CashRodux = require(script.Parent.CashRodux)
local BigButtonService = require(ReplicatedStorage.App.BigButtonService)
local TopbarHolder = Roact.PureComponent:extend("TopbarHolder")

function TopbarHolder.init(self)
    self:setState({
        counter = 0
    })
    self._maid = Maid.new()
end

function TopbarHolder.didMount(self)
    self._maid:GiveTask(BigButtonService.triggerUpdate:Connect(function()
        self:_fetchState()
    end))
end

function TopbarHolder._fetchState(self)
    self:setState({
        counter = self.state.counter + 1
    })
end

function TopbarHolder.render(self)
    local t1 = {}
    local t2 = {}

    for i, button in ipairs(self.props.buttons) do
        local element = createElement(BigButton, {
            imageId = button.imageId,
            imageScale = button.imageScale,
            count = button.count,
            onClick = button.onClick,
            enabled = button.enabled,
            circularProgress = button.circularProgress,
            dailyCircularProgress = button.dailyCircularProgress,
            ref = button.ref,
            displayOrder = button.displayOrder or i,
            color = self.props.color
        })

        t2[button.name] = element
    end

    t2.Cash = createElement(CashRodux, {
        enabled = true,
        displayOrder = -2,
        isTopbar = true,
        onPlusClick = self.props.toggleCashUI
    })

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.7, 0),
        Position = UDim2.fromScale(0, 0.5),
        AnchorPoint = Vector2.new(0, 0.5)
    }, {
        Padding = createElement("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            PaddingTop = UDim.new(0, 4)
        }),
        Left = createElement(
            "Frame",
            {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            },
            Dictionary.merge({
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 4)
                })
            }, t2)
        ),
        Right = createElement(
            "Frame",
            {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0)
            },
            Dictionary.merge({
                ListLayout = createElement("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Right,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8)
                })
            }, t1)
        )
    })
end

function TopbarHolder.willUnmount(self)
    self._maid:DoCleaning()
end

return TopbarHolder
