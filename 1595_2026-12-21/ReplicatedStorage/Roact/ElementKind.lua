local Symbol = require(script.Parent.Symbol)
local strict = require(script.Parent.strict)
local Portal = require(script.Parent.Portal)
local proxy = newproxy(true)
local t1 = {
    Portal = Symbol.named("Portal"),
    Host = Symbol.named("Host"),
    Function = Symbol.named("Function"),
    Stateful = Symbol.named("Stateful"),
    Fragment = Symbol.named("Fragment"),
    of = function(p1)
        return if typeof(p1) == "table" then p1[proxy] else nil
    end
}
local t2 = {
    string = t1.Host,
    ["function"] = t1.Function,
    table = t1.Stateful
}

function t1.fromComponent(p2)
    if p2 == Portal then
        return proxy.Portal
    end

    return t2[typeof(p2)]
end

getmetatable(proxy).__index = t1
strict(t1, "ElementKind")

return proxy
