local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local PaddedContainer = require(ReplicatedStorage.EzUi.PaddedContainer)
local TradeChat = Roact.PureComponent:extend("TradeChat")

TradeChat.defaultProps = {
    aspectRatio = 1,
    verticalPaddingRatio = 128,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function TradeChat.init(self)
    self.maid = Maid.new()
end

function TradeChat.render(self)
    local aspectRatio = self.props.aspectRatio
    local verticalPaddingRatio = self.props.verticalPaddingRatio
    local scrollingFrameChildren = {}

    scrollingFrameChildren.ListLayout = createElement("UIListLayout", {
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = Enum.FillDirection.Vertical,
        Padding = UDim.new(1 / verticalPaddingRatio, 0)
    })

    if self.props.messages then
        for layoutOrder, message in self.props.messages do
            local color = message.color or not message.me and Color3.new(0.75, 0.75, 0.75) or Color3.new(1, 1, 1)

            scrollingFrameChildren[message] = createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                RichText = true,
                TextSize = 15,
                TextWrapped = true,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = message.displayName .. ": " .. message.text,
                LayoutOrder = layoutOrder,
                Font = Enum.Font.SourceSansBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = color
            })
        end
    end

    return createElement("Frame", {
        BackgroundTransparency = 0.8,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        Position = self.props.position
    }, {
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, 4)
        }),
        Title = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingBottom = 0.5,
            size = UDim2.new(1, 0, 0.1, 0),
            backgroundColor = Color3.new(0.2, 0.2, 0.2),
            aspectRatio = aspectRatio,
            verticalPaddingRatio = verticalPaddingRatio
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "TRADE CHAT",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                TextXAlignment = Enum.TextXAlignment.Center,
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.new(1, 1, 1)
            })
        }),
        Inner = createElement(PaddedContainer, {
            backgroundTransparency = 0,
            paddingTop = 0.5,
            size = UDim2.new(1, 0, 0.9, 0),
            position = UDim2.new(0, 0, 0.1, 0),
            backgroundColor = Color3.new(0.2, 0.2, 0.2),
            aspectRatio = aspectRatio,
            verticalPaddingRatio = verticalPaddingRatio
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, 4)
            }),
            Messages = createElement(PaddedContainer, {
                backgroundTransparency = 1
            }, {
                ScrollingFrame = createElement("ScrollingFrame", {
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 4,
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    ScrollBarImageColor3 = Color3.new(1, 1, 1),
                    Size = UDim2.new(1, 0, 1, 0),
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ElasticBehavior = Enum.ElasticBehavior.Always,
                    VerticalScrollBarPosition = Enum.VerticalScrollBarPosition.Right,
                    VerticalScrollBarInset = Enum.ScrollBarInset.None
                }, scrollingFrameChildren)
            })
        })
    })
end

return TradeChat
