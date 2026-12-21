local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local ViewportFrame = require(ReplicatedStorage.EzUi.ViewportFrame)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

local function getBlockReasonText(p1)
    if not p1 then
        return nil
    end

    if p1.code == TradeConsts.TRADE_BLOCK_CODE_WASH_COOLDOWN then
        local v1 = (p1.expiresAt or 0) - workspace:GetServerTimeNow()

        if v1 > 0 then
            return ("Wait %dm"):format((math.ceil(v1 / 60)))
        end
    elseif p1.code == TradeConsts.TRADE_BLOCK_CODE_ON_SALE then
        return "On Sale"
    end

    return "Locked"
end

local ScrollingGrid = require(ReplicatedStorage.EzUi.ScrollingGrid)

local function hashStringToSeed(list)
    local n1 = 0

    for i = 1, #list do
        n1 = (n1 * 31 + string.byte(list, i)) % 2147483647
    end

    return n1
end

local function getSignedLayoutSeed(signedLayout)
    if signedLayout.seed then
        return signedLayout.seed
    end

    if signedLayout.id then
        local str = tostring(signedLayout.id)
        local n3 = 0

        for i = 1, #str do
            n3 = (n3 * 31 + string.byte(str, i)) % 2147483647
        end

        return n3
    end

    if not signedLayout.signed then
        return 0
    end

    local v2 = table.concat(signedLayout.signed, "\0")
    local n2 = 0

    for i = 1, #v2 do
        n2 = (n2 * 31 + string.byte(v2, i)) % 2147483647
    end

    return n2
end

local function getRotatedHalfExtents(p2, p3)
    local v3 = math.abs((math.cos(p3)))
    local v4 = math.abs((math.sin(p3)))
    local v5 = p2.X * 0.5
    local v6 = p2.Y * 0.5

    return v5 * v3 + v6 * v4, v5 * v4 + v6 * v3
end

local function getAnchor(p4, p5)
    if p4 == 1 then
        return 0.5, 0.5
    end

    if p4 ~= 2 then
        return 0.5, (p5 - 0.5) / p4
    end

    local n4 = 0.5

    if p5 == 1 then
        return n4, 0.32
    end

    return n4, 0.68
end

local function boxesOverlap(candidate, p6)
    return math.abs(candidate.x - p6.x) <= candidate.halfX + p6.halfX + 0.03
        and math.abs(candidate.y - p6.y) <= candidate.halfY + p6.halfY + 0.03
end

local function hasConflict(candidate, list)
    for _, value in ipairs(list) do
        if math.abs(candidate.x - value.x) <= candidate.halfX + value.halfX + 0.03
            and math.abs(candidate.y - value.y) <= candidate.halfY + value.halfY + 0.03 then
            return true
        end
    end

    return false
end

local function clampInFrame(p7, p8, p9, p10)
    local v7 = p9 + 0.01
    local v8 = p10 + 0.01

    return math.clamp(p7, v7, 1 - v7), (math.clamp(p8, v8, 1 - v8))
end

local function makeCandidate(x, y, p11, rotation)
    local v9 = math.abs((math.cos(rotation)))
    local v10 = math.abs((math.sin(rotation)))
    local v11 = p11.X * 0.5
    local v12 = p11.Y * 0.5
    local halfX = v11 * v9 + v12 * v10
    local halfY = v11 * v10 + v12 * v9
    local v13 = halfX + 0.01
    local v14 = halfY + 0.01
    local clampedX = math.clamp(x, v13, 1 - v13)
    local clampedY = math.clamp(y, v14, 1 - v14)

    x = clampedX
    y = clampedY

    return {
        x = x,
        y = y,
        halfX = halfX,
        halfY = halfY,
        rotation = rotation
    }
end

