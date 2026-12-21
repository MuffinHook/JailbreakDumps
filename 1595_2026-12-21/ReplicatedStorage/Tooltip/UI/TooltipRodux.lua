local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Roact = require(ReplicatedStorage.Roact)
local Tooltip = require(script.Parent.Tooltip)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local createElement = Roact.createElement
local TooltipContainer = Roact.PureComponent:extend("TooltipContainer")

function TooltipContainer.init(self)
    self:setState({
        smallScreen = EzUtils.isSmallScreen(),
        touchControls = InputUtils.isTouch()
    })
    self.maid = Maid.new()
end

function TooltipContainer.render(self)
    local props = {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1)
    }
    local children = {
        UIListLayout1 = createElement("UIListLayout", {
            Padding = UDim.new(0.01, 0),
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom
        }),
        UIPadding = createElement("UIPadding", {
            PaddingBottom = UDim.new(0.01, 0)
        })
    }
    local containerProps = {
        BackgroundTransparency = 1,
        LayoutOrder = 3,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        Position = UDim2.fromScale(0.2, 0)
    }
    local xScale = if self.state.smallScreen or self.state.touchControls then 0.7 else 0.4

    containerProps.Size = UDim2.fromScale(xScale, 1)
    children.Container = createElement("Frame", containerProps, {
        UIListLayout = createElement("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center
        }),
        UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
            AspectRatio = 12,
            AspectType = Enum.AspectType.ScaleWithParentSize
        })
    })
    children.TooltipContainer = createElement("Frame", {
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.fromScale(1, 1)
    }, {
        Tooltip = createElement(Tooltip, self.props)
    })

    return createElement("Frame", props, children)
end

function TooltipContainer.didMount(self)
    self.maid:GiveTask(EzUtils.getViewportSizeChangedSignal():Connect(function()
        local isSmallScreen = EzUtils.isSmallScreen()
        local isTouch = InputUtils.isTouch()

        if isSmallScreen ~= self.state.smallScreen or isTouch ~= self.state.touchControls then
            self:setState({
                smallScreen = isSmallScreen,
                touchControls = isTouch
            })
        end
    end))
end

return RoactRodux.connect(function(state, props)
    return {
        text = state.tooltipConfig.text,
        visible = props.visible and state.tooltipConfig.visible
    }
end)(TooltipContainer)
