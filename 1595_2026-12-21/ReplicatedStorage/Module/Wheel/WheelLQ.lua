local Wheel = require(script.Parent.Wheel)
local WheelLQ = {}

WheelLQ.__index = WheelLQ
setmetatable(WheelLQ, Wheel)

function WheelLQ.new(p1)
    return (Wheel.new(p1, true))
end

return WheelLQ
