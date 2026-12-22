local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local Maid = require(ReplicatedStorage.Std.Maid)
local Roact = require(ReplicatedStorage.Roact)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local createElement = Roact.createElement
local CustomizeItem = Roact.PureComponent:extend("CustomizeItem")

CustomizeItem.defaultProps = {
    faved = false,
    canFavorite = true,
    favHeight = 0.165,
    cashHeight = 0.08,
    accentColor = Color3.fromRGB(98, 222, 253)
}

function CustomizeItem.init(self)
    self:setState({
        hover = false,
        favHover = false
    })
    self.cameraRef = Roact.createRef()
    self.viewportRef = Roact.createRef()
    self.maid = Maid.new()
    self.mountCount = 0
end

function CustomizeItem.render(self)
    local aspectRatio = self.props.aspectRatio
    local cornerPixel = self.props.cornerPixel
    local paddingRatio = self.props.paddingRatio
    local title = self.props.title
    local priceText = self.props.equipped and "EQUIPPED"
        or self.props.owned and "OWNED"
        or self.props.priceText
        or self.props.price and self.props.price > 0 and "$" .. String.comma(self.props.price)
        or "FREE"
    local text = if self.props.offSalePrice and not self.props.equipped and not self.props.owned then "$" .. String.comma(self.props.offSalePrice) else nil
    local cashHeight = self.props.cashHeight
    local yScale = self.props.favHeight * aspectRatio
    local props = {
        Size = self.props.size or UDim2.new(1, 0, 1, 0),
        Position = self.props.position,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        Selectable = true,
        AutoButtonColor = false,
        Text = "",
        BackgroundColor3 = self.props.equipped and Color3.new(1, 1, 1)
            or self.props.selected and Color3.new(0.05, 0.05, 0.05)
            or Color3.new(0.1, 0.1, 0.1),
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
        [Roact.Event.Activated] = self.props.onSelect or self.props.onClick
    }
    local children = {
        UIStroke = createElement("UIStroke", {
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Color = self.state.hover and self.props.accentColor
                or self.props.equipped and Color3.new(0.8, 0.8, 0.8)
                or self.props.selected and Color3.fromRGB(134, 195, 81)
                or text and Color3.new(1, 0, 0)
                or Color3.new(1, 0.1, 0.1),
            Thickness = if self.props.equipped then 2 else 1,
            Enabled = if self.props.owned and self.props.equipped or self.props.selected or self.state.hover or self.props.offSalePrice then true else false
        }),
        UICorner = createElement("UICorner", {
            CornerRadius = UDim.new(0, cornerPixel)
        }),
        Viewport = createElement("ViewportFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, paddingRatio + 0.1, 0),
            Size = UDim2.new(1, 0, 1 - (paddingRatio + 0.1) - 0.5 * paddingRatio * 2 - yScale - paddingRatio * 0.5, 0),
            Ambient = Color3.new(1, 1, 1),
            LightColor = Color3.new(1, 1, 1),
            CurrentCamera = self.cameraRef,
            [Roact.Ref] = self.viewportRef
        }, {
            Camera = createElement("Camera", {
                FieldOfView = self.props.fieldOfView,
                [Roact.Ref] = self.cameraRef
            })
        }),
        Mask = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            ZIndex = 3,
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(1, 0, 1, 0),
            Visible = self.props.masked ~= nil and self.props.masked
                or self.props.masked == nil and self.props.owned == false
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, cornerPixel)
            })
        }),
        Locked = self.props.locked and createElement("ImageLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 4,
            Visible = true,
            Image = "rbxassetid://8715708455",
            BackgroundColor3 = Color3.new(0, 0, 0),
            Size = UDim2.new(0.4 / aspectRatio, 0, 0.4, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0.5)
        }),
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LineHeight = 0.7,
            TextScaled = true,
            ZIndex = 10,
            Size = UDim2.new(1 - paddingRatio * 2, 0, 0.1, 0),
            Position = UDim2.new(0.5, 0, 0.5 * paddingRatio * 2, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            Text = title,
            Font = Enum.Font.LuckiestGuy,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextYAlignment = Enum.TextYAlignment.Top,
            TextColor3 = self.props.equipped and Color3.new(0.1, 0.1, 0.1) or Color3.new(1, 1, 1)
        })
    }

    children.OffSalePrice = if text then createElement("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LineHeight = 0.7,
        TextScaled = true,
        ZIndex = 10,
        Size = UDim2.new(1 - paddingRatio / aspectRatio * 2, 0, cashHeight * 0.8, 0),
        Position = UDim2.new(
            0.5,
            0,
            1 - 0.5 * paddingRatio * 2 - yScale - paddingRatio * 0.5 - cashHeight - paddingRatio,
            0
        ),
        AnchorPoint = Vector2.new(0.5, 1),
        Text = text,
        Font = Enum.Font.LuckiestGuy,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextColor3 = Color3.new(1, 0.8, 0.8),
        Visible = not self.props.limited or self.props.owned or self.props.equipped or false
    }, {
        CrossOut = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(230, 0, 0),
            Size = UDim2.new(0.7, 0, 0, 2),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5)
        })
    }) else nil
    children.Price = createElement("TextLabel", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        LineHeight = 0.7,
        TextScaled = true,
        ZIndex = 10,
        Size = UDim2.new(1 - paddingRatio / aspectRatio * 2, 0, cashHeight, 0),
        Position = UDim2.new(0.5, 0, 1 - 0.5 * paddingRatio * 2 - yScale - paddingRatio * 0.5, 0),
        AnchorPoint = Vector2.new(0.5, 1),
        Text = priceText,
        Font = Enum.Font.LuckiestGuy,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextColor3 = self.props.equipped and Color3.new(0.1, 0.1, 0.1)
            or self.props.owned and Color3.new(1, 1, 1)
            or text and Color3.new(1, 0.1, 0.1)
            or Color3.fromRGB(134, 195, 81),
        Visible = not self.props.limited or self.props.owned or self.props.equipped or false
    })
    children.CreatorName = (self.state.creatorVisible or self.state.creatorHover) and createElement("TextLabel", {
        TextScaled = true,
        TextStrokeTransparency = 0.5,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10,
        Text = `by: {self.props.creatorName}`,
        TextColor3 = Color3.new(1, 1, 1),
        Size = UDim2.new(0.8, 0, 0.3, 0),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Font = Enum.Font.LuckiestGuy,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextStrokeColor3 = Color3.new(0, 0, 0)
    })
    children.CreatorToggle = self.props.creatorName and createElement("TextButton", {
        Size = UDim2.new(yScale / aspectRatio, 0, yScale, 0),
        Position = UDim2.new(
            1 - 0.5 * paddingRatio / aspectRatio * 2 - yScale / aspectRatio - paddingRatio / aspectRatio,
            0,
            1 - 0.5 * paddingRatio * 2,
            0
        ),
        AnchorPoint = Vector2.new(1, 1),
        BackgroundTransparency = 0,
        BackgroundColor3 = self.state.creatorHover and Color3.new(0.5, 0.5, 0.5) or Color3.new(0.7, 0.7, 0.7),
        Text = "",
        ZIndex = 10,
        [Roact.Event.MouseEnter] = function()
            self:setState({
                creatorHover = true
            })
        end,
        [Roact.Event.MouseLeave] = function()
            self:setState({
                creatorHover = false
            })
        end,
        [Roact.Event.SelectionGained] = function()
            self:setState({
                creatorHover = true
            })
        end,
        [Roact.Event.SelectionLost] = function()
            self:setState({
                creatorHover = false
            })
        end,
        [Roact.Event.Activated] = function()
            self:setState({
                creatorVisible = not self.state.creatorVisible
            })
        end
    }, {
        Corner = createElement("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }),
        Button = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Image = "rbxassetid://124725555389299",
            Size = UDim2.fromScale(0.8, 0.8),
            Position = UDim2.fromScale(0.5, 0.5),
            AnchorPoint = Vector2.new(0.5, 0.5),
            ImageColor3 = Color3.new(1, 1, 1)
        })
    })
    children.Star = self.props.canFavorite and createElement("ImageButton", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(yScale / aspectRatio, 0, yScale, 0),
        Position = UDim2.new(1 - 0.5 * paddingRatio / aspectRatio * 2, 0, 1 - 0.5 * paddingRatio * 2, 0),
        AnchorPoint = Vector2.new(1, 1),
        ImageColor3 = (self.props.faved or self.state.favHover) and Color3.fromRGB(255, 251, 0)
            or Color3.new(0.7, 0.7, 0.7),
        Image = "rbxassetid://8552830996",
        ZIndex = 10,
        [Roact.Event.MouseEnter] = function()
            self:setState({
                favHover = true
            })
        end,
        [Roact.Event.MouseLeave] = function()
            self:setState({
                favHover = false
            })
        end,
        [Roact.Event.SelectionGained] = function()
            self:setState({
                favHover = true
            })
        end,
        [Roact.Event.SelectionLost] = function()
            self:setState({
                favHover = false
            })
        end,
        [Roact.Event.Activated] = function()
            if self.props.onFavorite then
                self.props.onFavorite(not self.props.faved)
            end
        end
    })
    children.CustomContainer = self.props.customComponent and createElement("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 5,
        Size = UDim2.new(yScale / aspectRatio, 0, yScale, 0),
        Position = UDim2.new(1 - 0.5 * paddingRatio / aspectRatio * 2, 0, 1 - 0.5 * paddingRatio * 2, 0),
        AnchorPoint = Vector2.new(1, 1)
    }, {
        CustomComponent = self.props.customComponent
    })
    children.Tags = createElement("Frame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 10,
        Size = self.props.canFavorite
            and UDim2.new(1 + (-paddingRatio * 2 - yScale - paddingRatio * 0.5) / aspectRatio, 0, yScale, 0)
            or UDim2.new(1 + -paddingRatio * 2 / aspectRatio, 0, yScale, 0),
        Position = UDim2.new(paddingRatio / aspectRatio, 0, 1 - 0.5 * paddingRatio * 2, 0),
        AnchorPoint = Vector2.new(0, 1)
    }, {
        SeasonLevel = createElement("Frame", {
            Size = UDim2.new(0.7 - 0.5 * paddingRatio * 0.5 / aspectRatio, 0, 1, 0),
            BackgroundColor3 = if self.props.fakeLimited then Color3.fromRGB(253, 212, 98) else self.props.accentColor,
            Visible = if self.props.season or self.props.level or self.props.limited or self.props.fakeLimited then true else false
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.25, 0)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                LineHeight = 0.7,
                TextScaled = true,
                ZIndex = 10,
                Size = UDim2.new(0.9, 0, 0.8, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.props.season
                    and self.props.level
                    and ("S%d-L%d"):format(self.props.season, self.props.level)
                    or self.props.season
                        and self.props.topPct
                        and ("S%d-%d%%"):format(self.props.season, self.props.topPct)
                    or self.props.season and ("S%d"):format(self.props.season)
                    or self.props.level and ("L%d"):format(self.props.level)
                    or (self.props.limited or self.props.fakeLimited) and "LIMITED"
                    or "",
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextColor3 = ColorUtils.brightenBy(self.props.accentColor, -0.7)
            })
        }),
        VIP = createElement("Frame", {
            Position = UDim2.new(0.7 + 0.5 * paddingRatio * 0.5 / aspectRatio, 0, 0, 0),
            Size = UDim2.new(0.3 - 0.5 * paddingRatio * 0.5 / aspectRatio, 0, 1, 0),
            BackgroundColor3 = self.props.accentColor,
            Visible = if self.props.vip then true else false
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0.25, 0)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "VIP",
                LineHeight = 0.7,
                TextScaled = true,
                ZIndex = 10,
                Size = UDim2.new(0.9, 0, 1, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextColor3 = Color3.fromRGB(0, 64, 80)
            })
        })
    })

    return createElement("TextButton", props, children)
