local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Localization = require(ReplicatedStorage.Module.Localization)
local TradeTranslationUtils = {}

function TradeTranslationUtils.getCategoryTitle(p1)
    return Localization:FormatByKey(("tradecategory.%s"):format(p1))
end

return TradeTranslationUtils
