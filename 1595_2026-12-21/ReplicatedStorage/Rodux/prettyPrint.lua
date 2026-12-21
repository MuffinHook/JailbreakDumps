local function prettyPrint(p1, p2)
    p2 = p2 or 0

    local t1 = {}

    if typeof(p1) == "table" then
        table.insert(t1, "{\n")

        for key, value in pairs(p1) do
            table.insert(t1, ("    "):rep(p2 + 1))
            table.insert(t1, (tostring(key)))
            table.insert(t1, " = ")
            table.insert(t1, prettyPrint(value, p2 + 1))
            table.insert(t1, "\n")
        end

        table.insert(t1, ("    "):rep(p2))
        table.insert(t1, "}")
    elseif typeof(p1) == "string" then
        table.insert(t1, string.format("%q", p1))
        table.insert(t1, " (string)")
    else
        table.insert(t1, (tostring(p1)))
        table.insert(t1, " (")
        table.insert(t1, (typeof(p1)))
        table.insert(t1, ")")
    end

    return table.concat(t1, "")
end

return prettyPrint
