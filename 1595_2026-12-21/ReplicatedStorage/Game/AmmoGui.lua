game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Game.GameUtil)
require(ReplicatedStorage.Resource.Settings)
local CurrentCamera = workspace.CurrentCamera
local AmmoGui = {}

AmmoGui.__index = AmmoGui

function AmmoGui.Init(self)
    local AmmoGui2 = self.GetScreenGui("AmmoGui")

    AmmoGui.Gui = AmmoGui2
    AmmoGui.Frame = AmmoGui2:WaitForChild("Frame")
    AmmoGui.Frame2 = AmmoGui2:WaitForChild("Frame2")
end

function AmmoGui.SetColor(_)
end

function AmmoGui.new(p3)
    local self = {}

    setmetatable(self, AmmoGui)
    AmmoGui.Gui.Enabled = true
    AmmoGui.Frame.ItemName.Text = ("// %s"):format(p3)
    AmmoGui.Frame2.ItemName.Text = ("// %s"):format(p3)

    return self
end

function AmmoGui.Update(self, p5, maxAmmo)
    if maxAmmo ~= nil then
        self.MaxAmmo = maxAmmo
    end

    local Frame = AmmoGui.Frame
    local Frame2 = AmmoGui.Frame2

    Frame.Ammo.Text = ("%d/"):format(p5)
    Frame.MagSize.Text = maxAmmo or ""
    Frame2.Ammo.Text = ("%d/"):format(p5)
    Frame2.MagSize.Text = maxAmmo or ""

    if p5 <= 0 then
        Frame.Ammo.TextColor3 = Color3.new(1, 0, 0)
        Frame.MagSize.TextColor3 = Color3.new(1, 0, 0)
        Frame2.Ammo.TextColor3 = Color3.new(1, 0, 0)
        Frame2.MagSize.TextColor3 = Color3.new(1, 0, 0)
    else
        Frame.Ammo.TextColor3 = Color3.new(1, 1, 1)
        Frame.MagSize.TextColor3 = Color3.new(1, 1, 1)
        Frame2.Ammo.TextColor3 = Color3.new(1, 1, 1)
        Frame2.MagSize.TextColor3 = Color3.new(1, 1, 1)
    end
end

function AmmoGui.UpdatePosition(_, p7, p8)
    local Frame = AmmoGui.Frame
    local Frame2 = AmmoGui.Frame2
    local v1, v3 = CurrentCamera:WorldToScreenPoint(p7.Position)
    local v2 = (CurrentCamera.CFrame.Position - CurrentCamera.Focus.Position).Magnitude < 4

    if v1 then
        local position = UDim2.new(0, v1.X + 30, 0, v1.Y + 75)

        if Frame.Visible == false then
            Frame.Position = position
        else
            Frame.Position = Frame.Position:Lerp(position, 0.25 * (60 * p8))
        end
    end

    Frame.Visible = v3 and not v2
    Frame2.Visible = not Frame.Visible
end

function AmmoGui.Destroy(_)
    AmmoGui.Gui.Enabled = false
    AmmoGui.Frame.Visible = false
    AmmoGui.Frame2.Visible = false
end

return AmmoGui