end

function CustomizeItem._updateViewport(self)
    local value = self.cameraRef:getValue()
    local inst = self.maid.inst

    if inst and inst.Parent ~= nil then
        self.props.updateCamera(value, inst)
    end
end

function CustomizeItem._reparent(self)
    local value = self.viewportRef:getValue()

    self.maid.inst = nil

    if self.props.getInst then
        local mountCount = self.mountCount

        task.delay(math.random() * 0.3, function()
            if self.mounted and self.mountCount == mountCount then
                local inst = self.props.getInst()

                self.maid.inst = inst
                inst.Parent = value
            end
        end)
    end

    self:_updateViewport()
end

function CustomizeItem.didMount(self)
    self.mounted = true
    self.mountCount += 1
    self:_reparent()
    self.maid.updateCamera = RunService.Heartbeat:Connect(function()
        self:_updateViewport()
    end)
end

function CustomizeItem.didUpdate(self, prevProps, _)
    if self.props.getInstCompare and self.props.getInstCompare ~= prevProps.getInstCompare
        or not self.props.getInstCompare and self.props.getInst ~= prevProps.getInst then
        self:_reparent()
    end
end

function CustomizeItem.willUnmount(self)
    self.mounted = false
    self.maid:DoCleaning()
end

return CustomizeItem
