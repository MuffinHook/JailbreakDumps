local t1 = {}

t1.internalTypeChecks = false
t1.typeChecks = false
t1.elementTracing = false
t1.propValidation = false

local keys = {}

for key in pairs(t1) do
    table.insert(keys, key)
end

local Config = {}

function Config.new()
    local t2 = {}

    t2._currentConfig = setmetatable({}, {
        __index = function(_, key)
            local v1 = ("Invalid global configuration key %q. Valid configuration keys are: %s"):format(tostring(key), table.concat(keys, ", "))

            error(v1, 3)
        end
    })

    function t2.set(...)
        return Config.set(t2, ...)
    end

    function t2.get(...)
        return Config.get(t2, ...)
    end

    function t2.scoped(...)
        return Config.scoped(t2, ...)
    end

    t2.set(t1)

    return t2
end

function Config.set(p2, p3)
    for key, value in pairs(p3) do
        if t1[key] == nil then
            local v2 = ("Invalid global configuration key %q (type %s). Valid configuration keys are: %s"):format(
                tostring(key),
                typeof(key),
                table.concat(keys, ", ")
            )

            error(v2, 3)
        end

        if typeof(value) ~= "boolean" then
            local v3 = ("Invalid value %q (type %s) for global configuration key %q. Valid values are: true, false"):format(
                tostring(value),
                typeof(value),
                (tostring(key))
            )

            error(v3, 3)
        end

        p2._currentConfig[key] = value
    end
end

function Config.get(p4)
    return p4._currentConfig
end

function Config.scoped(p5, p6, p7)
    local t3 = {}

    for key, value in pairs(p5._currentConfig) do
        t3[key] = value
    end

    p5.set(p6)

    local ok, result = pcall(p7)

    p5.set(t3)
    assert(ok, result)
end

return Config
