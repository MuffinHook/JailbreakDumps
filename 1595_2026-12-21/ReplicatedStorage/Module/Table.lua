local function TableDeepCopy(p1)
    if type(p1) ~= "table" then
        return p1
    end

    local t1 = {}

    for key, value in next, p1 do
        t1[TableDeepCopy(key)] = TableDeepCopy(value)
    end

    setmetatable(t1, TableDeepCopy((getmetatable(p1))))

    return t1
end

return {
    DeepCopy = TableDeepCopy,
    Concat = function(p2, list)
        for i = 1, #list do
            p2[#p2 + 1] = list[i]
        end

        return p2
    end
}
