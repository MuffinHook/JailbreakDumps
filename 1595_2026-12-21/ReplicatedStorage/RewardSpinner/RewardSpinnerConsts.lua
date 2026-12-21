local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local EnumRarity = require(script.Parent.EnumRarity)
local rarities = {
    {
        name = "Common",
        id = EnumRarity.Common,
        color = Color3.fromRGB(211, 221, 240)
    },
    {
        name = "Rare",
        id = EnumRarity.Rare,
        color = Color3.fromRGB(152, 234, 78)
    },
    {
        name = "Ultra Rare",
        id = EnumRarity.UltraRare,
        color = Color3.fromRGB(0, 127, 255)
    },
    {
        name = "Epic",
        id = EnumRarity.Epic,
        color = Color3.fromRGB(254, 38, 41)
    },
    {
        name = "Legendary",
        id = EnumRarity.Legendary,
        color = Color3.fromRGB(144, 85, 254)
    }
}
local rarityIdToRarity = {}

for index, rarity in rarities do
    rarity.index = index
    rarityIdToRarity[rarity.id] = rarity
end

return TableUtils.requireValidIndexAndFreeze({
    COLLECT_REWARD_REMOTE_NAME = "RewardSpinnerCollectReward",
    SPIN_REMOTE_NAME = "RewardSpinnerSpin",
    RARITIES = rarities,
    RARITY_ID_TO_RARITY = rarityIdToRarity
})