local function placeSignedLabel(random, p12, p13, list)
    local x, v16

    if p13 == 1 then
        x = 0.5
        v16 = 0.5
    elseif p13 == 2 then
        x = 0.5
        v16 = if p12 == 1 then 0.32 else 0.68
    else
        x = 0.5
        v16 = (p12 - 0.5) / p13
    end

    local vector2 = Vector2.new(0.7, 0.3)
    local v15

    for _ = 1, 64 do
        local rotation = random:NextNumber(-0.3490658503988659, 0.3490658503988659)
        local v17 = x + random:NextNumber(-0.03, 0.03)
        local y = v16 + random:NextNumber(-0.025, 0.025)
        local candidate = makeCandidate(v17, y, vector2, rotation)

        for _, value in ipairs(list) do
            if math.abs(candidate.x - value.x) <= candidate.halfX + value.halfX + 0.03
                and math.abs(candidate.y - value.y) <= candidate.halfY + value.halfY + 0.03 then
                v15 = true

                if not v15 then
                    return candidate
                end

                --[[ unverified: irreducible region — fallback structurer emitted blocks [19] ]]
                --[[ end unverified ]]

                local candidate2

                return makeCandidate(x, v16, vector2, (random:NextNumber(-0.3490658503988659, 0.3490658503988659)))
            end
        end

        v15 = false

        if not v15 then
            return candidate
        end
    end

    return (makeCandidate(x, v16, vector2, (random:NextNumber(-0.3490658503988659, 0.3490658503988659))))
end

local function getSignedLabelLayouts(seed, list)
    local v18 = #list

    if v18 == 0 then
        return {}
    end

    local size = Vector2.new(0.7, 0.3)
    local t1 = {}
    local signedLabelLayouts = {}

    for i, _ in ipairs(list) do
        local v19 = placeSignedLabel(Random.new(seed + i * 7919), i, v18, t1)

        table.insert(t1, v19)
        table.insert(signedLabelLayouts, {
            position = UDim2.fromScale(v19.x, v19.y),
            rotation = math.deg(v19.rotation),
            size = size
        })
    end

    return signedLabelLayouts
end

local function infoComponent(props)
    local valueColor = props.valueColor or Color3.new(1, 1, 1)
    local copy = props.copy
    local buttonCallback = props.buttonCallback

    return createElement("Frame", {
        BackgroundTransparency = 1,
        Size = props.size,
        Position = props.position
    }, {
        Title = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LineHeight = 1,
            TextScaled = true,
            Size = UDim2.new(0.9, 0, 0.3, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0),
            Text = props.title,
            Font = Enum.Font.Bangers,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextColor3 = props.titleColor or Color3.new(1, 1, 1)
        }),
        Value = createElement(
            buttonCallback and "TextButton" or copy and "TextBox" or "TextLabel",
            {
                BackgroundTransparency = if buttonCallback then 0 else 1,
                Size = UDim2.new(0.9, 0, 0.7, 0),
                Position = UDim2.new(0.5, 0, 0.3, 0),
                AnchorPoint = Vector2.new(0.5, 0),
                Text = props.value,
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Center,
                LineHeight = 1,
                TextScaled = true,
                TextColor3 = valueColor,
                TextEditable = not copy and nil,
                ClearTextOnFocus = not copy and nil,
                [Roact.Event.Activated] = buttonCallback or nil
            }
        )
    })
end

local TradeCard = Roact.PureComponent:extend("TradeCard")

TradeCard.defaultProps = {
    cornerPixel = 8,
    aspectRatio = 0.5,
    selected = false,
    number = nil,
    isOriginalOwner = false,
    size = UDim2.new(1, 0, 1, 0),
    position = UDim2.new(0, 0, 0, 0)
}

function TradeCard.init(self)
    self:setState({
        hover = false,
        hoverInfo = false,
        showInfo = false
    })
    self.setHoverTrue = function()
        self:setState({
            hover = true
        })
    end
    self.setHoverFalse = function()
        self:setState({
            hover = false
        })
    end
    self.setHoverInfoTrue = function()
        self:setState({
            hoverInfo = true
        })
    end
    self.setHoverInfoFalse = function()
        self:setState({
            hoverInfo = false
        })
    end
end

