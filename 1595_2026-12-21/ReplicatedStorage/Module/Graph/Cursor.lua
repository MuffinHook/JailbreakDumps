local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Cursor = {}

Cursor.__index = Cursor

function Cursor.new(graph, node)
    assert(graph)
    assert(node)

    local self = {}

    setmetatable(self, Cursor)
    self.Graph = graph
    self.Node = node

    return self
end

function Cursor.GetOnWalkedSignal(self)
    if self._onWalkedSignal == nil then
        self._onWalkedSignal = Signal.new()
    end

    return self._onWalkedSignal
end

function Cursor.WalkTo(self, node)
    assert(node)

    if not self.Graph:HasEdge(self.Node, node) then
        return false
    end

    self.Node = node

    if self._onWalkedSignal then
        self._onWalkedSignal:Fire(node)
    end

    return true
end

return Cursor
