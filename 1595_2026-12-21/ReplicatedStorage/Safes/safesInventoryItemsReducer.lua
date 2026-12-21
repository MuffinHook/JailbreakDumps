local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rodux = require(ReplicatedStorage.Rodux)
local SAFE_DATA = require(ReplicatedStorage.Safes.SafesConsts).SAFE_DATA

return Rodux.createReducer({}, {
    setSafesInventoryItems = function(_, action)
        assert(action.itemsOwned ~= nil, "missing itemsOwned")

        local t1 = {}

        for key, value in action.itemsOwned do
            assert(value.Id, "missing Id")

            local TypeEnum = value.TypeEnum
            local safeTierData = SAFE_DATA[TypeEnum]

            assert(safeTierData ~= nil, "missing safeTierData")
            table.insert(t1, {
                name = ("%s_%s"):format(TypeEnum, key),
                typeEnum = TypeEnum,
                imageId = safeTierData.ImageId,
                itemOwnedId = value.Id
            })
        end

        return t1
    end
})
