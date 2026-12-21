local DartDispenserBinder = require(script.Parent.DartDispenserBinder)
local DartDispenserSystem = {}

function DartDispenserSystem.init()
    DartDispenserBinder:Start()
end

return DartDispenserSystem
