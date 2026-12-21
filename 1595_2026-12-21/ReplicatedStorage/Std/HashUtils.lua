local HashUtils = {}

function HashUtils.polynomialRollingHash(str)
    assert(typeof(str) == "string", "str must be string")

    local n1 = 0

    for i = 1, #str do
        local v1 = string.byte(str, i)

        n1 = (n1 * 31 + v1) % 1000000009
    end

    return n1
end

return HashUtils
