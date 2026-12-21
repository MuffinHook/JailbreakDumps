local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Logic = require(ReplicatedStorage.Module.Logic)

local function Update(p1, MouseLocation)
    local v1 = p1.Spring:Update()
    local CrossHair = p1.Gui.CrossHair

    MouseLocation = MouseLocation or UserInputService:GetMouseLocation()

    local AbsoluteSize = CrossHair.AbsoluteSize

    CrossHair.Position = UDim2.new(0, MouseLocation.X - AbsoluteSize.X * 0.5, 0, MouseLocation.Y - AbsoluteSize.Y * 0.5)
    CrossHair.VerticalTop.Position = UDim2.new(0.5, 0, 0, -v1)
    CrossHair.VerticalBottom.Position = UDim2.new(0.5, 0, 0.5, v1)
    CrossHair.HorizontalLeft.Position = UDim2.new(0, -v1, 0.5, -1)
    CrossHair.HorizontalRight.Position = UDim2.new(0.5, v1, 0.5, -1)
end

local color = Color3.new(1, 0, 0)
local color2 = Color3.new(1, 1, 1)

local function FlareCrossHair(p2)
    local int = p2.Int + 1

    p2.Int = int

    local Gui = p2.Gui

    if not Gui then
        return false
    end

    local CrossHair = Gui.CrossHair
    local VerticalTop = CrossHair.VerticalTop
    local VerticalBottom = CrossHair.VerticalBottom
    local HorizontalLeft = CrossHair.HorizontalLeft
    local HorizontalRight = CrossHair.HorizontalRight

    VerticalTop.BackgroundColor3 = color
    VerticalBottom.BackgroundColor3 = color
    HorizontalLeft.BackgroundColor3 = color
    HorizontalRight.BackgroundColor3 = color
    delay(0.1, function()
        if p2.Int ~= int then
            return
        end

        VerticalTop.BackgroundColor3 = color2
        VerticalBottom.BackgroundColor3 = color2
        HorizontalLeft.BackgroundColor3 = color2
        HorizontalRight.BackgroundColor3 = color2
    end)
end

local function ADS(p3, p4)
    p3.Spring:SetTarget(if p4 then 2 else 5)
end

local function EnableCrossHair(p5)
    UserInputService.MouseIconEnabled = false
    p5.Gui.Enabled = true
end

local function DisableCrossHair(p6)
    UserInputService.MouseIconEnabled = true
    p6.Gui.Enabled = false
end

local function DestroyCrossHair(p7)
    UserInputService.MouseIconEnabled = true
    p7.Gui.Enabled = false
    p7.Gui:Destroy()
    p7.Gui = nil
end

return {
    Make = function()
        local Spring = Logic.MakeSpring()

        Spring.p = 0
        Spring.v = 0
        Spring.Target = 5
        Spring.Freq = 20
        Spring.Damp = 0.7

        local clone = ReplicatedStorage.Resource.CrossHairGui:Clone()

        clone.Enabled = false

        local crossHair = {
            Int = 1,
            Gui = clone,
            Spring = Spring,
            Update = Update,
            Destroy = DestroyCrossHair,
            ADS = ADS,
            Flare = FlareCrossHair,
            Enable = EnableCrossHair,
            Disable = DisableCrossHair
        }

        UserInputService.MouseIconEnabled = false
        crossHair.Gui.Enabled = true

        return crossHair
    end
}
