local createSignal = require(script.Parent.createSignal)
local Symbol = require(script.Parent.Symbol)
local Type = require(script.Parent.Type)
local v1 = require(script.Parent.GlobalConfig).get()
local BindingImpl = Symbol.named("BindingImpl")
local Binding = {}
local t1 = {
    __index = {
        getValue = function(p1)
            return Binding.getValue(p1)
        end,
        map = function(binding, p2)
            return Binding.map(binding, p2)
        end
    },
    __tostring = function(p3)
        return string.format("RoactBinding(%s)", (tostring(p3:getValue())))
    end
}

function Binding.update(p4, p5)
    return p4[BindingImpl].update(p5)
end

function Binding.subscribe(p6, p7)
    return p6[BindingImpl].subscribe(p7)
end

function Binding.getValue(p8)
    return p8[BindingImpl].getValue()
end

function Binding.create(value)
    local t2 = {
        value = value,
        changeSignal = createSignal()
    }

    function t2.subscribe(p9)
        return t2.changeSignal:subscribe(p9)
    end

    function t2.update(value)
        t2.value = value
        t2.changeSignal:fire(value)
    end

    function t2.getValue()
        return t2.value
    end

    return setmetatable({
        [Type] = Type.Binding,
        [BindingImpl] = t2
    }, t1), t2.update
end

function Binding.map(binding, p10)
    if v1.typeChecks then
        assert(Type.of(binding) == Type.Binding, "Expected arg #1 to be a binding")
        assert(typeof(p10) == "function", "Expected arg #1 to be a function")
    end

    local t3 = {}

    function t3.subscribe(callback)
        return Binding.subscribe(binding, function(p11)
            callback(p10(p11))
        end)
    end

    function t3.update(_)
        error("Bindings created by Binding:map(fn) cannot be updated directly", 2)
    end

    function t3.getValue()
        return p10(binding:getValue())
    end

    return (setmetatable({
        [Type] = Type.Binding,
        [BindingImpl] = t3
    }, t1))
end

function Binding.join(p13)
    if v1.typeChecks then
        assert(typeof(p13) == "table", "Expected arg #1 to be of type table")

        for key, value in pairs(p13) do
            if Type.of(value) ~= Type.Binding then
                local v2 = ("Expected arg #1 to contain only bindings, but key %q had a non-binding value"):format((tostring(key)))

                error(v2, 2)
            end
        end
    end

    local t4 = {}

    local function getValue()
        local t5 = {}

        for key, value in pairs(p13) do
            t5[key] = value:getValue()
        end

        return t5
    end

    function t4.subscribe(callback)
        local t6 = {}

        for key, value in pairs(p13) do
            t6[key] = Binding.subscribe(value, function(_)
                callback((getValue()))
            end)
        end

        return function()
            if t6 == nil then
                return
            end

            for _, value in pairs(t6) do
                value()
            end

            t6 = nil
        end
    end

    function t4.update(_)
        error("Bindings created by joinBindings(...) cannot be updated directly", 2)
    end

    function t4.getValue()
        return (getValue())
    end

    return (setmetatable({
        [Type] = Type.Binding,
        [BindingImpl] = t4
    }, t1))
end

return Binding
