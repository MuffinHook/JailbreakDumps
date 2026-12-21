local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeasonConsts = require(ReplicatedStorage.Game.Season.SeasonConsts)
local AwardData = {}
local level = {}

AwardData.Level = level

local bonus = {}

AwardData.Bonus = bonus

local function gatherStoreData(p1, p2)
    for _, value in p2 do
        if value.Season and value.Season == SeasonConsts.SEASON_NUM then
            if not value.SeasonIconId then
                print(value)
                error(("Missing SeasonIconId for: %s:^"):format(p1))
            end

            assert(value.SeasonIconId > 0, "missing SeasonIconId value")

            local t1 = {
                type = p1,
                name = value.Name or value.Make,
                imageId = value.SeasonIconId
            }

            if value.Level then
                level[value.Level] = t1
            elseif value.TopPct then
                assert(#bonus == 0, "a bonus already exists")
                t1.scoreLte = value.TopPct / 100
                assert(t1.scoreLte > 0 and t1.scoreLte <= 1, "invalid TopPct")
                bonus[1] = t1
            else
                warn(value)
                error("Missing Level or TopPct")
            end
        end
    end
end

local function gatherModelData(p3, homeItem)
    for _, child in homeItem:GetChildren() do
        local Season = child:FindFirstChild("Season")
        local Level = child:FindFirstChild("Level")
        local TopPct = child:FindFirstChild("TopPct")
        local SeasonIconId = child:FindFirstChild("SeasonIconId")

        if Season and Season.Value == SeasonConsts.SEASON_NUM then
            if not SeasonIconId then
                error(("Missing SeasonIconId for %s:%s"):format(p3, child.Name))
            end

            assert(SeasonIconId.Value > 0, "missing SeasonIconId value")

            local t2 = {
                type = p3,
                name = child.Name,
                imageId = SeasonIconId.Value
            }

            if Level then
                level[Level.Value] = t2
            elseif TopPct then
                assert(#bonus == 0, "a bonus already exists")
                t2.scoreLte = TopPct.Value / 100
                assert(t2.scoreLte > 0 and t2.scoreLte <= 1, "invalid TopPct")
                bonus[1] = t2
            else
                error("Missing Level or TopPct")
            end
        end
    end
end

gatherStoreData("Spoiler", require(ReplicatedStorage.Game.Garage.StoreData.Spoiler).Items)
gatherStoreData("Rim", require(ReplicatedStorage.Game.Garage.StoreData.Rim).Items)
gatherStoreData("VehicleTexture", require(ReplicatedStorage.Game.Garage.StoreData.Texture).Items)
gatherStoreData("TireSticker", require(ReplicatedStorage.Game.Garage.StoreData.TireSticker).Items)
gatherStoreData("TireMesh", require(ReplicatedStorage.Game.Garage.StoreData.TireMesh).Items)
gatherStoreData("Vehicle", require(ReplicatedStorage.Game.Garage.VehicleData))
gatherStoreData("ItemSkin", require(ReplicatedStorage.Game.ItemSkin.ItemSkinList))
gatherStoreData("Horn", require(ReplicatedStorage.Game.Garage.StoreData.Horn).Items)
gatherStoreData("Color", require(ReplicatedStorage.Game.Garage.StoreData.Color).Items)
gatherStoreData("Drift", require(ReplicatedStorage.Game.Garage.StoreData.Drift).Items)
gatherModelData("HomeItem", ReplicatedStorage.Resource.HomeItem)

for i = 2, SeasonConsts.MAX_REWARD_LEVEL do
    if level[i] == nil then
        error("Missing reward for Level: " .. tostring(i))
    end
end

for i = 1, SeasonConsts.NUM_BONUS_AWARDS do
    if bonus[i] == nil then
        error("Missing reward for Bonus: " .. tostring(i))
    end
end

return AwardData
