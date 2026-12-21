local t1 = {}
local t2 = {}

for i = 65, 90 do
    table.insert(t1, i)
end

for i2 = 97, 122 do
    table.insert(t1, i2)
end

table.insert(t1, 48)
table.insert(t1, 49)
table.insert(t1, 50)
table.insert(t1, 51)
table.insert(t1, 52)
table.insert(t1, 53)
table.insert(t1, 54)
table.insert(t1, 55)
table.insert(t1, 56)
table.insert(t1, 57)
table.insert(t1, 43)
table.insert(t1, 47)

for i3, value in ipairs(t1) do
    t2[value] = i3
end

local Base64 = {}
local rshift = bit32.rshift
local lshift = bit32.lshift
local band = bit32.band

function Base64.Encode(list)
    local t3 = {}
    local n1 = 0

    for i = 1, #list, 3 do
        local v1, v6, v7 = string.byte(list, i, i + 2)
        local v2 = rshift(v1, 2)
        local v3 = lshift(band(v1, 3), 4) + rshift(v6 or 0, 4)
        local v4 = lshift(band(v6 or 0, 15), 2) + rshift(v7 or 0, 6)
        local v5 = band(v7 or 0, 63)

        n1 += 1
        t3[n1] = t1[v2 + 1]
        n1 += 1
        t3[n1] = t1[v3 + 1]
        n1 += 1
        t3[n1] = v6 and t1[v4 + 1] or 61
        n1 += 1
        t3[n1] = v7 and t1[v5 + 1] or 61
    end

    local t4 = {}
    local n2 = 0

    for i = 1, n1, 4096 do
        n2 += 1

        local v8 = i + 4096 - 1

        t4[n2] = string.char(table.unpack(t3, i, n1 < v8 and n1 or v8))
    end

    return table.concat(t4)
end

function Base64.Decode(list)
    local t5 = {}
    local n3 = 0

    for i = 1, #list, 4 do
        local v9, v17, v18, v19 = string.byte(list, i, i + 3)
        local v10 = t2[v9] - 1
        local v11 = t2[v17] - 1
        local v12 = (t2[v18] or 1) - 1
        local v13 = (t2[v19] or 1) - 1
        local v14 = lshift(v10, 2) + rshift(v11, 4)
        local v15 = lshift(band(v11, 15), 4) + rshift(v12, 2)
        local v16 = lshift(band(v12, 3), 6) + v13

        n3 += 1
        t5[n3] = v14

        if v18 ~= 61 then
            n3 += 1
            t5[n3] = v15
        end

        if v19 ~= 61 then
            n3 += 1
            t5[n3] = v16
        end
    end

    local t6 = {}
    local n4 = 0

    for i = 1, n3, 4096 do
        n4 += 1

        local v20 = i + 4096 - 1

        t6[n4] = string.char(table.unpack(t5, i, n3 < v20 and n3 or v20))
    end

    return table.concat(t6)
end

return Base64
