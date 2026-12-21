local Validation = require(script.Parent.Validation)
local Logger = require(script.Parent.Logger)
local HttpApi = require(script.Parent.HttpApi)
local Store = require(script.Parent.Store)
local Events = require(script.Parent.Events)
local HttpService = game:GetService("HttpService")
local State = {
    _enableEventSubmission = true,
    Initialized = false,
    ReportErrors = true,
    UseCustomUserId = false,
    AutomaticSendBusinessEvents = true,
    ConfigsHash = "",
    _availableCustomDimensions01 = {},
    _availableCustomDimensions02 = {},
    _availableCustomDimensions03 = {},
    _availableGamepasses = {}
}
local GameAnalyticsRemoteConfigs

local function getClientTsAdjusted(p1)
    local PlayerData = Store:GetPlayerDataFromCache(p1)

    if not PlayerData then
        return os.time()
    end

    local clientTsAdjusted = os.time()
    local v1 = clientTsAdjusted + PlayerData.ClientServerTimeOffset

    if Validation:validateClientTs(v1) then
        return v1
    end

    return clientTsAdjusted
end

local function populateConfigurations(player)
    local PlayerData = Store:GetPlayerDataFromCache(player.UserId)
    local SdkConfig = PlayerData.SdkConfig

    if SdkConfig.configs then
        local configs = SdkConfig.configs

        for _, config in pairs(configs) do
            if config then
                local key = config.key or ""
                local start_ts = config.start_ts or 0
                local end_ts = config.end_ts or (1/0)
                local UserId = player.UserId
                local PlayerData2 = Store:GetPlayerDataFromCache(UserId)
                local v2

                if not PlayerData2 then
                    v2 = os.time()
                else
                    local v3 = os.time()
                    local v4 = v3 + PlayerData2.ClientServerTimeOffset

                    v2 = if Validation:validateClientTs(v4) then v4 else v3
                end

                if #key > 0 and config.value and start_ts < v2 and v2 < end_ts then
                    PlayerData.Configurations[key] = config.value
                    Logger:d("configuration added: key=" .. config.key .. ", value=" .. config.value)
                end
            end
        end
    end

    Logger:i("Remote configs populated")
    PlayerData.RemoteConfigsIsReady = true
    GameAnalyticsRemoteConfigs = GameAnalyticsRemoteConfigs
        or game:GetService("ReplicatedStorage"):WaitForChild("GameAnalyticsRemoteConfigs")
    GameAnalyticsRemoteConfigs:FireClient(player, PlayerData.Configurations)
end

function State.sessionIsStarted(_, p3)
    local PlayerData = Store:GetPlayerDataFromCache(p3)

    if not PlayerData then
        return false
    end

    return PlayerData.SessionStart ~= 0
end

function State.isEnabled(_, p5)
    local PlayerData = Store:GetPlayerDataFromCache(p5)

    if not PlayerData or not PlayerData.InitAuthorized then
        return false
    end

    return true
end

function State.validateAndFixCurrentDimensions(self, userId)
    local PlayerData = Store:GetPlayerDataFromCache(userId)

    if not Validation:validateDimension(self._availableCustomDimensions01, PlayerData.CurrentCustomDimension01) then
        Logger:d("Invalid dimension01 found in variable. Setting to nil. Invalid dimension: " .. PlayerData.CurrentCustomDimension01)
    end

    if not Validation:validateDimension(self._availableCustomDimensions02, PlayerData.CurrentCustomDimension02) then
        Logger:d("Invalid dimension02 found in variable. Setting to nil. Invalid dimension: " .. PlayerData.CurrentCustomDimension02)
    end

    if not Validation:validateDimension(self._availableCustomDimensions03, PlayerData.CurrentCustomDimension03) then
        Logger:d("Invalid dimension03 found in variable. Setting to nil. Invalid dimension: " .. PlayerData.CurrentCustomDimension03)
    end
end

function State.setAvailableCustomDimensions01(self, availableCustomDimensions01)
    if not Validation:validateCustomDimensions(availableCustomDimensions01) then
        return
    end

    self._availableCustomDimensions01 = availableCustomDimensions01
    Logger:i("Set available custom01 dimension values: (" .. table.concat(availableCustomDimensions01, ", ") .. ")")
end

function State.setAvailableCustomDimensions02(self, availableCustomDimensions02)
    if not Validation:validateCustomDimensions(availableCustomDimensions02) then
        return
    end

    self._availableCustomDimensions02 = availableCustomDimensions02
    Logger:i("Set available custom02 dimension values: (" .. table.concat(availableCustomDimensions02, ", ") .. ")")
end

function State.setAvailableCustomDimensions03(self, availableCustomDimensions03)
    if not Validation:validateCustomDimensions(availableCustomDimensions03) then
        return
    end

    self._availableCustomDimensions03 = availableCustomDimensions03
    Logger:i("Set available custom03 dimension values: (" .. table.concat(availableCustomDimensions03, ", ") .. ")")
end

function State.setAvailableGamepasses(self, availableGamepasses)
    self._availableGamepasses = availableGamepasses
    Logger:i("Set available game passes: (" .. table.concat(availableGamepasses, ", ") .. ")")
end

