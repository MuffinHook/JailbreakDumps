local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local SurfaceUtils = require(script.Parent.SurfaceUtils)
local Surface = {}

Surface.__index = Surface
Surface.__ClassName = "Surface"

function Surface.new(obj)
    local self = {}

    setmetatable(self, Surface)
    self._maid = Maid.new()
    self._obj = obj

    return self
end

function Surface.GetPlacementPrism(self)
    return SurfaceUtils.getPlacementPrism(self._obj.CFrame, self._obj.Size)
end

function Surface.GetStandingPrism(self)
    return SurfaceUtils.getStandingPrism(self._obj.CFrame, self._obj.Size)
end

function Surface.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return Surface
