local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Spring = require(ReplicatedStorage.Std.Spring)
local Maid = require(ReplicatedStorage.Std.Maid)
local ShockwaveScreenFx = {}

ShockwaveScreenFx.__index = ShockwaveScreenFx

function ShockwaveScreenFx.new()
    local self = {}

    setmetatable(self, ShockwaveScreenFx)
    self._maid = Maid.new()
    self._springActive = Spring.new(0, 0, 0.8, 1)
    self._targetColor = Color3.fromRGB(255, 255, 255)
    self:_createFx()

    return self
end

function ShockwaveScreenFx._createFx(self)
    local BlurEffect = Instance.new("BlurEffect")

    BlurEffect.Size = 0
    BlurEffect.Enabled = false
    BlurEffect.Parent = game:GetService("Lighting")
    self._blur = BlurEffect
    self._maid:GiveTask(self._blur)

    local ColorCorrectionEffect = Instance.new("ColorCorrectionEffect")

    ColorCorrectionEffect.Enabled = false
    ColorCorrectionEffect.Parent = game:GetService("Lighting")
    self._colorCorrection = ColorCorrectionEffect
    self._maid:GiveTask(self._colorCorrection)

    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = LocalPlayer.PlayerGui
    self._maid:GiveTask(ScreenGui)

    local Frame = Instance.new("Frame")

    Frame.Size = UDim2.new(1, 0, 1, 0)
    Frame.BackgroundColor3 = self._targetColor
    Frame.Visible = false
    Frame.Parent = ScreenGui
    self._colorFrame = Frame
end

function ShockwaveScreenFx.SetActive(self, active)
    self._springActive:SetTarget(if active then 1 else 0)
end

function ShockwaveScreenFx.Update(self)
    local alpha = self._springActive:Update()
    local enabled = alpha >= 0.001

    if enabled then
        local v2 = math.max(0, 1 - math.abs(alpha * 2 / 0.2 - 1))

        self._blur.Size = v2 * 15

        local transparency = 1 - alpha * 0.01

        if transparency < 0.999 then
            self._colorFrame.Visible = true
        else
            self._colorFrame.Visible = false
        end

        self._colorFrame.Transparency = transparency
    end

    if self._blur.Enabled ~= enabled then
        self._blur.Enabled = enabled
    end

    local v1 = alpha > 0.001

    if v1 then
        self._colorCorrection.Saturation = 1 * alpha

        local tintColor = Color3.new(1, 1, 1):lerp(self._targetColor, alpha)

        self._colorCorrection.TintColor = tintColor
    end

    if self._colorCorrection.Enabled ~= v1 then
        self._colorCorrection.Enabled = v1
    end
end

function ShockwaveScreenFx.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
    setmetatable(self, nil)
end

return ShockwaveScreenFx
