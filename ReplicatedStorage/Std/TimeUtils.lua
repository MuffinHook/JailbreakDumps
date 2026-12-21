local TimeUtils = {}

function TimeUtils.isDST()
    local month = os.date("*t").month
    local day = os.date("*t").day
    local t1 = {
        month = 3,
        day = 1,
        hour = 0,
        year = os.date("*t").year
    }
    local v1 = (8 - os.time(t1) % 7) % 7 + 8
    local t2 = {
        month = 11,
        day = 1,
        hour = 0,
        year = os.date("*t").year
    }
    local v2 = (8 - os.time(t2) % 7) % 7 + 1

    if month > 3 and month < 11 or month == 3 and v1 <= day or month == 11 and day < v2 then
        return true
    end

    return false
end

function TimeUtils.getETUnix()
    return workspace:GetServerTimeNow() + (if TimeUtils.isDST() then -4 else -5) * 3600
end

function TimeUtils.getETDayString(etUnix: number?)
    assert(etUnix == nil or type(etUnix) == "number")
    etUnix = etUnix or TimeUtils.getETUnix()
    assert(etUnix)

    return DateTime.fromUnixTimestamp(etUnix):FormatUniversalTime("LLLL", "en-us")
end

function TimeUtils.getETNextDayUnix(etUnix: number?)
    assert(etUnix == nil or type(etUnix) == "number")
    etUnix = etUnix or TimeUtils.getETUnix()
    assert(etUnix)

    return (math.floor(etUnix / 86400) + 1) * 86400
end

function TimeUtils.getETWeekUnix(etUnix: number?)
    assert(etUnix == nil or type(etUnix) == "number")
    etUnix = etUnix or TimeUtils.getETUnix()
    assert(etUnix)

    return math.floor(math.floor(etUnix / 86400) / 7) * 86400 * 7 - 259200
end

function TimeUtils.getETNextWeekUnix()
    return TimeUtils.getETWeekUnix() + 604800
end

function TimeUtils.getSecondsTilNextETDay()
    return TimeUtils.getETNextDayUnix() - TimeUtils.getETUnix()
end

return TimeUtils
