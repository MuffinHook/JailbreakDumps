local ProximityCamShakeBinder = require(script.Parent.ProximityCamShakeBinder)
local ProximityCamShakeSystem = {}

function ProximityCamShakeSystem.init()
    ProximityCamShakeBinder:Start()
end

return ProximityCamShakeSystem
