local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local requireValidIndexAndFreeze = TableUtils.requireValidIndexAndFreeze
local t1 = {}
local requireValidIndexAndFreeze2 = TableUtils.requireValidIndexAndFreeze
local t2 = {}

t2.MAIN_WORLD = {
    Default = 606849621,
    VoiceChat = 17190407811,
    Hang = 17190408132,
    Pro = 108098425719662
}
t2.TRADE_WORLD = {
    Default = 9780994092
}
t1.PROD = requireValidIndexAndFreeze2(t2)

local requireValidIndexAndFreeze3 = TableUtils.requireValidIndexAndFreeze
local t3 = {}

t3.MAIN_WORLD = {
    Default = 5141682374,
    VoiceChat = 17190473751,
    Hang = 17190314798,
    Pro = 90182288573226
}
t3.TRADE_WORLD = {
    Default = 9780997332
}
t1.QA = requireValidIndexAndFreeze3(t3)

local requireValidIndexAndFreeze4 = TableUtils.requireValidIndexAndFreeze
local t4 = {}

t4.MAIN_WORLD = {
    Default = 6898041828,
    VoiceChat = 1,
    Hang = 17190557047,
    Pro = 7
}
t4.TRADE_WORLD = {
    Default = 9781001160
}
t1.DEV = requireValidIndexAndFreeze4(t4)

local requireValidIndexAndFreeze5 = TableUtils.requireValidIndexAndFreeze
local t5 = {}

t5.MAIN_WORLD = {
    Default = 708709673,
    VoiceChat = 2,
    Hang = 3,
    Pro = 6
}
t5.TRADE_WORLD = {
    Default = 4
}
t1.STUDIO = requireValidIndexAndFreeze5(t5)

local envToWorldToPlaceIdsMap = requireValidIndexAndFreeze(t1)
local placeIdToEnvMap = {}
local placeIdToWorldMap = {}
local placeIdToPlaceTypeMap = {}

for env, worldToPlaceIds in envToWorldToPlaceIdsMap do
    for world, placeIds in worldToPlaceIds do
        for placeType, placeId in placeIds do
            assert(placeIdToEnvMap[placeId] == nil, "env was already populated for this placeId.. duplicate?")
            placeIdToEnvMap[placeId] = env
            placeIdToWorldMap[placeId] = world
            placeIdToPlaceTypeMap[placeId] = placeType
        end
    end
end

return TableUtils.requireValidIndexAndFreeze({
    MAIN_WORLD_NAME = "MAIN_WORLD",
    TRADE_WORLD_NAME = "TRADE_WORLD",
    PROD_NAME = "PROD",
    QA_NAME = "QA",
    DEV_NAME = "DEV",
    STUDIO_NAME = "STUDIO",
    ENV_TO_WORLD_TO_PLACE_IDS_MAP = envToWorldToPlaceIdsMap,
    PLACE_ID_TO_ENV_MAP = TableUtils.requireValidIndexAndFreeze(placeIdToEnvMap),
    PLACE_ID_TO_WORLD_MAP = TableUtils.requireValidIndexAndFreeze(placeIdToWorldMap),
    PLACE_ID_TO_PLACE_TYPE_MAP = TableUtils.requireValidIndexAndFreeze(placeIdToPlaceTypeMap)
})
