local function deepEqual(p1, p2)
    if typeof(p1) ~= typeof(p2) then
        return false, (("{1} is of type %s, but {2} is of type %s"):format(typeof(p1), (typeof(p2))))
    end

    if typeof(p1) == "table" then
        local seen = {}

        for key, value in pairs(p1) do
            seen[key] = true

            local v1, v2 = deepEqual(value, p2[key])

            if not v1 and v2 then
                return false, (v2:gsub("{1}", ("{1}[%s]"):format((tostring(key)))):gsub(
                    "{2}",
                    ("{2}[%s]"):format((tostring(key)))
                ))
            end
        end

        for key, value in pairs(p2) do
            if not seen[key] then
                local v3, v4 = deepEqual(value, p1[key])

                if not v3 and v4 then
                    return false, (v4:gsub("{1}", ("{1}[%s]"):format((tostring(key)))):gsub(
                        "{2}",
                        ("{2}[%s]"):format((tostring(key)))
                    ))
                end
            end
        end

        return true, nil
    end

    if p1 == p2 then
        return true, nil
    end

    return false, "{1} ~= {2}"
end

local function assertDeepEqual(p3, p4)
    local v5, v6 = deepEqual(p3, p4)

    if not v5 and v6 then
        local v7 = ("Values were not deep-equal.\n%s"):format((v6:gsub("{1}", "first"):gsub("{2}", "second")))

        error(v7, 2)
    end
end

return assertDeepEqual
