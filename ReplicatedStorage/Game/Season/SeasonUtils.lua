local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local MarketplaceService = game:GetService("MarketplaceService")
local SeasonConsts = require(script.Parent.SeasonConsts)
local SeasonUtils = {}

function SeasonUtils.getRemainingTime()
    local UnixTimestamp = DateTime.now().UnixTimestamp

    return SeasonConsts.SEASON_END_UNIX - UnixTimestamp
end

function SeasonUtils.getRemainingBuyTime()
    local UnixTimestamp = DateTime.now().UnixTimestamp

    return SeasonConsts.BUY_END_UNIX - UnixTimestamp
end

function SeasonUtils.getSeasonExpMult()
    if not SeasonConsts.AUTOMATE_SEASON_XP_MULT or DateTime.now().UnixTimestamp > SeasonConsts.SEASON_XP_MULT_START_UNIX then
        return SeasonConsts.SEASON_XP_MULT
    end

    return 1
end

function SeasonUtils.isBuyEnabled()
    return SeasonUtils.getRemainingTime() < 0 and SeasonUtils.getRemainingBuyTime() >= 0
end

local t1 = {}

function SeasonUtils.getProductPrice(p1)
    if t1[p1] then
        return Promise.resolve(t1[p1])
    end

    return Promise.defer(function(resolve)
        local PriceInRobux = MarketplaceService:GetProductInfo(p1, Enum.InfoType.Product).PriceInRobux

        t1[p1] = PriceInRobux
        resolve(PriceInRobux)
    end)
end

function SeasonUtils.serializeLevelsAwarded(levelsAwarded)
    assert(type(levelsAwarded) == "table")

    return HttpService:JSONEncode(levelsAwarded)
end

function SeasonUtils.deserializeLevelsAwarded(levelsAwarded)
    assert(type(levelsAwarded) == "string")

    return HttpService:JSONDecode(levelsAwarded)
end

function SeasonUtils.formatRemaining(p2)
    p2 = math.max(0, p2)

    local v1 = math.floor(p2 / 86400)
    local v2 = math.floor(p2 % 86400 / 3600)
    local v3 = math.floor(p2 % 3600 / 60)
    local v4 = math.floor(p2 % 60)

    if v1 > 0 then
        return ("%dd %dh"):format(v1, v2)
    end

    if v2 > 0 then
        return ("%dh %dm"):format(v2, v3)
    end

    if v3 > 0 then
        return ("%dm %ds"):format(v3, v4)
    end

    return ("%ds"):format(v4)
end

return SeasonUtils
