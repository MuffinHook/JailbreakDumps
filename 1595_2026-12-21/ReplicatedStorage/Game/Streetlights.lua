local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local t1 = {}

t1.__index = t1

function t1.new(obj)
    local self = {}

    setmetatable(self, t1)
    self._maid = Maid.new()
    self._obj = obj

    return self
end

function t1.SetValue(self, enabled)
    local Light = self._obj:FindFirstChild("Light")

    Light:FindFirstChildWhichIsA("Light", true).Enabled = enabled
    Light.Material = enabled and Enum.Material.Neon or Enum.Material.SmoothPlastic
end

function t1.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
    setmetatable(self, nil)
end

local Streetlights = {}

Streetlights._enabled = false

function Streetlights.init()
    local Streetlight = Binder.new("Streetlight", t1)

    Streetlights._binder = Streetlight
    Streetlight:GetClassAddedSignal():Connect(function(streetlight)
        streetlight:SetValue(Streetlights._enabled)
    end)
    Streetlight:Start()
end

function Streetlights.SetEnabled(enabled)
    Streetlights._enabled = enabled

    for _, value in ipairs(Streetlights._binder:GetAll()) do
        if value.SetValue then
            value:SetValue(enabled)
        end

        wait(math.random() * 0.1)
    end
end

function Streetlights.Flicker()
    local enabled = true

    for _ = 1, 10 do
        enabled = not enabled

        for _, value in ipairs(Streetlights._binder:GetAll()) do
            value:SetValue(enabled)
        end

        wait(0.2)
    end

    for _, value in ipairs(Streetlights._binder:GetAll()) do
        value:SetValue(Streetlights._enabled)
    end
end

return Streetlights
