local ProximitySoundBinder = require(script.Parent.ProximitySoundBinder)
local ProximitySoundSystem = {}

function ProximitySoundSystem.init()
    ProximitySoundBinder:Start()
end

return ProximitySoundSystem
