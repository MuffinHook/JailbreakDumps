local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")
local ItemUtils = require(ReplicatedStorage.App.ItemUtils)
local VehicleData = require(ReplicatedStorage.Game.Garage.VehicleData)
local Util = require(ReplicatedStorage.CmdrClient.Shared.Util)
local t1 = {}
local t2 = {}
local t3 = {}

for _, value in VehicleData do
    local Make = value.Make
    local vehicleItemTable = ItemUtils.createVehicleItemTable(Make)
    local translatedTitle = ItemUtils.getTranslatedTitleFromItemTable(vehicleItemTable, true)

    if not translatedTitle or translatedTitle == "Vehicle." .. Make then
        translatedTitle = Make
    end

    t1[Make] = translatedTitle
    t2[translatedTitle] = Make
    t2[Make] = Make
    table.insert(t3, translatedTitle)

    if translatedTitle ~= Make then
        table.insert(t3, Make)
    end
end

local FuzzyFinder = Util.MakeFuzzyFinder(t3)
local t4 = {
    Transform = function(p1)
        return FuzzyFinder(p1)
    end,
    Validate = function(p2)
        return #p2 > 0, "No valid vehicle makes with that name could be found."
    end,
    Autocomplete = function(p3)
        local seen = {}
        local t5 = {}

        for _, value in p3 do
            local v1 = t2[value]
            local v2 = v1 and t1[v1] or value

            if not seen[v2] then
                seen[v2] = true
                table.insert(t5, v2)
            end
        end

        return t5
    end,
    Parse = function(p4)
        return t2[p4[1]] or p4[1]
    end
}

return function(registry)
    registry:RegisterType("vehicleMake", t4)
    registry:RegisterType("vehicleMakes", Util.MakeListableType(t4))
end
