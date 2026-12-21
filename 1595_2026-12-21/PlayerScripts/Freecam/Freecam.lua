local CaptureService = game:GetService("CaptureService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)

local function makeTriggerCommand()
    local TextChatCommand = Instance.new("TextChatCommand")

    TextChatCommand.Name = "Freecam"
    TextChatCommand.PrimaryAlias = "/freecam"
    TextChatCommand.SecondaryAlias = "/fc"
    TextChatCommand.AutocompleteVisible = true
    TextChatCommand.Parent = TextChatService

    return TextChatCommand.Triggered
end

local PlayerGui = Players.LocalPlayer.PlayerGui
local child, FreecamScript

local function toggleFreecam()
    FreecamScript:SetAttribute("FreecamEnabled", not (FreecamScript:GetAttribute("FreecamEnabled") == true))
end

local ScreenGui

local function buildExitFreecamGui()
    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ExitGui"
    ScreenGui.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
    ScreenGui.ResetOnSpawn = false
    Instance.new("UIPadding", ScreenGui).PaddingLeft = UDim.new(0, 4)

    local TextButton = Instance.new("TextButton")
    local ImageLabel = Instance.new("ImageLabel")

    ImageLabel.Size = UDim2.fromScale(1, 1)
    ImageLabel.BackgroundTransparency = 1
    ImageLabel.Image = "rbxassetid://111688800829935"
    ImageLabel.Rotation = 45
    ImageLabel.Parent = TextButton
    TextButton.Text = ""
    TextButton.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
    TextButton.BackgroundTransparency = 0.08
    TextButton.Size = UDim2.fromScale(0.6, 0.6)
    TextButton.Position = UDim2.fromScale(0, 0.5)
    TextButton.AnchorPoint = Vector2.new(0, 0.4)
    Instance.new("UIAspectRatioConstraint", TextButton)
    Instance.new("UICorner", TextButton).CornerRadius = UDim.new(0.8, 0)
    TextButton.Parent = ScreenGui
    ScreenGui.Parent = child
    TextButton.MouseButton1Down:Connect(function()
        FreecamScript:SetAttribute("FreecamEnabled", not (FreecamScript:GetAttribute("FreecamEnabled") == true))
    end)
end

local function freecamStateChanged()
    local FreecamEnabled = FreecamScript:GetAttribute("FreecamEnabled") == true

    CharacterUtil.LockMovement = FreecamEnabled

    if FreecamEnabled and not ScreenGui then
        buildExitFreecamGui()
    elseif not FreecamEnabled and ScreenGui then
        ScreenGui:Destroy()
        ScreenGui = nil
    end
end

local function initFreecam()
    FreecamScript = child:WaitForChild("FreecamScript")

    local TextChatCommand = Instance.new("TextChatCommand")

    TextChatCommand.Name = "Freecam"
    TextChatCommand.PrimaryAlias = "/freecam"
    TextChatCommand.SecondaryAlias = "/fc"
    TextChatCommand.AutocompleteVisible = true
    TextChatCommand.Parent = TextChatService
    TextChatCommand.Triggered:Connect(function()
        FreecamScript:SetAttribute("FreecamEnabled", not (FreecamScript:GetAttribute("FreecamEnabled") == true))
    end)
    task.spawn(freecamStateChanged)
    FreecamScript:GetAttributeChangedSignal("FreecamEnabled"):Connect(freecamStateChanged)
end

local function checkGui(child2)
    if child == nil and child2 and child2:IsA("ScreenGui") and child2.Name == "JailbreakFreecam" then
        child = child2
        task.spawn(initFreecam)
    end
end

for _, child2 in PlayerGui:GetChildren() do
    if child == nil and child2 and child2:IsA("ScreenGui") and child2.Name == "JailbreakFreecam" then
        child = child2
        task.spawn(initFreecam)
    end
end

PlayerGui.ChildAdded:Connect(checkGui)
CaptureService.CaptureBegan:Connect(function(captureType)
    if captureType == Enum.CaptureType.Screenshot and ScreenGui then
        ScreenGui.Enabled = false
    end
end)
CaptureService.CaptureEnded:Connect(function(captureType)
    if captureType == Enum.CaptureType.Screenshot and ScreenGui then
        ScreenGui.Enabled = true
    end
end)
