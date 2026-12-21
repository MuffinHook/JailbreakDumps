local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local GarageTranslationUtils = require(ReplicatedStorage.Garage.GarageTranslationUtils)
local Rodux = require(ReplicatedStorage.Rodux)
local VehicleConf = require(ReplicatedStorage.Game.Garage.VehicleConf)

return Rodux.createReducer({}, {
    setLocalVehiclePacket = function(_, action)
        assert(action.packet ~= nil, "missing Packet")

        local Categories = VehicleConf.GetCategoriesByModel(action.packet)

        return TableUtils.map(Categories, function(name)
            return {
                name = name,
                title = GarageTranslationUtils.getCategoryTitle(name)
            }
        end)
    end
})