function TradeCard.render(self)
    local v20 = not self.props.showPlus and not self.props.blank and not self.state.showInfo or self.state.showInfo
    local aspectRatio = self.props.aspectRatio
    local n5 = 10
    local n6 = 8

    if self.state.showInfo then
        n5 *= 2
        n6 *= 2
    end

    local v21 = 1 / (1 - 1 / n6 - 1 / n5 - 0.05)
    local v22 = 0.8 * aspectRatio
    local v23 = if self.props.showPlus then Color3.fromRGB(0, 200, 90)
        elseif self.props.itemType == PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE then Color3.fromRGB(122, 212, 255)
        elseif self.props.itemType == PlayerDataConsts.VEHICLE_ITEM_TYPE then Color3.fromRGB(255, 90, 82)
        elseif self.props.itemType == PlayerDataConsts.HOME_ITEM_ITEM_TYPE then Color3.fromRGB(255, 213, 122)
        elseif self.props.itemType == PlayerDataConsts.ITEM_SKIN_ITEM_TYPE then Color3.fromRGB(167, 131, 255)
        elseif self.props.itemType == PlayerDataConsts.SAFE_ITEM_TYPE then Color3.fromRGB(255, 126, 191)
        else Color3.new(0.8, 0.8, 0.8)
    local v24 = ColorUtils.brightenBy(v23, if self.state.hover and not self.state.hoverInfo then -0.2 else 0)
    local block = self.props.block
    local v25

    if not block then
        v25 = nil
    elseif block.code == TradeConsts.TRADE_BLOCK_CODE_WASH_COOLDOWN then
        local v26 = (block.expiresAt or 0) - workspace:GetServerTimeNow()

        v25 = if v26 > 0 then ("Wait %dm"):format((math.ceil(v26 / 60))) else "Locked"
    else
        v25 = if block.code == TradeConsts.TRADE_BLOCK_CODE_ON_SALE then "On Sale" else "Locked"
    end

    if block then
        v24 = Color3.fromRGB(125, 125, 125)
    end

    local t2 = {}

    if self.props.showPlus then
        t2.Plus = createElement("Frame", {
            BackgroundTransparency = 0,
            BackgroundColor3 = v24,
            Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
            Position = UDim2.new(0.09999999999999998, 0, 1 - v22 - 0.09999999999999998, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "+",
                LineHeight = 0.7,
                TextScaled = true,
                Size = UDim2.new(0.9, 0, 1.1, 0),
                Position = UDim2.new(0.5, 0, 0.45, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.LuckiestGuy,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
    elseif self.props.blank then
        t2.Blank = createElement("Frame", {
            BackgroundTransparency = 0,
            BackgroundColor3 = v24,
            Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
            Position = UDim2.new(0.09999999999999998, 0, 1 - v22 - 0.09999999999999998, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            })
        })
    elseif self.state.showInfo then
        t2.Info = createElement("Frame", {
            BorderSizePixel = 0,
            ZIndex = 4,
            BackgroundColor3 = (self.state.hover or self.state.hoverInfo) and Color3.new(0.1, 0.1, 0.1)
                or Color3.new(0.25, 0.25, 0.25),
            Size = UDim2.new(0.15, 0, 0.15 * aspectRatio, 0),
            Position = UDim2.new(0.834375, 0, 0.015625 * aspectRatio, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "x",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(0.9, 0, 0.9, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.GothamBold,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
        t2.ClickInfo = createElement("TextButton", {
            BackgroundTransparency = 1,
            Selectable = false,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Text = "",
            Size = UDim2.new(0.3, 0, 0.3 * aspectRatio, 0),
            Position = UDim2.new(0.7, 0, 0, 0),
            ZIndex = 4,
            [Roact.Event.MouseEnter] = self.setHoverInfoTrue,
            [Roact.Event.MouseLeave] = self.setHoverInfoFalse,
            [Roact.Event.SelectionGained] = self.setHoverInfoTrue,
            [Roact.Event.SelectionLost] = self.setHoverInfoFalse,
            [Roact.Event.Activated] = function()
                self:setState({
                    showInfo = false
                })

                if self.props.onCardFlipped then
                    self.props.onCardFlipped()
                end
            end
        })
        t2.InfoContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1 / v21, 0),
            Position = UDim2.new(0, 0, 1 - 1 / v21, 0)
        }, {
            Line = createElement("Frame", {
                BackgroundTransparency = 0.8,
                BackgroundColor3 = Color3.new(0, 0, 0),
                Size = UDim2.new(1, 0, 0, 1)
            }),
            InfoItems = createElement(ScrollingGrid, {
                paddingRatio = 64,
                rowsPerPage = 3,
                colsPerRow = 1,
                aspectRatio = v21,
                component = infoComponent,
                items = self.props.info
            })
        })
    else
        if self.props.getInst then
            t2.ViewportFrame = createElement(ViewportFrame, {
                backgroundTransparency = 0,
                backgroundColor = v24,
                getInst = self.props.getInst,
                getInstCompare = self.props.getInstCompare,
                updateCamera = self.props.updateCamera,
                size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
                position = UDim2.new(0.09999999999999998, 0, 1 - v22 - 0.09999999999999998, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                })
            })
        else
            t2.ViewportFrame = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundColor3 = v24,
                Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
                Position = UDim2.new(0.09999999999999998, 0, 1 - v22 - 0.09999999999999998, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                Icon = createElement("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0.9, 0, 0.9, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = self.props.image
                })
            })
        end

        local v27 = v22 * 0.5 * 0.5956993044924335

        if self.props.season then
            t2.Season = createElement("Frame", {
                ZIndex = 3,
                BackgroundColor3 = v24,
                Size = UDim2.new(0.25, 0, 0.25 * aspectRatio, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.17871698740774206, 0, 0.9 - v22 * 0.5 + v27, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.new(1, 1, 1)
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.9, 0, 0.8, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = ("S%d"):format(self.props.season),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            })
        end

        local v28 = v22 * 0.5 * 0.9569403357322089

        if self.props.level then
            t2.Level = createElement("Frame", {
                ZIndex = 4,
                BackgroundColor3 = v24,
                Size = UDim2.new(0.2, 0, 0.2 * aspectRatio, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.3838861290982151, 0, 0.9 - v22 * 0.5 + v28, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(1, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.new(1, 1, 1)
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.9, 0, 0.8, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = ("L%d"):format(self.props.level),
                    Font = Enum.Font.Bangers,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            })
        end

        if self.props.signed then
            local signChildren = {}
            local list = {}

            for _, value in self.props.signed do
                table.insert(list, value)
            end

            local props = self.props
            local seed

            if props.seed then
                seed = props.seed
            elseif props.id then
                local str = tostring(props.id)

                seed = 0

                for i = 1, #str do
                    seed = (seed * 31 + string.byte(str, i)) % 2147483647
                end
            elseif props.signed then
                local v29 = table.concat(props.signed, "\0")

                seed = 0

                for i = 1, #v29 do
                    seed = (seed * 31 + string.byte(v29, i)) % 2147483647
                end
            else
                seed = 0
            end

            local signedLabelLayouts = getSignedLabelLayouts(seed, list)

            for i, text in ipairs(list) do
                local signedLabelLayout = signedLabelLayouts[i]

                signChildren["Sign" .. i] = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    TextScaled = true,
                    Size = UDim2.new(signedLabelLayout.size.X, 0, signedLabelLayout.size.Y, 0),
                    Position = signedLabelLayout.position,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Rotation = signedLabelLayout.rotation,
                    Text = text,
                    FontFace = Font.new("rbxassetid://12187607722", Enum.FontWeight.Bold, Enum.FontStyle.Italic),
                    TextColor3 = Color3.new(0, 0, 0)
                })
            end

            t2.Sign = createElement("Frame", {
                BackgroundTransparency = 1,
                ZIndex = 5,
                AnchorPoint = Vector2.new(0, 1),
                Size = UDim2.new(1, 0, v22 + 0.1, 0),
                Position = UDim2.new(0, 0, 1, 0)
            }, signChildren)
        end

        t2.Info = createElement("Frame", {
            BorderSizePixel = 0,
            BackgroundColor3 = self.state.hoverInfo and Color3.new(0.1, 0.1, 0.1) or Color3.new(0.25, 0.25, 0.25),
            Size = UDim2.new(0.15, 0, 0.15 * aspectRatio, 0),
            Position = UDim2.new(0.834375, 0, 0.015625 * aspectRatio, 0)
        }, {
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(1, 0)
            }),
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                Text = "i",
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(0.9, 0, 0.9, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Font = Enum.Font.GothamBold,
                TextColor3 = Color3.new(1, 1, 1)
            })
        })
        t2.ClickInfo = createElement("TextButton", {
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Text = "",
            Size = UDim2.new(0.3, 0, 0.3 * aspectRatio, 0),
            Position = UDim2.new(0.7, 0, 0, 0),
            ZIndex = 4,
            [Roact.Event.MouseEnter] = self.setHoverInfoTrue,
            [Roact.Event.MouseLeave] = self.setHoverInfoFalse,
            [Roact.Event.SelectionGained] = self.setHoverInfoTrue,
            [Roact.Event.SelectionLost] = self.setHoverInfoFalse,
            [Roact.Event.Activated] = function()
                self:setState({
                    showInfo = true
                })

                if self.props.onCardFlipped then
                    self.props.onCardFlipped()
                end
            end
        })

        if block then
            t2.BlockBanner = createElement("Frame", {
                BorderSizePixel = 0,
                BackgroundTransparency = 0.05,
                ZIndex = 5,
                BackgroundColor3 = Color3.fromRGB(40, 40, 40),
                Size = UDim2.new(0.6000000000000001, 0, 0.16000000000000003 * aspectRatio, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 1 - v22 - 0.09999999999999998 + v22 * 0.5, 0)
            }, {
                UICorner = createElement("UICorner", {
                    CornerRadius = UDim.new(0.4, 0)
                }),
                UIStroke = createElement("UIStroke", {
                    Thickness = 2,
                    Color = Color3.fromRGB(220, 70, 70)
                }),
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(0.95, 0, 0.85, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = ("🔒  %s"):format(v25 or "Locked"),
                    Font = Enum.Font.GothamBold,
                    TextColor3 = Color3.new(1, 1, 1)
                })
            })
        end

        if self.props.number then
            t2.Number = createElement("Frame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 3,
                BackgroundColor3 = Color3.new(1, 0, 0),
                Size = UDim2.new(0.15, 0, 0.15, 0),
                Position = UDim2.new(0.834375, 0, 0.85 - 0.015625 * aspectRatio, 0)
            }, {
                Text = createElement("TextLabel", {
                    BackgroundTransparency = 1,
                    LineHeight = 1,
                    TextScaled = true,
                    Size = UDim2.new(1, 0, 1, 0),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Text = "#" .. tostring(self.props.number),
                    Font = Enum.Font.SourceSansBold,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextColor3 = v24
                })
            })
        end
    end

    if v20 then
        local textColor3 = Color3.new(0.25, 0.25, 0.25)

        if self.state.showInfo then
            textColor3 = Color3.new(1, 1, 1)
        end

        t2.Category = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(0.95, 0, 1 / n5, 0),
            Position = UDim2.new(0.05, 0, 0.05 * aspectRatio, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1.2, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.props.categoryTitle,
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = textColor3
            })
        })

        local color = Color3.new(0.1, 0.1, 0.1)

        if self.state.showInfo then
            color = Color3.new(1, 1, 1)
        end

        t2.Title = createElement("Frame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
            BackgroundColor3 = Color3.new(1, 0, 0),
            Size = UDim2.new(0.95, 0, 1 / n6, 0),
            Position = UDim2.new(0.05, 0, 1 / n5 + 0.05 * aspectRatio, 0)
        }, {
            Text = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LineHeight = 1,
                TextScaled = true,
                Size = UDim2.new(1, 0, 1.2, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Text = self.props.title,
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = color
            })
        })
    end

    if self.props.selected then
        t2.Selected = createElement("ImageLabel", {
            BackgroundTransparency = 1,
            Image = "rbxassetid://9839329507",
            ZIndex = 6,
            Size = UDim2.new(0.8, 0, 0.8 * aspectRatio, 0),
            Position = UDim2.new(0.09999999999999998, 0, 1 - v22 - 0.09999999999999998, 0)
        })
    end

    local backgroundColor3 = self.props.isOriginalOwner and Color3.fromRGB(255, 238, 152) or Color3.new(1, 1, 1)

    if self.state.showInfo then
        backgroundColor3 = v23
    end

    if self.state.hover and not self.state.hoverInfo and not self.state.showInfo then
        backgroundColor3 = ColorUtils.brightenBy(backgroundColor3, -0.1)
    end

    if block then
        backgroundColor3 = Color3.fromRGB(215, 215, 215)
    end

    return createElement(
        "TextButton",
        {
            AutoButtonColor = false,
            BorderSizePixel = 0,
            Selectable = true,
            Size = self.props.size,
            Position = self.props.position,
            BackgroundColor3 = backgroundColor3,
            Text = "",
            [Roact.Event.MouseEnter] = self.setHoverTrue,
            [Roact.Event.MouseLeave] = self.setHoverFalse,
            [Roact.Event.SelectionGained] = self.setHoverTrue,
            [Roact.Event.SelectionLost] = self.setHoverFalse,
            [Roact.Event.Activated] = function()
                if self.state.showInfo then
                    self:setState({
                        showInfo = false
                    })

                    if self.props.onCardFlipped then
                        self.props.onCardFlipped()
                    end
                elseif self.props.onClick then
                    self.props.onClick(self.props.index)
                end
            end
        },
        Dictionary.merge({
            UICorner = createElement("UICorner", {
                CornerRadius = UDim.new(0, self.props.cornerPixel)
            })
        }, t2)
    )
end

return TradeCard
