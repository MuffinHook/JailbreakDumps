local Symbol = require(script.Parent.Symbol)
local strict = require(script.Parent.strict)
local proxy = newproxy(true)
local t1 = {}

local function addType(p1)
    t1[p1] = Symbol.named("Roact" .. p1)
end

t1.Binding = Symbol.named("RoactBinding")
t1.Element = Symbol.named("RoactElement")
t1.HostChangeEvent = Symbol.named("RoactHostChangeEvent")
t1.HostEvent = Symbol.named("RoactHostEvent")
t1.StatefulComponentClass = Symbol.named("RoactStatefulComponentClass")
t1.StatefulComponentInstance = Symbol.named("RoactStatefulComponentInstance")
t1.VirtualNode = Symbol.named("RoactVirtualNode")
t1.VirtualTree = Symbol.named("RoactVirtualTree")

function t1.of(self)
    return if typeof(self) == "table" then self[proxy] else nil
end

getmetatable(proxy).__index = t1

local mt = getmetatable(proxy)

function mt.__tostring()
    return "RoactType"
end

strict(t1, "Type")

return proxy
