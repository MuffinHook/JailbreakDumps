local TankBinder = require(script.Parent.TankBinder)
local TankService = {}

function TankService.init()
    TankBinder:Start()
end

function TankService.vehicleEnter(_)
end

function TankService.vehicleLeave(_)
end

return TankService
