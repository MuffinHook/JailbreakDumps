local TestPlan = require(script.Parent.TestPlan)
local TestPlanner = {}

function TestPlanner.createPlan(list, p1, p2)
    local testPlan = TestPlan.new(p1, p2)

    table.sort(list, function(a, b)
        return a.pathStringForSorting < b.pathStringForSorting
    end)

    for _, value in ipairs(list) do
        testPlan:addRoot(value.path, value.method)
    end

    return testPlan
end

return TestPlanner
