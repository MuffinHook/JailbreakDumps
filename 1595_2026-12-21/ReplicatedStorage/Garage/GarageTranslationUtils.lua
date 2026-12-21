local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Localization = require(ReplicatedStorage.Module.Localization)
local GarageTranslationUtils = {}

function GarageTranslationUtils.getCategoryTitle(p1)
    return Localization:FormatByKey(("GarageVehicle.Category%s"):format(p1))
end

return GarageTranslationUtils
