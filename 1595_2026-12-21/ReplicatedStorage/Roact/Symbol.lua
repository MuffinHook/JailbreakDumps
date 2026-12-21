local Symbol = {}

function Symbol.named(symbols)
    assert(type(symbols) == "string", "Symbols must be created using a string name!")

    local proxy = newproxy(true)
    local v1 = ("Symbol(%s)"):format(symbols)
    local mt = getmetatable(proxy)

    function mt.__tostring()
        return v1
    end

    return proxy
end

return Symbol
