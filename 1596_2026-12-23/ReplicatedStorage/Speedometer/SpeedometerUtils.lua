local SpeedometerUtils = {}

function SpeedometerUtils.studsToKm(p1)
    return p1 / 3 / 1000
end

function SpeedometerUtils.kmToStuds(p2)
    return p2 * 3 * 1000
end

function SpeedometerUtils.studsToMi(p3)
    return SpeedometerUtils.studsToKm(p3) * 0.621371
end

function SpeedometerUtils.miToStuds(p4)
    return SpeedometerUtils.kmToStuds(p4 / 0.621371)
end

function SpeedometerUtils.miToKm(p5)
    return p5 / 0.621371
end

function SpeedometerUtils.kmToMi(p6)
    return p6 * 0.621371
end

function SpeedometerUtils.sToH(p7)
    return p7 * 60 * 60
end

return SpeedometerUtils
