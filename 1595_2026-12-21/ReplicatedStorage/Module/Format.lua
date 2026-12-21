local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Localization = require(ReplicatedStorage.Module.Localization)
local Format = {}

function Format.Comma(p1)
    local v1, v2, v3 = string.match(p1, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

function Format.Currency(p2)
    assert(p2 ~= nil)
    p2 = math.floor(p2 + 0.5)

    return (if p2 >= 0 then "" else "-") .. Localization:FormatByKey("General.Cash", { Format.Comma((math.abs(p2))) })
end

local function compactSuffixFromTenths(p3, p4, p5)
    local v4 = math.floor(p3 / p4)
    local v5 = math.floor(v4 / 10)
    local v6 = v4 % 10

    if v6 == 0 then
        return ("%d%s"):format(v5, p5)
    end

    return ("%d.%d%s"):format(v5, v6, p5)
end

function Format.CurrencyCompact(p6)
    assert(p6 ~= nil)
    p6 = math.floor(p6 + 0.5)

    local v7 = if p6 >= 0 then "" else "-"
    local v8 = math.abs(p6)
    local v9

    if v8 < 1000 then
        v9 = Format.Comma(v8)
    elseif v8 < 1000000 then
        v9 = ("%dK"):format((math.floor(v8 / 1000)))
    elseif v8 < 1000000000 then
        local v10 = math.floor(v8 / 100000)
        local v11 = math.floor(v10 / 10)
        local v12 = v10 % 10

        v9 = if v12 == 0 then ("%d%s"):format(v11, "M") else ("%d.%d%s"):format(v11, v12, "M")
    else
        local v13 = math.floor(v8 / 100000000)
        local v14 = math.floor(v13 / 10)
        local v15 = v13 % 10

        v9 = if v15 == 0 then ("%d%s"):format(v14, "B") else ("%d.%d%s"):format(v14, v15, "B")
    end

    return v7 .. Localization:FormatByKey("General.Cash", { v9 })
end

function Format.MinSec(p7)
    local v16 = ""
    local v17 = math.floor(p7 / 60)
    local v18 = p7 % 60

    if v17 > 0 then
        v16 ..= ("%d minute"):format(v17)

        if v17 ~= 1 then
            v16 ..= "s"
        end
    end

    if v17 > 0 and v18 > 0 then
        v16 ..= " and "
    end

    if v18 > 0 then
        v16 ..= ("%d second"):format(v18)

        if v18 ~= 1 then
            v16 ..= "s"
        end
    end

    return v16
end

return Format
