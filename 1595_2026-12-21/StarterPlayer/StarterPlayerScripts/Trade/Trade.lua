local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local TradeConsts = require(ReplicatedStorage.Trade.TradeConsts)
local OtherTradeServerRegionBinder = require(ReplicatedStorage.Trade.OtherTradeServerRegionBinder)
local createElement = Roact.createElement

OtherTradeServerRegionBinder:Start()

local function requirementRow(layoutOrder, text, p1, p2)
    return createElement("Frame", {
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        BackgroundColor3 = Color3.fromRGB(38, 38, 38),
        Size = UDim2.fromScale(1, 0.19),
        LayoutOrder = layoutOrder
    }, {
        Padding = createElement("UIPadding", {
            PaddingLeft = UDim.new(0.035, 0),
            PaddingRight = UDim.new(0.035, 0)
        }),
        ListLayout = createElement("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0.03, 0)
        }),
        Check = createElement("TextLabel", {
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            TextScaled = false,
            TextSize = 50,
            TextStrokeTransparency = 0.1,
            Size = UDim2.fromScale(0.08, 0.75),
            Font = Enum.Font.Bangers,
            Text = if p2 then "✓" else "⊘",
            TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
            TextColor3 = Color3.fromRGB(235, 235, 235)
        }),
        TextContainer = createElement("Frame", {
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.fromScale(0.88, 1)
        }, {
            ListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                TextWrapped = true,
                TextScaled = true,
                TextSize = 30,
                Size = UDim2.fromScale(1, 0.5),
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Bottom,
                TextColor3 = Color3.fromRGB(238, 238, 238),
                Text = text
            }),
            Subtitle = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                TextWrapped = true,
                TextScaled = true,
                TextSize = 21,
                Size = UDim2.fromScale(1, 0.45),
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextColor3 = Color3.fromRGB(173, 173, 173),
                Text = p1
            })
        })
    })
end

local TradeTeleportRequirementsModal = Roact.PureComponent:extend("TradeTeleportRequirementsModal")

function TradeTeleportRequirementsModal.render(self)
    return createElement("ScreenGui", {
        ResetOnSpawn = false,
        DisplayOrder = 20,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    }, {
        Card = createElement("Frame", {
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.5, 0.44)
        }, {
            AspectRatio = createElement("UIAspectRatioConstraint", {
                AspectRatio = 1.65
            }),
            Padding = createElement("UIPadding", {
                PaddingTop = UDim.new(0.05, 0),
                PaddingBottom = UDim.new(0.05, 0),
                PaddingLeft = UDim.new(0.05, 0),
                PaddingRight = UDim.new(0.05, 0)
            }),
            ListLayout = createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                Padding = UDim.new(0.03, 0)
            }),
            Title = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Text = "Get Access to Trading",
                TextScaled = true,
                TextSize = 36,
                Size = UDim2.fromScale(1, 0.13),
                Font = Enum.Font.Bangers,
                TextColor3 = Color3.fromRGB(244, 244, 244)
            }),
            Divider = createElement("Frame", {
                BorderSizePixel = 0,
                LayoutOrder = 2,
                BackgroundColor3 = Color3.fromRGB(100, 104, 110),
                Size = UDim2.fromScale(1, 0.006)
            }),
            HelpText = createElement("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 3,
                TextWrapped = true,
                TextScaled = true,
                TextSize = 25,
                Text = "Trading is locked until you've verified your account. Help us keep trading safe for everyone. Choose a verification option in Settings, then rejoin Jailbreak!",
                Size = UDim2.fromScale(1, 0.24),
                Font = Enum.Font.Bangers,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                TextColor3 = Color3.fromRGB(224, 224, 224)
            }),
            Req1 = requirementRow(
                4,
                "30 Day Account Age",
                "Play Jailbreak for at least 30 days",
                self.props.playerOldEnough
            ),
            Req2 = requirementRow(
                5,
                "Phone or ID Verification",
                "Choose a verification option in Settings",
                self.props.playerVerified
            ),
            CloseButton = createElement("TextButton", {
                BackgroundColor3 = Color3.fromRGB(238, 238, 238),
                BorderSizePixel = 0,
                Size = UDim2.fromScale(0.86, 0.13),
                LayoutOrder = 6,
                Font = Enum.Font.Bangers,
                Text = "Got It",
                TextColor3 = Color3.fromRGB(68, 68, 68),
                TextScaled = true,
                TextSize = 26,
                [Roact.Event.Activated] = self.props.onClose
            })
        })
    })
end

local TradeRequirementsBlockedGui

local function hideTradeRequirementsModal()
    if TradeRequirementsBlockedGui then
        Roact.unmount(TradeRequirementsBlockedGui)
        TradeRequirementsBlockedGui = nil
    end
end

local function showTradeRequirementsModal(p4, p5)
    if TradeRequirementsBlockedGui then
        return
    end

    local PlayerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")

    if PlayerGui then
        TradeRequirementsBlockedGui = Roact.mount(
            createElement(TradeTeleportRequirementsModal, {
                onClose = hideTradeRequirementsModal,
                playerOldEnough = p4 == true,
                playerVerified = p5 == true
            }),
            PlayerGui,
            "TradeRequirementsBlockedGui"
        )
    end
end

ReplicatedStorage:WaitForChild(TradeConsts.TRADE_TELEPORT_REQUIREMENTS_FAILED_REMOTE_NAME).OnClientEvent:Connect(function(p6, p7)
    showTradeRequirementsModal(p6, p7)
end)
