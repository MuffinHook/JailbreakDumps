local insert = table.insert

local function table2Lua(p1)
    if p1 == nil then
        return "nil"
    end

    if typeof(p1) ~= "table" then
        warn("table2Lua: t must be a table, currently of type: " .. typeof(p1))

        return
    end

    local t1 = {}

    local function f(p2, p3, p4)
        local v1: string = ("\t"):rep(p3)

        if p4 then
            if typeof(p4) == "string" and not p4:find("\"") and not p4:find("'") and p4:sub(1, 1):match("[%w_]") then
                insert(t1, (("%s%s = {"):format(v1, p4)))
            else
                insert(t1, (("%s[%q] = {"):format(v1, p4)))
            end
        else
            insert(t1, (("%s{"):format(v1)))
        end

        local t2 = {}

        for key, value in p2 do
            table.insert(t2, {
                k = key,
                v = value
            })
        end

        table.sort(t2, function(a, b)
            return a.k < b.k
        end)

        for _, value in t2 do
            local k = value.k
            local v = value.v

            if type(v) == "table" then
                f(v, p3 + 1, k)
            else
                local v2 = if typeof(v) == "Vector3" then ("Vector3.new(%s)"):format((tostring(v)))
                    elseif typeof(v) == "string" then ("%q"):format(v)
                    elseif typeof(v) == "Instance" then ("[%s]"):format(v:GetFullName())
                    else tostring(v)

                if typeof(k) == "string" and not k:find("\"") and not k:find("'") and k:sub(1, 1):match("[%w_]") then
                    insert(t1, (("\t%s%s = %s,"):format(v1, k, v2)))
                else
                    insert(t1, (("\t%s[%q] = %s"):format(v1, k, v2)))
                end
            end
        end

        insert(t1, (("%s},"):format(v1)))
    end

    f(p1, 0)
    table.remove(t1)
    insert(t1, "}")

    return table.concat(t1, "\n")
end

return table2Lua
