local ReplicatedStorage = game:GetService("ReplicatedStorage")
local categories = {
    require(ReplicatedStorage.Sale.SaleConsts).CATEGORY_NAME,
    "Texture",
    "SecondTexture",
    "BodyColor",
    "SecondBodyColor",
    "Bodykit",
    "BodykitColor",
    "Engine",
    "Glow",
    "Horn",
    "Rim",
    "WheelColor",
    "Drift",
    "TireSticker",
    "TireMesh",
    "SuspensionHeight",
    "Brakes",
    "WindowColor",
    "WindowTint",
    "InteriorMainColor",
    "InteriorDetailColor",
    "SeatColor",
    "Spoiler",
    "SpoilerColor",
    "HeadlightsColor",
    "LicensePlate"
}
local mapCategoryToFunc = {}

mapCategoryToFunc.Texture = require(script.Parent.Category.Texture)
mapCategoryToFunc.SecondTexture = require(script.Parent.Category.SecondTexture)
mapCategoryToFunc.BodyColor = require(script.Parent.Category.BodyColor)
mapCategoryToFunc.SecondBodyColor = require(script.Parent.Category.SecondBodyColor)
mapCategoryToFunc.Engine = require(script.Parent.Category.Engine)
mapCategoryToFunc.Glow = require(script.Parent.Category.Glow)
mapCategoryToFunc.Horn = require(script.Parent.Category.Horn)
mapCategoryToFunc.Rim = require(script.Parent.Category.Rim)
mapCategoryToFunc.WheelColor = require(script.Parent.Category.WheelColor)
mapCategoryToFunc.Drift = require(script.Parent.Category.Drift)
mapCategoryToFunc.TireSticker = require(script.Parent.Category.TireSticker)
mapCategoryToFunc.TireMesh = require(script.Parent.Category.TireMesh)
mapCategoryToFunc.SuspensionHeight = require(script.Parent.Category.SuspensionHeight)
mapCategoryToFunc.Brakes = require(script.Parent.Category.Brakes)
mapCategoryToFunc.WindowColor = require(script.Parent.Category.WindowColor)
mapCategoryToFunc.WindowTint = require(script.Parent.Category.WindowTint)
mapCategoryToFunc.InteriorMainColor = require(script.Parent.Category.InteriorMainColor)
mapCategoryToFunc.InteriorDetailColor = require(script.Parent.Category.InteriorDetailColor)
mapCategoryToFunc.SeatColor = require(script.Parent.Category.SeatColor)
mapCategoryToFunc.Spoiler = require(script.Parent.Category.Spoiler)
mapCategoryToFunc.SpoilerColor = require(script.Parent.Category.SpoilerColor)
mapCategoryToFunc.Bodykit = require(script.Parent.Category.Bodykit)
mapCategoryToFunc.BodykitColor = require(script.Parent.Category.BodykitColor)
mapCategoryToFunc.HeadlightsColor = require(script.Parent.Category.HeadlightsColor)
mapCategoryToFunc.LicensePlate = require(script.Parent.Category.LicensePlate)

return {
    GetCategoriesByModel = function(p1)
        local categories2 = {}

        for _, category in categories do
            local func = mapCategoryToFunc[category]

            if not func or func(p1) then
                table.insert(categories2, category)
            end
        end

        return categories2
    end,
    CATEGORIES = categories,
    MAP_CATEGORY_TO_FUNC = mapCategoryToFunc
}
