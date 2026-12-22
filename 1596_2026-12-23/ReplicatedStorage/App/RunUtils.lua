game:GetService("MaterialService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunConsts = require(ReplicatedStorage.App.RunConsts)
require(ReplicatedStorage.PrivateServer.PrivateServerConsts)
local RunUtils = {}
local MAIN_WORLD_NAME = RunConsts.MAIN_WORLD_NAME

function RunUtils.isStudio()
    return RunService:IsStudio() and true
end

local function getPlaceId()
    if RunService:IsStudio() and game.PlaceId == 0 then
        return RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default
    end

    return game.PlaceId
end

if not RunUtils.isStudio() then
end

function RunUtils.getBuildCommit()
    local buildCommit = "d3b65b3"

    if buildCommit == string.reverse("TIMMOC_DLIUB__") then
        buildCommit = "UNKNOWN"
    end

    return buildCommit
end

function RunUtils.isTradeWorld()
    if RunService:IsStudio() then
        return MAIN_WORLD_NAME == RunConsts.TRADE_WORLD_NAME
    end

    return RunConsts.PLACE_ID_TO_WORLD_MAP[if RunService:IsStudio() and game.PlaceId == 0 then RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default else game.PlaceId] == RunConsts.TRADE_WORLD_NAME
end

function RunUtils.isTradingEnabled()
    return RunUtils.isTradeWorld()
end

function RunUtils.isMainWorld()
    if RunService:IsStudio() then
        return MAIN_WORLD_NAME == RunConsts.MAIN_WORLD_NAME
    end

    return RunConsts.PLACE_ID_TO_WORLD_MAP[if RunService:IsStudio() and game.PlaceId == 0 then RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default else game.PlaceId] == RunConsts.MAIN_WORLD_NAME
end

function RunUtils.getEnv()
    return RunConsts.PLACE_ID_TO_ENV_MAP[if RunService:IsStudio() and game.PlaceId == 0 then RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default else game.PlaceId]
end

function RunUtils.getWorld()
    if RunService:IsStudio() then
        return MAIN_WORLD_NAME
    end

    return RunConsts.PLACE_ID_TO_WORLD_MAP[if RunService:IsStudio() and game.PlaceId == 0 then RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default else game.PlaceId]
end

function RunUtils.getPlaceType()
    if RunService:IsStudio() then
        return "Default"
    end

    return RunConsts.PLACE_ID_TO_PLACE_TYPE_MAP[if RunService:IsStudio() and game.PlaceId == 0 then RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[RunConsts.STUDIO_NAME][MAIN_WORLD_NAME].Default else game.PlaceId]
end

function RunUtils.getPlaceIdFromEnvWorld(p1, p2, p3: string?)
    local v1 = RunConsts.ENV_TO_WORLD_TO_PLACE_IDS_MAP[p1]

    assert(v1, "Invalid env given")
    p3 = p3 or "Default"
    assert(p3 == "Default" or p3 == "VoiceChat" or p3 == "Hang" or p3 == "Pro", "Invalid place type: " .. tostring(p3))

    local placeId = v1[p2][p3]

    assert(placeId, "Invalid world or no place id")

    return placeId
end

if RunService:IsServer() then
    RunUtils.isVIPServer = function()
        if game.PrivateServerId ~= "" and game.PrivateServerOwnerId ~= 0 then
            return true
        end

        return false
    end
end

return RunUtils
