local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Basic = require(script.Parent.Basic)
local Handcuffs = require(ReplicatedStorage.Game.ItemConfig.Handcuffs)
local Handcuffs2 = {}

Handcuffs2.__ClassName = "Handcuffs"
Handcuffs2.__index = Handcuffs2
setmetatable(Handcuffs2, Basic)

function Handcuffs2.new(p1, p2, p3)
    local self = Basic.new(p1, p2, Handcuffs, p3)

    setmetatable(self, Handcuffs2)
    self.SpringItemOffset:SetTarget(Vector3.new(0, 0.3, -1))

    return self
end

function Handcuffs2.InputBegan(self, ...)
    Basic.InputBegan(self, ...)
end

function Handcuffs2.InputEnded(_)
end

return Handcuffs2
