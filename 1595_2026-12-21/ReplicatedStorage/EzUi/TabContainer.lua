local EzUi = script:FindFirstAncestor("EzUi")
local Roact = require(EzUi.Parent.Roact)
local createElement = Roact.createElement
local RunService = game:GetService("RunService")
local ColorUtils = require(EzUi.Parent.Std.ColorUtils)
local AccelTween = require(EzUi.Parent.Std.AccelTween)
local Maid = require(EzUi.Parent.Std.Maid)
local Dictionary = require(EzUi.Dictionary)
local Tab = require(script.Tab)
local TabPage = require(script.TabPage)
local TabContainer = Roact.PureComponent:extend("TabContainer")

TabContainer.defaultProps = {
    isSmallScreen = true,
    size = UDim2.new(0.5, 0, 0.5, 0)
}

function TabContainer.init(self)
    self.pageLayoutRef = Roact.createRef()
    self.data = {}
end

function TabContainer.render(self)
    local yOffset = if self.props.isSmallScreen then 1 else 4
    local t1 = {}
    local t2 = {}
    local numPages = #self.props.pages

    for _, page in ipairs(self.props.pages) do
        local currentPage = self.props.currentPage and page[Roact.Ref]:getValue() == self.props.currentPage
        local p = (1 + (if currentPage then 0.1 else 0)) / (numPages + 0.1)
        local t3 = self.data[page.title]

        if not t3 then
            t3 = {}
            self.data[page.title] = t3
            t3.maid = Maid.new()
            t3.scaleXBinding, t3.updateScaleXBinding = Roact.createBinding(p)
            t3.scaleXAccelTween = AccelTween.new(15)
            t3.scaleXAccelTween.p = p
        end

        t3.scaleXAccelTween.t = p
        t3.maid.scaleXUpdate = RunService.Heartbeat:Connect(function()
            local p = t3.scaleXAccelTween.p

            if t3.scaleXAccelTween.rtime == 0 then
                t3.maid.scaleXUpdate = nil
            end

            t3.updateScaleXBinding(p)
        end)

        local paddingX = math.ceil(yOffset * (1 / numPages + 1))

        t2[page.title] = createElement(TabPage, {
            [Roact.Ref] = page[Roact.Ref],
            layoutOrder = page.layoutOrder,
            backgroundColor = page.backgroundColor,
            backgroundTransparency = page.backgroundTransparency,
            [Roact.Children] = page[Roact.Children]
        })
        t1[page.title] = createElement(Tab, {
            backgroundColor = self.props.color,
            title = page.title,
            scaleXBinding = t3.scaleXBinding,
            paddingX = paddingX,
            active = currentPage,
            layoutOrder = page.layoutOrder,
            onClick = function()
                local value = page[Roact.Ref]:getValue()

                if self.props.currentPage ~= value then
                    self.props.updatePage(value)
                end
            end
        })
    end

    local yScale = if self.props.isSmallScreen then 0.1 else 0.05

    return createElement("Frame", {
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = self.props.visible,
        Size = self.props.size,
        Position = self.props.position,
        AnchorPoint = self.props.anchorPoint
    }, {
        Tabs = createElement(
            "Frame",
            {
                BorderSizePixel = 0,
                BackgroundTransparency = 0,
                BackgroundColor3 = ColorUtils.brightenTo(self.props.color, 0.3),
                Size = UDim2.new(1, 0, yScale, 0)
            },
            Dictionary.merge({
                Padding = createElement("UIPadding", {
                    PaddingTop = UDim.new(0, yOffset),
                    PaddingBottom = UDim.new(0, yOffset)
                }),
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 6)
                }),
                Layout = createElement("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, yOffset)
                })
            }, t1)
        ),
        Container = createElement(
            "Frame",
            {
                BorderSizePixel = 0,
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 0, yScale, yOffset),
                Size = UDim2.new(1, 0, 1 - yScale, -yOffset)
            },
            Dictionary.merge({
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0, 6)
                }),
                PageLayout = createElement("UIPageLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    EasingStyle = Enum.EasingStyle.Quad,
                    TweenTime = 0.2,
                    [Roact.Change.CurrentPage] = function(p4)
                        local CurrentPage = p4.CurrentPage

                        if self.props.currentPage ~= CurrentPage then
                            self.props.updatePage(CurrentPage)
                        end
                    end,
                    [Roact.Ref] = self.pageLayoutRef
                })
            }, t2)
        )
    })
end

function TabContainer.didUpdate(self, _, prevState)
    if self.props.currentPage ~= prevState.currentPage
        and self.pageLayoutRef:getValue().CurrentPage ~= self.props.currentPage then
        self.pageLayoutRef:getValue():JumpTo(self.props.currentPage)
    end
end

function TabContainer.willUnmount(self)
    for _, value in pairs(self.data) do
        value.maid:DoCleaning()
    end

    local data = self.data

    table.clear(data)
end

return TabContainer