function State.setEventSubmission(self, enableEventSubmission)
    self._enableEventSubmission = enableEventSubmission
end

function State.isEventSubmissionEnabled(self)
    return self._enableEventSubmission
end

function State.setCustomDimension01(_, p14, currentCustomDimension01)
    Store:GetPlayerDataFromCache(p14).CurrentCustomDimension01 = currentCustomDimension01
end

function State.setCustomDimension02(_, p16, currentCustomDimension02)
    Store:GetPlayerDataFromCache(p16).CurrentCustomDimension02 = currentCustomDimension02
end

function State.setCustomDimension03(_, p18, currentCustomDimension03)
    Store:GetPlayerDataFromCache(p18).CurrentCustomDimension03 = currentCustomDimension03
end

function State.startNewSession(_, player, p20)
    if State:isEventSubmissionEnabled() and p20 == nil then
        Logger:i("Starting a new session.")
    end

    local PlayerData = Store:GetPlayerDataFromCache(player.UserId)

    State:validateAndFixCurrentDimensions(player.UserId)

    local v5 = HttpApi:initRequest(Events.GameKey, Events.SecretKey, Events.Build, PlayerData, player.UserId)
    local statusCode = v5.statusCode
    local body = v5.body

    if (statusCode == HttpApi.EGAHTTPApiResponse.Ok or statusCode == HttpApi.EGAHTTPApiResponse.Created) and body then
        local server_ts = body.server_ts or -1

        body.time_offset = if server_ts > 0 then server_ts - os.time() else 0

        if statusCode ~= HttpApi.EGAHTTPApiResponse.Created then
            local SdkConfig = PlayerData.SdkConfig

            if SdkConfig.configs then
                body.configs = SdkConfig.configs
            end

            if SdkConfig.ab_id then
                body.ab_id = SdkConfig.ab_id
            end

            if SdkConfig.ab_variant_id then
                body.ab_variant_id = SdkConfig.ab_variant_id
            end
        end

        PlayerData.SdkConfig = body
        PlayerData.InitAuthorized = true
    elseif statusCode == HttpApi.EGAHTTPApiResponse.Unauthorized then
        Logger:w("Initialize SDK failed - Unauthorized")
        PlayerData.InitAuthorized = false
    else
        if statusCode == HttpApi.EGAHTTPApiResponse.NoResponse
            or statusCode == HttpApi.EGAHTTPApiResponse.RequestTimeout then
            Logger:i("Init call (session start) failed - no response. Could be offline or timeout.")
        elseif statusCode == HttpApi.EGAHTTPApiResponse.BadResponse
            or statusCode == HttpApi.EGAHTTPApiResponse.JsonEncodeFailed
            or statusCode == HttpApi.EGAHTTPApiResponse.JsonDecodeFailed then
            Logger:i("Init call (session start) failed - bad response. Could be bad response from proxy or GA servers.")
        elseif statusCode == HttpApi.EGAHTTPApiResponse.BadRequest
            or statusCode == HttpApi.EGAHTTPApiResponse.UnknownResponseCode then
            Logger:i("Init call (session start) failed - bad request or unknown response.")
        end

        PlayerData.InitAuthorized = true
    end

    PlayerData.ClientServerTimeOffset = PlayerData.SdkConfig.time_offset or 0
    PlayerData.ConfigsHash = PlayerData.SdkConfig.configs_hash or ""
    PlayerData.AbId = PlayerData.SdkConfig.ab_id or ""
    PlayerData.AbVariantId = PlayerData.SdkConfig.ab_variant_id or ""
    populateConfigurations(player)

    if not State:isEnabled(player.UserId) then
        Logger:w("Could not start session: SDK is disabled.")
    else
        if p20 then
            PlayerData.SessionID = p20.SessionID
            PlayerData.SessionStart = p20.SessionStart
        else
            PlayerData.SessionID = string.lower(HttpService:GenerateGUID(false))

            local UserId = player.UserId
            local PlayerData2 = Store:GetPlayerDataFromCache(UserId)
            local sessionStart

            if not PlayerData2 then
                sessionStart = os.time()
            else
                local v6 = os.time()
                local v7 = v6 + PlayerData2.ClientServerTimeOffset

                sessionStart = if Validation:validateClientTs(v7) then v7 else v6
            end

            PlayerData.SessionStart = sessionStart
        end

        if State:isEventSubmissionEnabled() then
            Events:addSessionStartEvent(player.UserId, p20)
        end
    end
end

function State.endSession(_, p22)
    if State.Initialized and State:isEventSubmissionEnabled() then
        Logger:i("Ending session.")

        if State:isEnabled(p22) and State:sessionIsStarted(p22) then
            Events:addSessionEndEvent(p22)
            Store.PlayerCache[p22] = nil
        end
    end
end

function State.getRemoteConfigsStringValue(_, p24, p25, p26)
    return Store:GetPlayerDataFromCache(p24).Configurations[p25] or p26
end

function State.isRemoteConfigsReady(_, p28)
    return Store:GetPlayerDataFromCache(p28).RemoteConfigsIsReady
end

function State.getRemoteConfigsContentAsString(_, p30)
    return HttpService:JSONEncode(Store:GetPlayerDataFromCache(p30).Configurations)
end

return State
