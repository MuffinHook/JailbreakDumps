local _VendingMachine = require(script.Parent._VendingMachine)
local EnergyVendingMachine = {}

function EnergyVendingMachine.setup(p1)
    local vendingMachine = _VendingMachine.new(p1, "Energy Drink")

    p1._maid:GiveTask(vendingMachine)
    p1._vendingMachine = vendingMachine
end

return EnergyVendingMachine
