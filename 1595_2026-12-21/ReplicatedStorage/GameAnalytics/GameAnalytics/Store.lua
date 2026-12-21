local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")
local DataStoreQueue = require(script.DataStoreQueue)
local Store = {
    AutoSaveData = 180,
    PlayerDS = RunService:IsStudio() and {} or DataStoreService:GetDataStore("GA_PlayerDS_1.0.0"),
    BasePlayerData = {
        Sessions = 0,
        Transactions = 0,
        CurrentCustomDimension01 = "",
        CurrentCustomDimension02 = "",
        CurrentCustomDimension03 = "",
        ConfigsHash = "",
        AbId = "",
        AbVariantId = "",
        InitAuthorized = false,
        ClientServerTimeOffset = 0,
        RemoteConfigsIsReady = false,
        PlayerTeleporting = false,
        OwnedGamepasses = nil,
        CountryCode = "",
        CustomUserId = "",
        ProgressionTries = {},
        SdkConfig = {},
        Configurations = {}
    },
    DataToSave = {
        "Sessions",
        "Transactions",
        "ProgressionTries",
        "CurrentCustomDimension01",
        "CurrentCustomDimension02",
        "CurrentCustomDimension03",
        "OwnedGamepasses"
    },
    PlayerCache = {},
    EventsQueue = {},
    DataStoreQueue = DataStoreQueue
}

function Store.GetPlayerData(_, player)
    local UserId = player.UserId
    local AddRequest = DataStoreQueue.AddRequest

    local function v1()
        return RunService:IsStudio() and {} or Store.PlayerDS:GetAsync(UserId) or {}
    end

    local t1, v2

    v2, t1 = AddRequest(UserId, v1, 7)

    if not v2 then
        t1 = {}
    end

    return t1
end

function Store.GetPlayerDataFromCache(_, userId)
    local v3 = Store.PlayerCache[tonumber(userId)]

    if v3 then
        return v3
    end

    return Store.PlayerCache[tostring(userId)]
end

function Store.GetErrorDataStore(_, p4)
    local errorDataStore

    if not pcall(function()
        errorDataStore = RunService:IsStudio() and {} or DataStoreService:GetDataStore("GA_ErrorDS_1.0.0", p4)
    end) then
        errorDataStore = {}
    end

    return errorDataStore
end

function Store.SavePlayerData(_, player)
    local PlayerData = Store:GetPlayerDataFromCache(player.UserId)
    local t2 = {}

    if not PlayerData then
        return
    end

    for _, save in pairs(Store.DataToSave) do
        t2[save] = PlayerData[save]
    end

    local UserId = player.UserId

    if not RunService:IsStudio() then
        DataStoreQueue.AddRequest(UserId, function()
            return Store.PlayerDS:SetAsync(UserId, t2)
        end, 7)
    end
end

function Store.IncrementErrorCount(_, p7, key, p8)
    if not key then
        return
    end

    local n1 = 0

    if not RunService:IsStudio() then
        local v4, v5 = DataStoreQueue.AddRequest(key, function()
            return p7:IncrementAsync(key, p8)
        end, 7)

        _ = v4
        n1 = v5
    end

    return n1
end

return Store
