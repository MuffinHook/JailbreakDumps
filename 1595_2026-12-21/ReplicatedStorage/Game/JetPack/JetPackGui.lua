local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local JetPackUtil = require(ReplicatedStorage.Game.JetPack.JetPackUtil)
local Animation = require(ReplicatedStorage.Module.Animation)
local Signal = require(ReplicatedStorage.Std.Signal)

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local JetPackGui = {}

JetPackGui.OnRefillClicked = Signal.new()
JetPackGui.MaxFuel = 10
JetPackGui.Fuel = JetPackGui.MaxFuel

function JetPackGui.Init()
    local clone = ReplicatedStorage.Resource.JetPack.JetPackGui:Clone()

    clone.Parent = LocalPlayer.PlayerGui
    clone.Refill.Exit.MouseButton1Down:Connect(function()
        clone.Refill.Visible = false
    end)
    clone.Refill.Left.Buy.MouseButton1Down:Connect(function()
        JetPackGui.OnRefillClicked:Fire("Standard")
        clone.Refill.Visible = false
    end)
    clone.Refill.Right.Buy.MouseButton1Down:Connect(function()
        JetPackGui.OnRefillClicked:Fire("Rocket")
        clone.Refill.Visible = false
    end)
    clone.Fuel.Refill.MouseButton1Down:Connect(function()
        JetPackGui.OnRefillClicked:Fire("Standard")
    end)
    JetPackGui.Gui = clone
end

function JetPackGui.OpenFuel()
    local Gui = JetPackGui.Gui

    if JetPackGui.AnimFuel then
        JetPackGui.AnimFuel:Destroy()
        JetPackGui.AnimFuel = nil
    end

    Gui.Fuel.Meter.Visible = true
    Gui.Fuel.Meter.BackgroundTransparency = 1
    Gui.Fuel.Meter.Value.BackgroundTransparency = 1

    local t1 = {
        Duration = 0.5,
        OnUpdate = function(_, _, p4)
            local v1 = p4

            p4 = v1 < 0.5 and 2 * v1 * v1 or -1 - 2 * (v1 - 2) * v1
            Gui.Fuel.Meter.Value.Size = UDim2.new(p4 * JetPackGui.Fuel / JetPackGui.MaxFuel, 0, 1, 0)
            Gui.Fuel.Meter.BackgroundTransparency = 1 - p4
            Gui.Fuel.Meter.Value.BackgroundTransparency = 1 - p4
        end,
        OnComplete = function()
            JetPackGui.AnimFuel = nil
        end
    }

    JetPackGui.AnimFuel = Animation.new(t1)
end

function JetPackGui.CloseFuel()
    local Gui = JetPackGui.Gui

    if JetPackGui.AnimFuel then
        JetPackGui.AnimFuel:Destroy()
        JetPackGui.AnimFuel = nil
    end

    local t2 = {
        Duration = 0.5,
        OnUpdate = function(_, _, p7)
            p7 = 1 - (p7 < 0.5 and 2 * p7 * p7 or -1 - 2 * (p7 - 2) * p7)
            Gui.Fuel.Meter.BackgroundTransparency = 1 - p7
            Gui.Fuel.Meter.Value.BackgroundTransparency = 1 - p7
        end,
        OnComplete = function()
            Gui.Fuel.Meter.Visible = false
            JetPackGui.AnimFuel = nil
        end
    }

    JetPackGui.AnimFuel = Animation.new(t2)
end

function JetPackGui.IsFuelAnimating()
    return JetPackGui.AnimFuel ~= nil
end

function JetPackGui.IsFuelOpen()
    return JetPackGui.Gui.Fuel.Meter.Visible
end

function JetPackGui.UpdateFuel(fuel, maxFuel)
    assert(fuel)
    assert(maxFuel)

    if JetPackGui.AnimFuel then
        JetPackGui.Fuel = fuel
        JetPackGui.MaxFuel = maxFuel
    elseif math.abs(fuel - JetPackGui.Fuel) > 0.0001 then
        JetPackGui.Fuel = fuel
        JetPackGui.MaxFuel = maxFuel

        local Gui = JetPackGui.Gui
        local xScale = JetPackGui.Fuel / JetPackGui.MaxFuel

        Gui.Fuel.Meter.Value.Size = UDim2.new(xScale, 0, 1, 0)
    end
end

function JetPackGui.SetFuelType(fuelType)
    assert(fuelType)

    local fuel = JetPackUtil.Fuel[fuelType]

    assert(fuel)
    JetPackGui.Gui.Fuel.Meter.Value.BackgroundColor3 = fuel.MeterColor
end

function JetPackGui.FlashRefill()
    if JetPackGui.FlashRefillOpen == true then
        return
    end

    JetPackGui.FlashRefillOpen = true

    local Gui = JetPackGui.Gui

    Gui.Fuel.Refill.Visible = true
    Gui.Fuel.Refill.Transparency = 1

    local t3 = {
        Duration = 0.5,
        OnUpdate = function(_, _, p10)
            Gui.Fuel.Refill.Transparency = 1 - (p10 < 0.5 and 2 * p10 * p10 or -1 - 2 * (p10 - 2) * p10)
        end
    }

    Animation.new(t3)
    task.delay(3, function()
        local t4 = {
            Duration = 0.5,
            OnUpdate = function(_, _, p13)
                Gui.Fuel.Refill.Transparency = p13 < 0.5 and 2 * p13 * p13 or -1 - 2 * (p13 - 2) * p13
            end,
            OnComplete = function()
                Gui.Fuel.Refill.Visible = false
                JetPackGui.FlashRefillOpen = false
            end
        }

        Animation.new(t4)
    end)
end

return JetPackGui
