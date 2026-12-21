local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Maid = require(ReplicatedStorage.Std.Maid)
local Format = require(ReplicatedStorage.Module.Format)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local ColorUtils = require(ReplicatedStorage.Std.ColorUtils)
local RobberyMoneyUI = {}

RobberyMoneyUI.Formatter = {}
RobberyMoneyUI.CurrentTier = 1

function RobberyMoneyUI.Formatter.Cash(p1, p2)
    return ("%s / %s"):format(Format.Currency(p1), Format.Currency(p2))
end

function RobberyMoneyUI.Formatter.CashNoMax(p3)
    return ("%s Cash"):format(Format.Currency(p3))
end

function RobberyMoneyUI.Formatter.Weight(p4, p5)
    return ("%d kg / %d kg"):format(p4, p5)
end

RobberyMoneyUI.SelectedFormatter = RobberyMoneyUI.Formatter.Cash

function RobberyMoneyUI.Init()
    local RobberyMoneyGui = ReplicatedStorage.StarterGui:FindFirstChild("RobberyMoneyGui")

    RobberyMoneyGui.Parent = LocalPlayer.PlayerGui
    RobberyMoneyUI.Gui = RobberyMoneyGui.Frame
end

function RobberyMoneyUI.GetMaxSizeForTier(currentTier)
    assert(currentTier ~= nil)
    assert(currentTier >= 1)

    return RobberyMoneyUI.Gui.Container.Bottom.Progress.Tiers:FindFirstChild("Tier" .. currentTier).Position.X.Scale
end

