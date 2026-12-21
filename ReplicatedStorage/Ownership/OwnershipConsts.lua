local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local OwnershipConsts = {
    COLOR_CATEGORY_TYPES = {
        WheelColor = true,
        BodyColor = true,
        SecondBodyColor = true,
        WindowColor = true,
        HeadlightsColor = true,
        SpoilerColor = true,
        BodykitColor = true,
        Glow = true,
        InteriorMainColor = true,
        InteriorDetailColor = true,
        SeatColor = true
    },
    TEXTURE_CATEGORY_TYPES = {
        SecondTexture = true
    },
    VEHICLE_CUSTOMIZATION_CATEGORY_NAMES = {
        "Texture",
        "Engine",
        "Rim",
        "SuspensionHeight",
        "Brakes",
        "Spoiler",
        "Bodykit",
        "TireSticker",
        "TireMesh",
        "WindowTint",
        "Horn",
        "Color",
        "Drift"
    },
    VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET = {}
}

for _, value in ipairs(OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAMES) do
    OwnershipConsts.VEHICLE_CUSTOMIZATION_CATEGORY_NAME_SET[value] = true
end

return TableUtils.requireValidIndexAndFreeze(OwnershipConsts)
