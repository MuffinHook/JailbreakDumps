local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rodux = require(ReplicatedStorage.Rodux)
require(ReplicatedStorage.Garage.GarageConsts)

local function setCategoryEquipped(p1, p2)
    assert(p2.category ~= nil, "missing category")
    assert(p2.name ~= nil, "missing name")

    local t1 = {}

    for key, value in pairs(p1) do
        t1[key] = value
    end

    t1[p2.category] = p2.name

    return t1
end

return Rodux.createReducer({}, {
    setCategoryEquipped = setCategoryEquipped,
    setCategoryItemOwned = setCategoryEquipped,
    setEquippedRaw = function(_, action)
        assert(action.equipped, "missing equipped")

        return action.equipped
    end
})
