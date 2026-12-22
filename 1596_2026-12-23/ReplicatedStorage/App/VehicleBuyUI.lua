local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Format = require(ReplicatedStorage.Module.Format)
require(ReplicatedStorage.Module.Localization)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Audio = require(ReplicatedStorage.Std.Audio)
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)

local function PlayButtonClick()
    task.spawn(Audio.ObjectLocal, Players.LocalPlayer, 6105461542, {
        Volume = 0.15
    })
end

local function PlayUIOpen()
    task.spawn(Audio.ObjectLocal, Players.LocalPlayer, 131184732929614, {
        Volume = 0.15
    })
end

return function()
    local Frame = Instance.new("Frame")

    Frame.Name = "NewBuyVehicle"
    Frame.BackgroundColor3 = Color3.fromRGB(68, 194, 93)
    Frame.Position = UDim2.new(0.5, -125, 0.5, -75)
    Frame.Size = UDim2.fromOffset(250, 110)
    Frame.ZIndex = 5
    Frame.Visible = false

    local ImageButton = Instance.new("ImageButton")

    ImageButton.Name = "BuyCash"
    ImageButton.BackgroundTransparency = 1
    ImageButton.Image = "rbxassetid://723277512"
    ImageButton.Position = UDim2.fromOffset(-24, -24)
    ImageButton.Size = UDim2.fromOffset(64, 64)
    ImageButton.ZIndex = 6
    ImageButton.Parent = Frame

    local TextLabel = Instance.new("TextLabel")

    TextLabel.Name = "TextLabel"
    TextLabel.BackgroundTransparency = 1
    TextLabel.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextLabel.Position = UDim2.fromOffset(30, 15)
    TextLabel.Size = UDim2.new(1, -60, 1, -40)
    TextLabel.TextColor3 = Color3.fromRGB(20, 59, 26)
    TextLabel.TextScaled = true
    TextLabel.TextYAlignment = Enum.TextYAlignment.Top
    TextLabel.ZIndex = 6
    TextLabel.Parent = Frame

    local TextLabel2 = Instance.new("TextLabel")

    TextLabel2.Name = "Money"
    TextLabel2.BackgroundTransparency = 1
    TextLabel2.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextLabel2.Position = UDim2.new(0.48, -80, -0.007, -40)
    TextLabel2.Size = UDim2.fromOffset(173, 37)
    TextLabel2.TextColor3 = Color3.new(1, 1, 1)
    TextLabel2.TextScaled = true
    TextLabel2.TextStrokeTransparency = 0.4
    TextLabel2.TextXAlignment = Enum.TextXAlignment.Right
    TextLabel2.ZIndex = 6
    TextLabel2.Parent = Frame

    local TextLabel3 = Instance.new("TextLabel")

    TextLabel3.Name = "OneTime"
    TextLabel3.BackgroundTransparency = 1
    TextLabel3.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextLabel3.Position = UDim2.new(0, 30, 1, -30)
    TextLabel3.Size = UDim2.new(1, -60, 0, 20)
    TextLabel3.Text = "* one time purchase"
    TextLabel3.TextColor3 = Color3.fromRGB(26, 76, 32)
    TextLabel3.TextScaled = true
    TextLabel3.TextTransparency = 0.6
    TextLabel3.TextYAlignment = Enum.TextYAlignment.Top
    TextLabel3.ZIndex = 6
    TextLabel3.Parent = Frame

    local UICorner = Instance.new("UICorner")

    UICorner.Name = "UICorner"
    UICorner.CornerRadius = UDim.new(0.2, 0)
    UICorner.Parent = Frame

    local UIStroke = Instance.new("UIStroke")

    UIStroke.Name = "UIStroke"
    UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke.BorderStrokePosition = Enum.BorderStrokePosition.Center
    UIStroke.Color = Color3.fromRGB(57, 163, 76)
    UIStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
    UIStroke.Thickness = 0.03
    UIStroke.Parent = Frame

    local TextButton = Instance.new("TextButton")

    TextButton.Name = "Buy"
    TextButton.BackgroundColor3 = Color3.fromRGB(74, 211, 99)
    TextButton.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextButton.Position = UDim2.new(0, 10, 1.03636, 5)
    TextButton.Size = UDim2.new(0.5, -15, 0, 40)
    TextButton.Text = "Buy"
    TextButton.TextColor3 = Color3.fromRGB(20, 59, 26)
    TextButton.TextSize = 28
    TextButton.ZIndex = 6

    local UICorner2 = Instance.new("UICorner")

    UICorner2.Name = "UICorner"
    UICorner2.CornerRadius = UDim.new(1, 0)
    UICorner2.Parent = TextButton

    local UIStroke2 = Instance.new("UIStroke")

    UIStroke2.Name = "UIStroke"
    UIStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke2.Color = Color3.fromRGB(57, 163, 76)
    UIStroke2.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
    UIStroke2.Thickness = 0.08
    UIStroke2.Parent = TextButton
    TextButton.Parent = Frame

    local TextButton2 = Instance.new("TextButton")

    TextButton2.Name = "Cancel"
    TextButton2.BackgroundColor3 = Color3.fromRGB(68, 194, 93)
    TextButton2.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextButton2.Position = UDim2.new(0.5, 5, 1.03636, 5)
    TextButton2.Size = UDim2.new(0.5, -15, 0, 40)
    TextButton2.Text = "Cancel"
    TextButton2.TextColor3 = Color3.fromRGB(20, 59, 26)
    TextButton2.TextSize = 28
    TextButton2.ZIndex = 6

    local UICorner3 = Instance.new("UICorner")

    UICorner3.Name = "UICorner"
    UICorner3.CornerRadius = UDim.new(1, 0)
    UICorner3.Parent = TextButton2

    local UIStroke3 = Instance.new("UIStroke")

    UIStroke3.Name = "UIStroke"
    UIStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke3.Color = Color3.fromRGB(57, 163, 76)
    UIStroke3.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
    UIStroke3.Thickness = 0.08
    UIStroke3.Parent = TextButton2
    TextButton2.Parent = Frame

    local TextButton3 = Instance.new("TextButton")

    TextButton3.Name = "BuyCash2"
    TextButton3.AnchorPoint = Vector2.new(0, 0.5)
    TextButton3.BackgroundColor3 = Color3.fromRGB(74, 211, 99)
    TextButton3.Position = UDim2.fromScale(0.89, -0.203)
    TextButton3.RichText = true
    TextButton3.Size = UDim2.fromScale(0.108, 0.259481)
    TextButton3.Text = "+"
    TextButton3.TextScaled = true

    local UICorner4 = Instance.new("UICorner")

    UICorner4.Name = "UICorner"
    UICorner4.CornerRadius = UDim.new(1, 0)
    UICorner4.Parent = TextButton3

    local UIStroke4 = Instance.new("UIStroke")

    UIStroke4.Name = "UIStroke"
    UIStroke4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke4.BorderStrokePosition = Enum.BorderStrokePosition.Center
    UIStroke4.Color = Color3.fromRGB(57, 163, 76)
    UIStroke4.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
    UIStroke4.Thickness = 0.05
    UIStroke4.ZIndex = 0
    UIStroke4.Parent = TextButton3

    local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")

    UIAspectRatioConstraint.Name = "UIAspectRatioConstraint"
    UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Height
    UIAspectRatioConstraint.Parent = TextButton3
    TextButton3.Parent = Frame

    local TextButton4 = Instance.new("TextButton")

    TextButton4.Name = "Rent"
    TextButton4.BackgroundColor3 = Color3.fromRGB(68, 194, 93)
    TextButton4.FontFace = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Normal
    )
    TextButton4.Position = UDim2.new(0.02, 5, 1.52727, 5)
    TextButton4.Size = UDim2.new(0.98, -15, -0.145455, 40)
    TextButton4.Text = "Rent for 24 hours for ???"
    TextButton4.TextColor3 = Color3.fromRGB(20, 59, 26)
    TextButton4.TextScaled = true
    TextButton4.ZIndex = 6

    local UICorner5 = Instance.new("UICorner")

    UICorner5.Name = "UICorner"
    UICorner5.CornerRadius = UDim.new(1, 0)
    UICorner5.Parent = TextButton4

    local UIStroke5 = Instance.new("UIStroke")

    UIStroke5.Name = "UIStroke"
    UIStroke5.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke5.Color = Color3.fromRGB(57, 163, 76)
    UIStroke5.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
    UIStroke5.Thickness = 0.08
    UIStroke5.Parent = TextButton4

    local UIPadding = Instance.new("UIPadding")

    UIPadding.Name = "UIPadding"
    UIPadding.PaddingLeft = UDim.new(0, 8)
    UIPadding.PaddingRight = UDim.new(0, 8)
    UIPadding.Parent = TextButton4
    TextButton4.Parent = Frame

    local signal = Signal.new()
    local maid = Maid.new()
    local maid2 = Maid.new()
    local n1 = 0

    local function bindButtonTo(button, p1)
        maid:GiveTask(button.MouseButton1Click:Connect(function()
            signal:Fire(p1)
        end))
    end

    local function showVehicle(p2, p3, visible)
        TextLabel.Text = ("Buy %s for %s?"):format(p2, Format.Currency(p3))
        TextButton4.Visible = visible
        TextLabel2.TextColor3 = if p3 <= n1 then Color3.new(1, 1, 1) else Color3.new(1, 0.262745, 0.262745)
    end

    task.spawn(function()
        if not Settings.FetchedMarketplace then
            Settings.OnProductsFetched:Wait()
        end

        local Robux = Settings.getFirstProductByType("Rent").Robux

        TextButton4.Text = "Rent for 24 hours for " .. utf8.char(57346) .. Robux
    end)

    return {
        Frame = Frame,
        BuyButton = TextButton,
        onAction = signal,
        setEnabled = function(visible)
            Frame.Visible = visible
            maid:DoCleaning()

            if visible then
                local MouseButton1Click = ImageButton.MouseButton1Click
                local cashName = "Cash"

                maid:GiveTask(MouseButton1Click:Connect(function()
                    signal:Fire(cashName)
                end))

                local MouseButton1Click2 = TextButton3.MouseButton1Click
                local v1 = "Cash"

                maid:GiveTask(MouseButton1Click2:Connect(function()
                    signal:Fire(v1)
                end))

                local MouseButton1Click3 = TextButton.MouseButton1Click
                local buyName = "Buy"

                maid:GiveTask(MouseButton1Click3:Connect(function()
                    signal:Fire(buyName)
                end))

                local MouseButton1Click4 = TextButton2.MouseButton1Click
                local cancelName = "Cancel"

                maid:GiveTask(MouseButton1Click4:Connect(function()
                    signal:Fire(cancelName)
                end))

                local MouseButton1Click5 = TextButton4.MouseButton1Click
                local rentName = "Rent"

                maid:GiveTask(MouseButton1Click5:Connect(function()
                    signal:Fire(rentName)
                end))
                task.spawn(Audio.ObjectLocal, Players.LocalPlayer, 131184732929614, {
                    Volume = 0.15
                })
            else
                maid2:DoCleaning()
            end
        end,
        setCash = function(p4)
            n1 = p4
            TextLabel2.Text = Format.Currency(p4)
        end,
        setVehicle = function(p5, p6, visible)
            maid2:DoCleaning()
            showVehicle(p5, p6, visible)
        end,
        setDynamicVehicle = function(p7, callback, visible)
            maid2:DoCleaning()
            showVehicle(p7, callback(), visible)
            maid2:GiveTask(Interval.every(0.25):Connect(function()
                showVehicle(p7, callback(), visible)
            end))
        end
    }
end
