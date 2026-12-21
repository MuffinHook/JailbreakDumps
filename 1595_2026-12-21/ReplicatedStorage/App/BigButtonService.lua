local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local BigButtonService = {}

BigButtonService.triggerUpdate = Signal.new()
BigButtonService.active = {}

function BigButtonService.add(p1)
    table.insert(BigButtonService.active, p1)
    BigButtonService.triggerUpdate:Fire()

    return function()
        local index = table.find(BigButtonService.active, p1)

        table.remove(BigButtonService.active, index)
        BigButtonService.triggerUpdate:Fire()
    end
end

return BigButtonService
