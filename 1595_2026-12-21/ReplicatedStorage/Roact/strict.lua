local function strict(p1: table, p2: string?)
    local v1 = p2 or tostring(p1)

    return (setmetatable(p1, {
        __index = function(_, key)
            local v2 = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), v1)

            error(v2, 2)
        end,
        __newindex = function(_, key, _)
            local v3 = ("%q (%s) is not a valid member of %s"):format(tostring(key), typeof(key), v1)

            error(v3, 2)
        end
    }))
end

return strict
