local Events = {
    ProcessEventsInterval = 8,
    GameKey = "",
    SecretKey = "",
    Build = "",
    _availableResourceCurrencies = {},
    _availableResourceItemTypes = {}
}
local Store = require(script.Parent.Store)
local Logger = require(script.Parent.Logger)
local Version = require(script.Parent.Version)
local Validation = require(script.Parent.Validation)
local Threading = require(script.Parent.Threading)
local HttpApi = require(script.Parent.HttpApi)
local Utilities = require(script.Parent.Utilities)
local GAResourceFlowType = require(script.Parent.GAResourceFlowType)
local GAProgressionStatus = require(script.Parent.GAProgressionStatus)
local GAErrorSeverity = require(script.Parent.GAErrorSeverity)
local HttpService = game:GetService("HttpService")

local function addDimensionsToEvent(p1, p2)
    if not p2 or not p1 then
        return
    end

    local PlayerData = Store:GetPlayerDataFromCache(p1)

    if PlayerData and PlayerData.CurrentCustomDimension01 and #PlayerData.CurrentCustomDimension01 > 0 then
        p2.custom_01 = PlayerData.CurrentCustomDimension01
    end

    if PlayerData and PlayerData.CurrentCustomDimension02 and #PlayerData.CurrentCustomDimension02 > 0 then
        p2.custom_02 = PlayerData.CurrentCustomDimension02
    end

    if PlayerData and PlayerData.CurrentCustomDimension03 and #PlayerData.CurrentCustomDimension03 > 0 then
        p2.custom_03 = PlayerData.CurrentCustomDimension03
    end
end

local function getClientTsAdjusted(p3)
    if not p3 then
        return os.time()
    end

    local PlayerData = Store:GetPlayerDataFromCache(p3)
    local clientTsAdjusted = os.time()
    local v2 = clientTsAdjusted + PlayerData.ClientServerTimeOffset

    if Validation:validateClientTs(v2) then
        return v2
    end

    return clientTsAdjusted
end

local v1 = HttpService:GenerateGUID(false):lower()

local function Length(p4)
    local total = 0

    for _, _ in pairs(p4) do
        total += 1
    end

    return total
end

local function getEventAnnotations(p5)
    local PlayerData, v3

    if p5 then
        v3 = p5
        PlayerData = Store:GetPlayerDataFromCache(p5)
    else
        v3 = "DummyId"
        PlayerData = {
            OS = "uwp_desktop 0.0.0",
            Platform = "uwp_desktop",
            Sessions = 1,
            CustomUserId = "Server",
            SessionID = v1
        }
    end

    local eventAnnotations = {}

    eventAnnotations.v = 2
    eventAnnotations.user_id = tostring(v3) .. PlayerData.CustomUserId

    local client_ts

    if not p5 then
        client_ts = os.time()
    else
        local PlayerData = Store:GetPlayerDataFromCache(p5)
        local v4 = os.time()
        local v5 = v4 + PlayerData.ClientServerTimeOffset

        client_ts = if Validation:validateClientTs(v5) then v5 else v4
    end

    eventAnnotations.client_ts = client_ts
    eventAnnotations.sdk_version = "roblox " .. Version.SdkVersion
    eventAnnotations.os_version = PlayerData.OS
    eventAnnotations.manufacturer = "unknown"
    eventAnnotations.device = "unknown"
    eventAnnotations.platform = PlayerData.Platform
    eventAnnotations.session_id = PlayerData.SessionID
    eventAnnotations.session_num = PlayerData.Sessions

    if not Utilities:isStringNullOrEmpty(PlayerData.CountryCode) then
        eventAnnotations.country_code = PlayerData.CountryCode
    else
        eventAnnotations.country_code = "unknown"
    end

    if Validation:validateBuild(Events.Build) then
        eventAnnotations.build = Events.Build
    end

    if PlayerData.Configurations then
        local Configurations = PlayerData.Configurations
        local n1 = 0

        for _, _ in pairs(Configurations) do
            n1 += 1
        end

        if n1 > 0 then
            eventAnnotations.configurations = PlayerData.Configurations
        end
    end

    if not Utilities:isStringNullOrEmpty(PlayerData.AbId) then
        eventAnnotations.ab_id = PlayerData.AbId
    end

    if not Utilities:isStringNullOrEmpty(PlayerData.AbVariantId) then
        eventAnnotations.ab_variant_id = PlayerData.AbVariantId
    end

    return eventAnnotations
end

