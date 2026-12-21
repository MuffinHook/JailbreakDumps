local String = {}

function String.comma(p1: number)
    local v1, v2, v3 = string.match(tostring(p1), "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

function String.getSortableStringFromNumber(p2: number, p3: number)
    assert(p2 ~= nil)
    assert(p3 ~= nil)
    assert(p3 >= 0)

    return ("%0." .. tostring(p3) .. "d"):format(p2)
end

function String.base85UUID(count: number)
    local t1 = {}

    for _ = 1, count do
        local v4 = math.random(1, 85)

        table.insert(
            t1,
            (string.sub("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ.-:+=^!/*?&<>()[]{}@%$#", v4, v4))
        )
    end

    return table.concat(t1)
end

function String.getSuffixForNumber(number: number)
    local v5 = number % 100

    if v5 == 11 or v5 == 12 or v5 == 13 then
        return "th"
    end

    local v6 = number % 10

    if v6 == 1 then
        return "st"
    end

    if v6 == 2 then
        return "nd"
    end

    if v6 == 3 then
        return "rd"
    end

    return "th"
end

local function formatCount(p4: number)
    if p4 % 1 <= 0.001 then
        return (tostring((math.floor(p4))))
    end

    return ("%.1f"):format(p4)
end

function String.getShortHand(p5: number)
    local t2 = { "", "K", "M", "B", "T", "Q" }
    local n1 = 1

    while p5 >= 1000 and n1 < #t2 do
        p5 /= 1000
        n1 += 1
    end

    if n1 > 1 then
        return (if p5 % 1 <= 0.001 then tostring((math.floor(p5))) else ("%.1f"):format(p5)) .. t2[n1]
    end

    return tostring(p5)
end

function String.humanizeName(str: string)
    local v7 = str:gsub("(%l)(%u)", "%1 %2")

    return v7:sub(1, 1):upper() .. v7:sub(2)
end

return String
