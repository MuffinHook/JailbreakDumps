local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Maid = require(ReplicatedStorage.Std.Maid)
require(ReplicatedStorage.Std.Signal)
local ScreenFade = {}

ScreenFade.__index = ScreenFade

local function _makeFadeGui()
    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.DisplayOrder = 100
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.ClipToDeviceSafeArea = false
    ScreenGui.ScreenInsets = Enum.ScreenInsets.None
    ScreenGui.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    ScreenGui.ResetOnSpawn = false
    ScreenGui.Name = "_Fade"

    local Frame = Instance.new("Frame")

    Frame.Position = UDim2.fromScale(0, 0)
    Frame.Size = UDim2.fromScale(1, 1)
    Frame.BorderSizePixel = 0
    Frame.Interactable = false
    Frame.BackgroundTransparency = 1
    Frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Frame.Parent = ScreenGui

    return ScreenGui, Frame
end

function ScreenFade.new()
    local self = {}

    setmetatable(self, ScreenFade)
    self.maid = Maid.new()

    local v1, frame = _makeFadeGui()

    self.maid:GiveTask(v1)
    v1.Parent = Players.LocalPlayer.PlayerGui
    self.frame = frame

    return self
end

function ScreenFade._FadeTo(self, backgroundTransparency, p2)
    if self._tween then
        self._tween:Cancel()
    end

    self._tween = TweenService:Create(self.frame, p2, {
        BackgroundTransparency = backgroundTransparency
    })
    self._tween:Play()
end

function ScreenFade.FadeToLinear(self, backgroundTransparency, p4)
    self:_FadeTo(backgroundTransparency, TweenInfo.new(p4, 0))
end

function ScreenFade.Set(self, backgroundTransparency)
    if self._tween then
        self._tween:Cancel()
    end

    self.frame.BackgroundTransparency = backgroundTransparency
end

function ScreenFade.SetColor(self, backgroundColor3)
    self.frame.BackgroundColor3 = backgroundColor3
end

function ScreenFade.Destroy(self)
    self.maid:Destroy()
    setmetatable(self, nil)
end

return ScreenFade
