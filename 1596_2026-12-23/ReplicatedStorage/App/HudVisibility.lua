local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local HudVisibility = {}

HudVisibility.changed = Signal.new()

local n1 = 0

function HudVisibility.isHidden()
    return n1 > 0
end

function HudVisibility.pushHide()
    n1 += 1

    if n1 == 1 then
        HudVisibility.changed:Fire(true)
    end

    local v1 = false

    return function()
        if v1 then
            return
        end

        v1 = true
        n1 -= 1

        if n1 == 0 then
            HudVisibility.changed:Fire(false)
        end
    end
end

return HudVisibility
