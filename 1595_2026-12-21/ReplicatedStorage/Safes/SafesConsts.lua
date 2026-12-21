local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local EnumRarity = require(ReplicatedStorage.RewardSpinner.EnumRarity)
local PlayerDataConsts = require(ReplicatedStorage.PlayerData.PlayerDataConsts)
local typeEnum = Enumer({ "Tier1v1", "Tier2v1", "Tier3v1", "Tier4v1", "Tier5v1" })
local SafesConsts = {
    SAFE_OPEN_DURATION = 2.5,
    FIREWORK_FX_REMOTE_NAME = "SafeFireworksFx",
    SAFE_PURCHASE_REMOTE_NAME = "SafePurchaseRemote",
    SAFE_OPEN_REMOTE_NAME = "SafeOpenRemote",
    UPDATE_SAFES_INVENTORY_REMOTE_NAME = "SafeUpdateInventoryRemote",
    SPINNER_TOTAL_NUM_CARDS = 30,
    MIN_CASH_REPLACEMENT_VALUE_MULTIPLIER = 0.4,
    CASH_REPLACEMENT_MULTIPLIER_DESIRED_MEAN = 0.5,
    MAX_POSSIBLE_CASH_REPLACEMENT = 1000000,
    SAFE_REWARD_SPINNER_TOPIC = "SafeOpen",
    PITY_REWARD_MULTIPLIER = 1.25,
    TYPE_ENUM = typeEnum,
    NEW_PLAYER_SAFE_REWARDS = { typeEnum.Tier1v1, typeEnum.Tier1v1, typeEnum.Tier2v1 }
}

