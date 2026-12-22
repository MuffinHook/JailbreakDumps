local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RadioStations = require(ReplicatedStorage.Radio.RadioStations)
local RadioRules = {}

RadioRules.PASS_TITLE = "Stereo"

function RadioRules.canUseStation(p1, p2)
    local v1 = RadioStations.BY_ID[p2]

    if not v1 then
        return false
    end

    return p1 or not v1.requiresPass
end

function RadioRules.canPlayOnFoot(p3)
    return p3
end

function RadioRules.isHeardByOthers(_, _)
    return true
end

return RadioRules
