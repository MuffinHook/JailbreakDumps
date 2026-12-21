local EnglishUtils = {}

function EnglishUtils.getAOrAn(p1)
    if ({
        a = true,
        e = true,
        i = true,
        o = true,
        u = true
    })[p1:sub(1, 1):lower()] then
        return "an"
    end

    return "a"
end

return EnglishUtils