SafesConsts.SPINNER_STOP_INDEX = SafesConsts.SPINNER_TOTAL_NUM_CARDS - 4
SafesConsts.SAFE_DATA = {
    [typeEnum.Tier1v1] = {
        Title = "Common",
        OnSale = true,
        Price = 5000,
        ImageId = 10313418867,
        PrimaryColor = Color3.fromRGB(211, 221, 240),
        RarityProbabilities = {
            [EnumRarity.Common] = 62,
            [EnumRarity.Rare] = 30,
            [EnumRarity.UltraRare] = 5,
            [EnumRarity.Epic] = 3,
            [EnumRarity.Legendary] = 0
        },
        RewardData = {
            {
                Type = "UniqueItem",
                Make = "Expeditioner",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Texture",
                ItemName = "Prehistoric",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireMesh",
                ItemName = "Safari",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireMesh",
                ItemName = "Vertebrate",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Moycc",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Beating Heart",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Ptero Aero",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Wildflower",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Mammoth Bed",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                Make = "TheBoulder",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            }
        }
    },
    [typeEnum.Tier2v1] = {
        Title = "Rare",
        OnSale = true,
        Price = 16000,
        ImageId = 10313419548,
        PrimaryColor = Color3.fromRGB(152, 234, 78),
        RarityProbabilities = {
            [EnumRarity.Common] = 60,
            [EnumRarity.Rare] = 25,
            [EnumRarity.UltraRare] = 10,
            [EnumRarity.Epic] = 5,
            [EnumRarity.Legendary] = 0
        },
        RewardData = {
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Spike",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                Make = "Laviolette",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Sloopwreck Bed",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Captain Chandelier",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Captain Table",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "TreasureIsland",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Settima",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "147",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Dual WingBeat",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Parrot",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            }
        }
    },
    [typeEnum.Tier3v1] = {
        Title = "Ultra Rare",
        OnSale = true,
        Price = 37500,
        ImageId = 10313420284,
        PrimaryColor = Color3.fromRGB(0, 127, 255),
        RarityProbabilities = {
            [EnumRarity.Common] = 43,
            [EnumRarity.Rare] = 25,
            [EnumRarity.UltraRare] = 20,
            [EnumRarity.Epic] = 10,
            [EnumRarity.Legendary] = 2
        },
        RewardData = {
            {
                Type = "UniqueItem",
                Make = "Hammerhead",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireSticker",
                ItemName = "Jade Glow",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Wanted Hologram Signage",
                RarityId = EnumRarity.Common,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Hologram Donut Vendor",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Voltline",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Hex-Bond",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Corp CR1",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Bleeding Edge",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Armorpunk",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                Make = "WYNDR",
                RarityId = EnumRarity.Legendary,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            }
        }
    },
    [typeEnum.Tier4v1] = {
        Title = "Epic",
        OnSale = true,
        Price = 75000,
        ImageId = 10313420675,
        PrimaryColor = Color3.fromRGB(254, 38, 41),
        RarityProbabilities = {
            [EnumRarity.Common] = 0,
            [EnumRarity.Rare] = 41,
            [EnumRarity.UltraRare] = 30,
            [EnumRarity.Epic] = 25,
            [EnumRarity.Legendary] = 4
        },
        RewardData = {
            {
                Type = "UniqueItem",
                Make = "Venom",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "HoldE",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireMesh",
                ItemName = "Studded",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Drift",
                ItemName = "Subspace",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Animated Obby",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Delivery",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                Make = "PizzaDelivery",
                RarityId = EnumRarity.Legendary,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Classic Jet",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Spawn",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireSticker",
                ItemName = "SFOTH",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            }
        }
    },
    [typeEnum.Tier5v1] = {
        Title = "Legendary",
        OnSale = true,
        Price = 100000,
        ImageId = 10313423265,
        PrimaryColor = Color3.fromRGB(144, 85, 254),
        RarityProbabilities = {
            [EnumRarity.Common] = 0,
            [EnumRarity.Rare] = 40,
            [EnumRarity.UltraRare] = 30,
            [EnumRarity.Epic] = 28,
            [EnumRarity.Legendary] = 2
        },
        RewardData = {
            {
                Type = "UniqueItem",
                Make = "Bluebird",
                RarityId = EnumRarity.Legendary,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                Make = "Manta",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "Aeroblob",
                RarityId = EnumRarity.Rare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Rim",
                ItemName = "MonsterVoid",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "SuperAttack",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Drift",
                ItemName = "Rainboom",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Spoiler",
                ItemName = "Cassette",
                RarityId = EnumRarity.Epic,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                ItemName = "Crazy Driver",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.HOME_ITEM_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "TireMesh",
                ItemName = "ClosedCircuit",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            },
            {
                Type = "UniqueItem",
                CategoryName = "Texture",
                ItemName = "Electronic",
                RarityId = EnumRarity.UltraRare,
                ItemType = PlayerDataConsts.VEHICLE_CUSTOMIZATION_ITEM_TYPE
            }
        }
    }
}

for _, value in SafesConsts.SAFE_DATA do
    local t1 = {}

    for _, v1 in value.RewardData do
        if not t1[v1.RarityId] then
            t1[v1.RarityId] = 0
        end

        t1[v1.RarityId] += 1
    end

    local t2 = {}
    local n1 = 0

    for v2, rarityProbability in value.RarityProbabilities do
        assert(rarityProbability >= 0 and rarityProbability <= 100, "Invalid rarity probability")

        if rarityProbability ~= 0 and not t1[v2] then
            error("No items of rarity exist: " .. v2)
        end

        if t1[v2] and rarityProbability == 0 then
            warn("Items of rarity " .. v2 .. " exist but that rarity has 0 probability")
        end

        if t1[v2] then
            t2[v2] = rarityProbability / t1[v2]
            n1 += rarityProbability
        end
    end

    if math.abs(n1 - 100) > 0.0001 then
        error("Invalid total rarity probabilities: " .. n1 .. ", safeName: " .. value.Title)
    end

    for _, v3 in value.RewardData do
        local absoluteProbability = t2[v3.RarityId]
        local RarityId = v3.RarityId

        if not absoluteProbability then
            error("No probability for rarity: " .. RarityId)
        elseif absoluteProbability == 0 then
            warn("Rarity has 0 probability but a reward with given rarity exists: " .. RarityId)
        end

        v3.AbsoluteProbability = absoluteProbability
    end
end

for _, enumItem in typeEnum:GetEnumItems() do
    assert(SafesConsts.SAFE_DATA[typeEnum[enumItem]], "No safe data for safe " .. enumItem)
end

return TableUtils.requireValidIndexAndFreeze(SafesConsts)
