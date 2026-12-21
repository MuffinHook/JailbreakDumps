local ReplicatedStorage = game:GetService("ReplicatedStorage")
local String = require(ReplicatedStorage.Std.String)
local RewardSpinnerConsts = require(ReplicatedStorage.RewardSpinner.RewardSpinnerConsts)
local TradeReducerUtils = require(ReplicatedStorage.Trade.TradeReducerUtils)

return function(p1)
    local t1 = {}

    if p1.RarityId then
        local v1 = RewardSpinnerConsts.RARITY_ID_TO_RARITY[p1.RarityId]

        if not v1 then
            error("Invalid item rarity: " .. tostring(p1.RarityId))
        end

        t1.rarityIndex = v1.index

        local index = #RewardSpinnerConsts.RARITIES

        t1.rarityTitle = v1.name
        t1.bubbleColor = v1.color

        if v1.index == index then
            t1.backGlowEnabled = true
        elseif v1.index >= index - 2 then
            t1.frontGlowEnabled = true
        end
    end

    if p1.ImageId then
        t1.image = "rbxassetid://" .. tostring(p1.ImageId)
    end

    if p1.AbsoluteProbability ~= nil then
        t1.pct = math.round(p1.AbsoluteProbability * 100) / 100
    end

    if p1.Type == "Cash" then
        t1.typeTitle = "Cash"
        t1.title = (if p1.Amount > 0 then "+" else "") .. "$" .. String.comma(p1.Amount)

        return t1
    end

    if p1.Type == "Nitro" then
        t1.typeTitle = "Nitro"
        t1.title = (if p1.Amount > 0 then "+" else "") .. String.comma(p1.Amount)

        return t1
    end

    if p1.Type == "HyperChrome" then
        t1.typeTitle = "Color"
        t1.title = "HyperChrome!"
        t1.subTitle = "Level " .. tostring(p1.Level)
    elseif p1.Type == "UniqueItem" then
        local itemProps = TradeReducerUtils.buildItemProps(p1)

        if not itemProps then
            print(p1)
            error("No item props found for rewardData ^")
        end

        t1.title = itemProps.title
        t1.typeTitle = itemProps.categoryTitle
        t1.getInst = itemProps.getInst
        t1.getInstCompare = itemProps.getInstCompare
        t1.updateCamera = itemProps.updateCamera
        t1.image = itemProps.image
    end

    return t1
end
