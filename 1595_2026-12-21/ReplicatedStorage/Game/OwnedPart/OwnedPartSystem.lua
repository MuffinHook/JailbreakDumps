local OwnedPartBinder
local OwnedPartSystem = {}

function OwnedPartSystem.init()
    OwnedPartBinder = require(script.Parent.OwnedPartBinder)
    OwnedPartBinder:Start()
end

return OwnedPartSystem
