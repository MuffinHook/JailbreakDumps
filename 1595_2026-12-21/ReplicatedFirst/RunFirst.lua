local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")

if script.Parent ~= ReplicatedFirst then
    return
end

local t1 = {}

t1.Trade = {
    image = "rbxassetid://9839090323",
    aspectRatio = 2
}
t1.Battle = {
    image = "rbxassetid://12668259770",
    aspectRatio = 2
}
t1.Jailbreak = {
    image = "rbxassetid://106002273326214",
    aspectRatio = 2
}

local ScreenGui = Instance.new("ScreenGui")

ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 50

local Frame = Instance.new("Frame")

Frame.Parent = ScreenGui
Frame.Size = UDim2.new(1, 0, 1, 0)
Frame.BackgroundTransparency = 0
Frame.BackgroundColor3 = Color3.new(0, 0, 0)
Frame.BorderSizePixel = 0

local ImageLabel = Instance.new("ImageLabel")

ImageLabel.BackgroundTransparency = 1
ImageLabel.Size = UDim2.new(0.25, 0, 0.25, 0)
ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
ImageLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
ImageLabel.Parent = ScreenGui

local UIAspectRatioConstraint = Instance.new("UIAspectRatioConstraint")

UIAspectRatioConstraint.Parent = ImageLabel

local TextLabel = Instance.new("TextLabel")

TextLabel.BackgroundTransparency = 1
TextLabel.Size = UDim2.new(1, 0, 0.085, 0)
TextLabel.Position = UDim2.new(0, 0, 0.672, 0)
TextLabel.TextStrokeTransparency = 1
TextLabel.TextScaled = true
TextLabel.TextColor3 = Color3.new(1, 1, 1)
TextLabel.Font = Enum.Font.LuckiestGuy
TextLabel.Text = ""
TextLabel.Parent = ScreenGui
TweenService:Create(
    ImageLabel,
    TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.In, -1, true),
    {
        ImageTransparency = 1,
        Size = UDim2.fromScale(0.4, 0.4)
    }
):Play()

local function setTitle(p1)
    UIAspectRatioConstraint.AspectRatio = p1.aspectRatio
    ImageLabel.Image = p1.image
end

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local n1 = 0

local function handleTeleport(teleport)
    n1 += 1

    local v2 = n1
    local v3 = teleport == nil

    teleport = teleport or {}
    TextLabel.Text = ""

    if teleport.tradeLoadingScreen or teleport.worldName == "TRADE_WORLD" then
        local Trade = t1.Trade

        UIAspectRatioConstraint.AspectRatio = Trade.aspectRatio
        ImageLabel.Image = Trade.image
    elseif teleport.battleLoadingScreen then
        local Battle = t1.Battle

        UIAspectRatioConstraint.AspectRatio = Battle.aspectRatio
        ImageLabel.Image = Battle.image
    else
        local Jailbreak = t1.Jailbreak

        UIAspectRatioConstraint.AspectRatio = Jailbreak.aspectRatio
        ImageLabel.Image = Jailbreak.image

        if teleport.migrationLoadingScreen then
            TextLabel.Text = "Server Updating... Please wait!"
        elseif v3 then
            task.delay(7, function()
                if ScreenGui.Parent ~= nil and v2 == n1 then
                    TextLabel.Text = "Roblox is taking a while to load your data. Please wait."
                end
            end)
        end
    end

    ScreenGui.Parent = PlayerGui
end

local v1 = false
local LocalPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()

if LocalPlayerTeleportData then
    ReplicatedFirst:RemoveDefaultLoadingScreen()
    handleTeleport(LocalPlayerTeleportData)
else
    task.delay(3, function()
        if not v1 then
            handleTeleport()
        end
    end)
end

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if not LocalPlayer.Character then
    LocalPlayer.CharacterAdded:Wait()
end

v1 = true
ScreenGui.Parent = nil
require(ReplicatedStorage.Std.Maid).new():GiveTask(ReplicatedStorage:WaitForChild(require(ReplicatedStorage.WorldTeleport.WorldTeleportConsts).TELEPORT_HAPPENING_REMOTE).onClientEvent:Connect(function(teleport)
    handleTeleport(teleport)
    TeleportService:SetTeleportGui(ScreenGui)

    if not (teleport and teleport.migrationLoadingScreen) then
        task.delay(10, function()
            ScreenGui.Parent = nil
        end)
    end
end))
TeleportService.TeleportInitFailed:Connect(function(player)
    if player == LocalPlayer then
        ScreenGui.Parent = nil
    end
end)
