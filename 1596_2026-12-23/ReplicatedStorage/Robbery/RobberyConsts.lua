local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Enumer = require(ReplicatedStorage.Std.Enumer)
local t1 = {
    {
        key = "BANK",
        name = "Bank",
        markerName = "Bank",
        imageId = 136495546278020
    },
    {
        key = "JEWELRY",
        name = "Jewelry Store",
        markerName = "Jewelry",
        imageId = 118335970965314,
        frameData = {
            topImageId = 110457092688550,
            cashImageId = 80371007738496,
            color = Color3.fromRGB(133, 211, 241)
        }
    },
    {
        key = "MUSEUM",
        name = "Museum",
        markerName = "Museum",
        imageId = 77293148186745,
        frameData = {
            topImageId = 96419584292722,
            cashImageId = 126600430568145,
            color = Color3.fromRGB(228, 198, 131)
        }
    },
    {
        key = "POWER_PLANT",
        name = "Power Plant",
        markerName = "PowerPlant",
        imageId = 105699516772445
    },
    {
        key = "TRAIN_PASSENGER",
        name = "Passenger Train",
        markerName = "TrainPassenger",
        imageId = 83454536293678
    },
    {
        key = "TRAIN_CARGO",
        name = "Cargo Train",
        markerName = "TrainCargo",
        imageId = 76283666439593
    },
    {
        key = "CARGO_SHIP",
        name = "Cargo Ship",
        markerName = "CargoShip",
        imageId = 136506927209354
    },
    {
        key = "CARGO_PLANE",
        name = "Cargo Plane",
        markerName = "CargoPlane",
        imageId = 123283496361865
    },
    {
        key = "STORE_GAS",
        name = "Gas Station",
        markerName = "Gas",
        imageId = 86590402249605
    },
    {
        key = "STORE_DONUT",
        name = "Donut Store",
        markerName = "Donut",
        imageId = 111833711680255
    },
    {
        key = "STORE_GROCERY",
        name = "Grocery Store",
        markerName = "Grocery",
        imageId = 77408784380564
    },
    {
        key = "MONEY_TRUCK",
        name = "Money Truck",
        markerName = "MoneyTruck",
        imageId = 124857469875945,
        frameData = {
            alternativeText = "BANK TRUCK"
        }
    },
    {
        key = "HOME_VAULT",
        name = "Home Vault",
        markerName = "HomeVault",
        imageId = 13279595483
    },
    {
        key = "TOMB",
        name = "Tomb",
        markerName = "Tomb",
        imageId = 75075993183300,
        frameData = {
            topImageId = 110255279458511,
            cashImageId = 97842711725911,
            color = Color3.fromRGB(200, 129, 118)
        }
    },
    {
        key = "CROWN_JEWEL",
        name = "Crown Jewel",
        markerName = "Casino",
        imageId = 90511395098994,
        frameData = {
            topImageId = 119472027123966,
            cashImageId = 100707132869946,
            color = Color3.fromRGB(222, 108, 225)
        }
    },
    {
        key = "MANSION",
        name = "Mansion",
        markerName = "Mansion",
        imageId = 89104385607146
    },
    {
        key = "OIL_RIG",
        name = "Oil Rig",
        markerName = "OilRig",
        imageId = 93493475540803,
        frameData = {
            topImageId = 91153157851473,
            cashImageId = 81160299342495,
            color = Color3.fromRGB(121, 118, 196)
        }
    },
    {
        key = "DEALERSHIP",
        name = "Dealership",
        markerName = "Dealership",
        imageId = 112131527520971
    }
}
local listRobbery = {}

for _, value in ipairs(t1) do
    assert(value.key ~= nil)
    assert(value.name ~= nil)
    table.insert(listRobbery, value.key)
end

local prettyName = {}
local dataRobbery = {}
local enumRobbery = Enumer(listRobbery)

for _, value in ipairs(t1) do
    prettyName[enumRobbery[value.key]] = value.name
    dataRobbery[enumRobbery[value.key]] = value
end

return TableUtils.requireValidIndexAndFreeze({
    FOLDER_NAME = "RobberyFolder",
    STATUS_ATTR_NAME = "RobberyStatus",
    DISABLE_AUTO_OPEN_ATTR_NAME = "RobberyDisableAutoOpen",
    ROUND_MIN_DURATION = 180,
    ROUND_MAX_DURATION = 420,
    ROBBERY_STARTED_ROUND_PROTECTION_DURATION = 240,
    IN_BETWEEN_ROUND_DURATION = 20,
    NON_BOSS_DELAY = 5,
    OPEN_DELAY = 30,
    KEYCARD_DROP_CHANCE = 0.6,
    CRIME_KEYCARD_DROP_CHANCE = 0.33,
    ROBBERY_STATE_FOLDER_NAME = "RobberyState",
    DATA_ROBBERY = dataRobbery,
    LIST_ROBBERY = listRobbery,
    ENUM_ROBBERY = enumRobbery,
    PRETTY_NAME = prettyName,
    ENUM_STATUS = Enumer({ "OPENED", "STARTED", "CLOSED" }),
    IGNORE_STATUS = { enumRobbery.HOME_VAULT }
})
