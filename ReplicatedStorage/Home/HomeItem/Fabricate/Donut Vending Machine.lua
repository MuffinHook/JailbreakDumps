local _VendingMachine = require(script.Parent._VendingMachine)
local DonutVendingMachine = {}

function DonutVendingMachine.setup(p1)
    local Donut = _VendingMachine.new(p1, "Donut")

    p1._maid:GiveTask(Donut)
    p1._vendingMachine = Donut
end

return DonutVendingMachine