local tween
local tweenInfo = TweenInfo.new(1.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

function RobberyMoneyUI.Show()
    if RobberyMoneyUI.Maid ~= nil then
        return false
    end

    local Gui = RobberyMoneyUI.Gui
    local maid = Maid.new()

    RobberyMoneyUI.Maid = maid

    if tween then
        tween:Cancel()
    end

    Gui.Position = UDim2.fromScale(1, 0)
    Gui.Visible = true
    tween = TweenService:Create(Gui, tweenInfo, {
        Position = UDim2.fromScale(0, 0)
    })
    tween:Play()
    maid:GiveTask(function()
        if tween then
            tween:Cancel()
        end

        tween = TweenService:Create(Gui, tweenInfo2, {
            Position = UDim2.fromScale(1, 0)
        })
        tween:Play()
        tween.Completed:Once(function(playbackState)
            if playbackState == Enum.PlaybackState.Completed then
                Gui.Visible = false
            end
        end)
    end)
    Gui.Container.Bottom.Progress.Slider.Value.Size = UDim2.new(0, 0, 1, 0)
    maid:GiveTask(function()
        Gui.Container.Bottom.Progress.Slider.Value.Size = UDim2.new(0, 0, 1, 0)
    end)
end

function RobberyMoneyUI.getUpgradeButton()
    return RobberyMoneyUI.Gui.Container.Top.Upgrade
end

function RobberyMoneyUI.SetFormatter(selectedFormatter)
    RobberyMoneyUI.SelectedFormatter = selectedFormatter
end

function RobberyMoneyUI.SetTime(time)
    local Gui = RobberyMoneyUI.Gui

    Gui.Container.Time.Visible = time ~= nil

    if time ~= nil then
        if time > 60 then
            local v1 = math.floor(time / 60)
            local v2 = math.floor(time % 60)

            Gui.Container.Time.Text = ("%d:%02d"):format(math.max(v1, 0), (math.max(v2, 0)))
        else
            Gui.Container.Time.Text = ("%d"):format((math.max(time, 0)))
        end
    end
end

function RobberyMoneyUI.SetTier(p6, visible)
    assert(p6 ~= nil)
    assert(p6 >= 1)
    assert(visible ~= nil)

    local Gui = RobberyMoneyUI.Gui
    local Tiers = Gui.Container.Bottom.Progress.Tiers
    local n1 = 0

    for _, child in ipairs(Tiers:GetChildren()) do
        if child:IsA("Frame") then
            n1 += 1
        end
    end

    assert(p6 <= n1)

    for i = 1, n1 do
        local Tier = Tiers:FindFirstChild("Tier" .. i)

        if i == p6 then
            Tier.BackgroundTransparency = 0
            Tier.Circle.Tier.UIGradient.Enabled = false
        else
            Tier.BackgroundTransparency = 0.7
            Tier.Circle.Tier.UIGradient.Enabled = true
        end

        Tier.Visible = visible
    end

    local Top = Gui.Container.Top
    local v3 = p6 < n1 and RobberyMoneyUI.SelectedFormatter ~= RobberyMoneyUI.Formatter.CashNoMax and visible

    Top.Upgrade.Visible = v3
    Top.Alternative.Visible = not v3

    if v3 then
        Top.Upgrade.Title.Text = ("Unlock Tier %d"):format(p6 + 1)
    end

    RobberyMoneyUI.CurrentTier = visible and p6 or n1
end

local tween2
local tweenInfo3 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function RobberyMoneyUI.SetMoney(p7, p8, p9)
    assert(p7)
    assert(p8)

    local Gui = RobberyMoneyUI.Gui
    local text = RobberyMoneyUI.SelectedFormatter(p7, p8)

    Gui.Container.Bottom.Progress.Amount.Text = text

    if tween2 then
        tween2:Cancel()
    end

    if RobberyMoneyUI.SelectedFormatter == RobberyMoneyUI.Formatter.CashNoMax then
        if p9 then
            Gui.Container.Bottom.Progress.Slider.Value.Size = UDim2.new(1, 0, 1, 0)
        else
            Gui.Container.Bottom.Progress.Slider.Value.Size = UDim2.new(0, 0, 1, 0)
            tween2 = TweenService:Create(Gui.Container.Bottom.Progress.Slider.Value, tweenInfo3, {
                Size = UDim2.new(1, 0, 1, 0)
            })
            tween2:Play()
        end

        Gui.Container.Bottom.Progress.Tiers.Visible = false
    else
        local MaxSize = RobberyMoneyUI.GetMaxSizeForTier(RobberyMoneyUI.CurrentTier)
        local size = UDim2.new(MaxSize * p7 / p8, 0, 1, 0)

        if p9 then
            Gui.Container.Bottom.Progress.Slider.Value.Size = size
        else
            tween2 = TweenService:Create(Gui.Container.Bottom.Progress.Slider.Value, tweenInfo3, {
                Size = size
            })
            tween2:Play()
        end

        Gui.Container.Bottom.Progress.Tiers.Visible = true
    end
end

function RobberyMoneyUI.SetMessage(text)
    local Gui = RobberyMoneyUI.Gui

    if text ~= nil then
        Gui.Container.Message.Visible = true
        Gui.Container.Message.Text = text
    else
        Gui.Container.Message.Visible = false
    end
end

local function setColor(instance, color: Color3)
    if instance:IsA("Frame") then
        instance.BackgroundColor3 = color
    elseif instance:IsA("TextLabel") or instance:IsA("TextButton") then
        instance.BackgroundColor3 = color
        instance.TextColor3 = color
    elseif instance:IsA("UIStroke") then
        instance.Color = color
    elseif instance:IsA("UIGradient") then
        instance.Color = ColorSequence.new(color)
    end
end

local function changeColor(container, p10: Color3)
    local color = ColorUtils.saturateBy(ColorUtils.brightenBy(p10, -0.455), 0.093)

    if p10 == Color3.fromRGB(194, 248, 117) then
        color = ColorUtils.hueBy(color, 0.102)
    end

    local v4 = ColorUtils.brightenTo(p10, 1)

    for _, instance in container:QueryDescendants("[$baseColor]") do
        setColor(instance, p10)
    end

    for _, instance in container:QueryDescendants("[$darkColor]") do
        setColor(instance, color)
    end

    for _, instance in container:QueryDescendants("[$brightColor]") do
        setColor(instance, v4)
    end
end

function RobberyMoneyUI.SetRobbery(robbery)
    local Container = RobberyMoneyUI.Gui.Container
    local frameData = RobberyConsts.DATA_ROBBERY[robbery].frameData or {}
    local v5 = "rbxassetid://" .. (frameData.cashImageId or 4912231216)
    local image = "rbxassetid://" .. (frameData.topImageId or 83554444602066)
    local alternativeText = frameData.alternativeText or "COLLECTING..."

    changeColor(Container, frameData.color or Color3.fromRGB(194, 248, 117))
    Container.Icon.Image = image
    Container.Bottom.Progress.Icon.Image = v5
    Container.Top.Alternative.Title.Text = alternativeText
end

function RobberyMoneyUI.Hide()
    if RobberyMoneyUI.Maid == nil then
        return false
    end

    RobberyMoneyUI.Maid:Destroy()
    RobberyMoneyUI.Maid = nil
end

return RobberyMoneyUI