local function addEventToStore(p6, p7)
    local eventAnnotations = getEventAnnotations(p6)

    for key in pairs(p7) do
        eventAnnotations[key] = p7[key]
    end

    Logger:ii("Event added to queue: " .. HttpService:JSONEncode(eventAnnotations))
    Store.EventsQueue[#Store.EventsQueue + 1] = eventAnnotations
end

local function dequeueMaxEvents()
    if #Store.EventsQueue <= 500 then
        local EventsQueue = Store.EventsQueue

        Store.EventsQueue = {}

        return EventsQueue
    end

    Logger:w(("More than %d events queued! Sending %d."):format(500, 500))

    if #Store.EventsQueue > 2000 then
        Logger:w(("DROPPING EVENTS: More than %d events queued!"):format(2000))
    end

    local v6 = table.create(500)

    for i = 1, 500 do
        v6[i] = Store.EventsQueue[i]
    end

    local v7 = #Store.EventsQueue

    for i = 1, math.min(2000, v7) do
        Store.EventsQueue[i] = Store.EventsQueue[i + 500]
    end

    for i = 2001, v7 do
        Store.EventsQueue[i] = nil
    end

    return v6
end

local function processEvents()
    local v8 = dequeueMaxEvents()

    if #v8 == 0 then
        Logger:i("Event queue: No events to send")

        return
    end

    Logger:i("Event queue: Sending " .. tostring(#v8) .. " events.")

    local v9 = HttpApi:sendEventsInArray(Events.GameKey, Events.SecretKey, v8)
    local statusCode = v9.statusCode
    local body = v9.body

    if statusCode == HttpApi.EGAHTTPApiResponse.Ok and body then
        Logger:i("Event queue: " .. tostring(#v8) .. " events sent.")
    elseif statusCode == HttpApi.EGAHTTPApiResponse.NoResponse then
        Logger:w("Event queue: Failed to send events to collector - Retrying next time")

        for _, value in pairs(v8) do
            if not (#Store.EventsQueue < 2000) then
                return
            end

            Store.EventsQueue[#Store.EventsQueue + 1] = value
        end
    elseif statusCode == HttpApi.EGAHTTPApiResponse.BadRequest and body then
        Logger:w("Event queue: " .. tostring(#v8) .. " events sent. " .. tostring(#body) .. " events failed GA server validation.")
    else
        Logger:w("Event queue: Failed to send events.")
    end
end

function Events.processEventQueue(_)
    processEvents()
    Threading:scheduleTimer(Events.ProcessEventsInterval, function()
        Events:processEventQueue()
    end)
end

function Events.setBuild(self, build)
    if not Validation:validateBuild(build) then
        Logger:w("Validation fail - configure build: Cannot be null, empty or above 32 length. String: " .. build)
    else
        self.Build = build
        Logger:i("Set build version: " .. build)
    end
end

function Events.setAvailableResourceCurrencies(self, availableResourceCurrencies)
    if not Validation:validateResourceCurrencies(availableResourceCurrencies) then
        return
    end

    self._availableResourceCurrencies = availableResourceCurrencies
    Logger:i("Set available resource currencies: (" .. table.concat(availableResourceCurrencies, ", ") .. ")")
end

function Events.setAvailableResourceItemTypes(self, availableResourceItemTypes)
    if not Validation:validateResourceCurrencies(availableResourceItemTypes) then
        return
    end

    self._availableResourceItemTypes = availableResourceItemTypes
    Logger:i("Set available resource item types: (" .. table.concat(availableResourceItemTypes, ", ") .. ")")
end

function Events.addSessionStartEvent(_, p13, p14)
    local PlayerData = Store:GetPlayerDataFromCache(p13)

    if p14 then
        PlayerData.Sessions = p14.Sessions
    else
        local t1 = {
            category = "user"
        }

        PlayerData.Sessions += 1
        addDimensionsToEvent(p13, t1)
        addEventToStore(p13, t1)
        Logger:i("Add SESSION START event")
        processEvents()
    end
end

function Events.addSessionEndEvent(_, sessionEndEvent)
    local PlayerData = Store:GetPlayerDataFromCache(sessionEndEvent)
    local SessionStart = PlayerData.SessionStart
    local v10

    if not sessionEndEvent then
        v10 = os.time()
    else
        local PlayerData = Store:GetPlayerDataFromCache(sessionEndEvent)
        local v11 = os.time()
        local v12 = v11 + PlayerData.ClientServerTimeOffset

        v10 = if Validation:validateClientTs(v12) then v12 else v11
    end

    local length = if v10 ~= nil and SessionStart ~= nil then v10 - SessionStart else 0

    if length < 0 then
        Logger:w("Session length was calculated to be less then 0. Should not be possible. Resetting to 0.")
        length = 0
    end

    local t2 = {
        category = "session_end",
        length = length
    }

    addDimensionsToEvent(sessionEndEvent, t2)
    addEventToStore(sessionEndEvent, t2)
    PlayerData.SessionStart = 0
    Logger:i("Add SESSION END event.")
    processEvents()
end

function Events.addBusinessEvent(_, p17, currency, amount, itemType, itemId, cartType)
    if not Validation:validateBusinessEvent(currency, amount, cartType, itemType, itemId) then
        return
    end

    local t3 = {}
    local PlayerData = Store:GetPlayerDataFromCache(p17)

    PlayerData.Transactions += 1
    t3.event_id = itemType .. ":" .. itemId
    t3.category = "business"
    t3.currency = currency
    t3.amount = amount
    t3.transaction_num = PlayerData.Transactions

    if not Utilities:isStringNullOrEmpty(cartType) then
        t3.cart_type = cartType
    end

    addDimensionsToEvent(p17, t3)
    Logger:i("Add BUSINESS event: {currency:" .. currency .. ", amount:" .. tostring(amount) .. ", itemType:" .. itemType .. ", itemId:" .. itemId .. ", cartType:" .. cartType .. "}")
    addEventToStore(p17, t3)
end

function Events.addResourceEvent(self, p19, p20, p21, amount, itemType, itemId)
    if not Validation:validateResourceEvent(
        GAResourceFlowType,
        p20,
        p21,
        amount,
        itemType,
        itemId,
        self._availableResourceCurrencies,
        self._availableResourceItemTypes
    ) then
        return
    end

    if p20 == GAResourceFlowType.Sink then
        amount = -1 * amount
    end

    local t4 = {
        event_id = GAResourceFlowType[p20] .. ":" .. p21 .. ":" .. itemType .. ":" .. itemId,
        category = "resource",
        amount = amount
    }

    addDimensionsToEvent(p19, t4)
    Logger:i("Add RESOURCE event: {currency:" .. p21 .. ", amount:" .. tostring(amount) .. ", itemType:" .. itemType .. ", itemId:" .. itemId .. "}")
    addEventToStore(p19, t4)
end

function Events.addProgressionEvent(_, p23, p24, progression01, p25, p26, score)
    if not Validation:validateProgressionEvent(GAProgressionStatus, p24, progression01, p25, p26) then
        return
    end

    local t5 = {}
    local v13 = if Utilities:isStringNullOrEmpty(p25) then progression01 elseif Utilities:isStringNullOrEmpty(p26) then progression01 .. ":" .. p25 else progression01 .. ":" .. p25 .. ":" .. p26
    local v14 = GAProgressionStatus[p24]

    t5.category = "progression"
    t5.event_id = v14 .. ":" .. v13

    local n2 = 0

    if score ~= nil and p24 ~= GAProgressionStatus.Start then
        t5.score = score
    end

    local PlayerData = Store:GetPlayerDataFromCache(p23)

    if p24 == GAProgressionStatus.Fail then
        PlayerData.ProgressionTries[v13] = (PlayerData.ProgressionTries[v13] or 0) + 1
    end

    if p24 == GAProgressionStatus.Complete then
        PlayerData.ProgressionTries[v13] = (PlayerData.ProgressionTries[v13] or 0) + 1
        n2 = PlayerData.ProgressionTries[v13]
        t5.attempt_num = n2
        PlayerData.ProgressionTries[v13] = 0
    end

    addDimensionsToEvent(p23, t5)
    Logger:i("Add PROGRESSION event: {status:" .. v14 .. ", progression01:" .. progression01 .. ", progression02:" .. (if not Utilities:isStringNullOrEmpty(p25) then p25 else "") .. ", progression03:" .. (if not Utilities:isStringNullOrEmpty(p26) then p26 else "") .. ", score:" .. tostring(score) .. ", attempt:" .. tostring(n2) .. "}")
    addEventToStore(p23, t5)
end

function Events.addDesignEvent(_, p28, event_id, value)
    if not Validation:validateDesignEvent(event_id) then
        return
    end

    local t6 = {
        category = "design",
        event_id = event_id
    }

    if value ~= nil then
        t6.value = value
    end

    addDimensionsToEvent(p28, t6)
    Logger:i("Add DESIGN event: {eventId:" .. event_id .. ", value:" .. tostring(value) .. "}")
    addEventToStore(p28, t6)
end

function Events.addErrorEvent(_, p30, p31, message)
    if not Validation:validateErrorEvent(GAErrorSeverity, p31, message) then
        return
    end

    local t7 = {}
    local severity = GAErrorSeverity[p31]

    t7.category = "error"
    t7.severity = severity
    t7.message = message
    addDimensionsToEvent(p30, t7)
    Logger:i("Add ERROR event: {severity:" .. severity .. ", message:" .. (if not Utilities:isStringNullOrEmpty(message) then message else "") .. "}")
    addEventToStore(p30, t7)
end

function Events.addSdkErrorEvent(_, p33, error_category, error_area, error_action, error_parameter, reason)
    local t8 = {
        category = "sdk_error",
        error_category = error_category,
        error_area = error_area,
        error_action = error_action
    }

    if not Utilities:isStringNullOrEmpty(error_parameter) then
        t8.error_parameter = error_parameter
    end

    if not Utilities:isStringNullOrEmpty(reason) then
        t8.reason = reason
    end

    Logger:i("Add SDK ERROR event: {error_category:" .. error_category .. ", error_area:" .. error_area .. ", error_action:" .. error_action .. "}")
    addEventToStore(p33, t8)
end

return Events
