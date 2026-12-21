local Util = require(script.Parent.Parent.Shared.Util)
local t1 = {
    Years = 31556926,
    Months = 2629744,
    Weeks = 604800,
    Days = 86400,
    Hours = 3600,
    Minutes = 60,
    Seconds = 1
}
local keys = {}

for key, _ in pairs(t1) do
    table.insert(keys, key)
end

local FuzzyFinder = Util.MakeFuzzyFinder(keys)

local function stringToSecondDuration(str)
    if str == nil or str == "" then
        return nil
    end

    local num = tonumber(str)

    if num and num == 0 then
        return 0, 0, true
    end

    local v1 = str:gsub("-?%d+%a+", ""):match("-?%d+")

    if v1 then
        return nil, tonumber(v1), true
    end

    local v2, v3

    for match in str:gmatch("-?%d+%a+") do
        local v4, v6 = match:match("(-?%d+)(%a+)")

        v3 = v4

        local v5 = FuzzyFinder(v6, false, true)

        if #v5 == 0 then
            return nil, (tonumber(v3))
        end

        if v2 == nil then
            v2 = 0
        end

        v2 += (if v6:lower() == "m" then 60 else t1[v5[1]]) * tonumber(v3)
    end

    if v2 == nil then
        return nil
    end

    return v2, (tonumber(v3))
end

local function mapUnits(p1, p2, p3, p4)
    p4 = p4 or 1

    local t3 = {}

    for key, value in pairs(p1) do
        if p3 == 1 then
            t3[key] = p2 .. value:sub(p4, #value - 1)
        else
            t3[key] = p2 .. value:sub(p4)
        end
    end

    return t3
end

local t2 = {
    Transform = function(str)
        return str, stringToSecondDuration(str)
    end,
    Validate = function(_, p6)
        return p6 ~= nil
    end,
    Autocomplete = function(p7, p8, p9, p10, p11)
        local t4 = {}

        if p10 or p11 then
            local v7 = p10 == true and FuzzyFinder("", false, true) or p11

            if p10 == true then
                return (mapUnits(v7, p7, p9))
            end

            return (mapUnits(v7, p7, p7:match("^.*(%a+)$"):len() + 1))
        end

        if p8 ~= nil then
            local v8 = p7:match("^.*-?%d+(%a+)%s?$")

            t4 = mapUnits(FuzzyFinder(v8, false, true), p7, p9, #v8 + 1)
            table.sort(t4)
        end

        return t4
    end,
    Parse = function(_, p13)
        return p13
    end
}

return function(registry)
    registry:RegisterType("duration", t2)
    registry:RegisterType("durations", Util.MakeListableType(t2))
end
