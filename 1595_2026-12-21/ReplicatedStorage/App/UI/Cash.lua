local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local CashBuyUI = require(ReplicatedStorage.Game.CashBuyUI)
local Format = require(ReplicatedStorage.Module.Format)
local Maid = require(ReplicatedStorage.Std.Maid)
local color = Color3.fromRGB(98, 186, 70)
local color2 = Color3.fromRGB(220, 60, 60)
local udim = UDim.new(0, 2)
local v1 = UDim.new(0, 6)
local Cash = Roact.PureComponent:extend("Cash")

Cash.defaultProps = {
    isTopbar = false,
    size = UDim2.new(1, 0, 1, 0)
}

function Cash.init(self)
    self._cashBuyMaid = Maid.new()
    self:setState({
        cashBuyUIOpen = CashBuyUI.IsOpen == true
    })
end

function Cash.didMount(self)
    self._cashBuyMaid:GiveTask(CashBuyUI.OnOpenStateChanged:Connect(function(cashBuyUIOpen)
        self:setState({
            cashBuyUIOpen = cashBuyUIOpen
        })
    end))
end

function Cash.willUnmount(self)
    self._cashBuyMaid:Destroy()
end

function Cash.render(self)
    local backgroundColor3 = if self.state.cashBuyUIOpen then color2 else color
    local aspectRatio = if self.props.isTopbar then 3 else 4
    local yScale = if self.props.isTopbar then 1 else 0.8
    local size = UDim2.new(1, 0, yScale, 0)
    local text = if self.props.isTopbar then Format.CurrencyCompact(self.props.amount) else Format.Currency(self.props.amount)

    return createElement("Frame", {
        BackgroundTransparency = 0.4,
        BackgroundColor3 = Color3.new(0, 0, 0),
        Size = self.props.size,
        LayoutOrder = self.props.displayOrder,
        Visible = self.props.enabled
    }, {
        AspectRatio = createElement("UIAspectRatioConstraint", {
            AspectRatio = aspectRatio
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = v1
        }),
        Padding = createElement("UIPadding", {
            PaddingBottom = udim,
            PaddingLeft = udim,
            PaddingRight = udim,
            PaddingTop = udim
        }),
        Content = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0)
        }, {
            ListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                HorizontalFlex = Enum.UIFlexAlignment.Fill,
                Padding = UDim.new(0.04, 0),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                VerticalFlex = Enum.UIFlexAlignment.Fill
            }),
            AmountWrap = createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 1
            }, {
                FlexItem = createElement("UIFlexItem", {
                    FlexMode = Enum.UIFlexMode.Fill,
                    ItemLineAlignment = Enum.ItemLineAlignment.Stretch
                }),
                Label = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextStrokeTransparency = 1,
                    TextScaled = true,
                    FontFace = Font.fromName("Oswald", Enum.FontWeight.Bold),
                    Text = text,
                    TextColor3 = color,
                    Size = size,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    TextXAlignment = Enum.TextXAlignment.Right
                }, {})
            }),
            PlusWrap = createElement("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.new(0, 0, 1, 0)
            }, {
                AspectRatio = createElement("UIAspectRatioConstraint", {
                    AspectRatio = 1,
                    DominantAxis = Enum.DominantAxis.Height
                }),
                PlusButton = createElement("TextButton", {
                    Text = "",
                    BackgroundColor3 = backgroundColor3,
                    Size = UDim2.new(1, 0, 1, 0),
                    [Roact.Event.MouseButton1Click] = self.props.onPlusClick
                }, {
                    UICorner = createElement("UICorner", {
                        CornerRadius = v1
                    }),
                    Plus = createElement("ImageLabel", {
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://111688800829935",
                        Size = UDim2.new(1, 0, 1, 0),
                        Rotation = if self.state.cashBuyUIOpen then 45 else 0
                    })
                })
            })
        })
    })
end

return Cash
