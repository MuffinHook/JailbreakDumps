local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utils = require(ReplicatedStorage.EzUi.Utils)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local Signal = require(ReplicatedStorage.Std.Signal)
local HotbarItemRes = {}

HotbarItemRes.onLayoutChanged = Signal.new()

function HotbarItemRes.shouldUseVertical()
    local verticalHotbar = GameSettingsService.getSettingByName("verticalHotbar")

    if not verticalHotbar or not verticalHotbar:getValue() then
        return false
    end

    return InputUtils.isTouch() and not Utils.isSmallScreen()
end

function HotbarItemRes.isPcHorizontal()
    return not HotbarItemRes.shouldUseVertical() and not Utils.isSmallScreen() and not InputUtils.isTouch()
end

function HotbarItemRes.getIdleSize()
    if HotbarItemRes.shouldUseVertical() then
        return 0.85
    end

    return 1
end

function HotbarItemRes.getEquippedSize()
    if HotbarItemRes.shouldUseVertical() then
        return 0.95
    end

    return 1.17
end

function HotbarItemRes.getDragSize()
    if HotbarItemRes.shouldUseVertical() then
        return 1
    end

    return 1.2
end

function HotbarItemRes.init()
    local HotbarGui = script.Parent.Res.HotbarGui

    HotbarGui.Parent = Players.LocalPlayer.PlayerGui
    HotbarGui.DisplayOrder = 11
    HotbarItemRes.gui = HotbarGui

    local clone = HotbarGui.Container.Item:Clone()

    HotbarGui.Container.Item:Destroy()
    HotbarItemRes.presetFrame = clone

    local UIListLayout = HotbarGui:FindFirstChildWhichIsA("UIListLayout")
    local UIPadding = HotbarGui.UIPadding
    local Container = HotbarGui.Container
    local UIListLayout2 = Container:FindFirstChildWhichIsA("UIListLayout")
    local UIAspectRatioConstraint = Container:FindFirstChildWhichIsA("UIAspectRatioConstraint")

    local function setItemDominantAxis(dominantAxis)
        local UIAspectRatioConstraint = clone:FindFirstChildWhichIsA("UIAspectRatioConstraint")

        if UIAspectRatioConstraint then
            UIAspectRatioConstraint.DominantAxis = dominantAxis
        end

        for _, child in Container:GetChildren() do
            if child:IsA("GuiObject") then
                local UIAspectRatioConstraint = child:FindFirstChildWhichIsA("UIAspectRatioConstraint")

                if UIAspectRatioConstraint then
                    UIAspectRatioConstraint.DominantAxis = dominantAxis
                end
            end
        end
    end

    local function updateLayout()
        local shouldUseVertical = HotbarItemRes.shouldUseVertical()

        if shouldUseVertical then
            if UIListLayout then
                UIListLayout.FillDirection = Enum.FillDirection.Horizontal
                UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
                UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
            end

            UIPadding.PaddingBottom = UDim.new(0, 0)
            UIPadding.PaddingRight = UDim.new(0, 0)
            UIPadding.PaddingLeft = UDim.new(0, 0)
            UIPadding.PaddingTop = UDim.new(0, 0)
            Container.Size = UDim2.new(0.055, 0, 0, 0)

            if UIListLayout2 then
                UIListLayout2.FillDirection = Enum.FillDirection.Vertical
                UIListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Right
                UIListLayout2.VerticalAlignment = Enum.VerticalAlignment.Center
            end

            if UIAspectRatioConstraint then
                UIAspectRatioConstraint.AspectRatio = 0.08333333333333333
                UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
            end

            setItemDominantAxis(Enum.DominantAxis.Width)
        else
            if UIListLayout then
                UIListLayout.FillDirection = Enum.FillDirection.Vertical
                UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
            end

            UIPadding.PaddingRight = UDim.new(0, 0)
            UIPadding.PaddingLeft = UDim.new(0, 0)
            UIPadding.PaddingTop = UDim.new(0, 0)

            if UIListLayout2 then
                UIListLayout2.FillDirection = Enum.FillDirection.Horizontal
                UIListLayout2.HorizontalAlignment = Enum.HorizontalAlignment.Center
                UIListLayout2.VerticalAlignment = Enum.VerticalAlignment.Center
            end

            if UIAspectRatioConstraint then
                UIAspectRatioConstraint.AspectRatio = 12
                UIAspectRatioConstraint.DominantAxis = Enum.DominantAxis.Width
            end

            setItemDominantAxis(Enum.DominantAxis.Height)

            if Utils.isSmallScreen() then
                Container.Size = UDim2.new(0.7, 0, 1, 0)
                UIPadding.PaddingBottom = UDim.new(0.06, 0)
            else
                if InputUtils.isTouch() then
                    Container.Size = UDim2.new(0.7, 0, 1, 0)
                else
                    Container.Size = UDim2.new(0.4, 0, 1, 0)
                end

                UIPadding.PaddingBottom = UDim.new(0.01, 0)
            end
        end

        HotbarItemRes.onLayoutChanged:Fire(shouldUseVertical)
    end

    local function bindVerticalSetting(verticalSetting)
        verticalSetting.onChanged:Connect(updateLayout)
        updateLayout()
    end

    local verticalHotbar = GameSettingsService.getSettingByName("verticalHotbar")

    if verticalHotbar then
        verticalHotbar.onChanged:Connect(updateLayout)
    else
        GameSettingsService.onAdded:Connect(function(p1)
            if p1.name == "verticalHotbar" then
                p1.onChanged:Connect(updateLayout)
                updateLayout()
            end
        end)
    end

    updateLayout()
    Utils.getViewportSizeChangedSignal():Connect(updateLayout)
    InputUtils.onInputTypeChanged:Connect(updateLayout)
end

return HotbarItemRes
