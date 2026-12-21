local GameAnalytics = {
    EGAResourceFlowType = require(script.GAResourceFlowType),
    EGAProgressionStatus = require(script.GAProgressionStatus),
    EGAErrorSeverity = require(script.GAErrorSeverity)
}
local Logger = require(script.Logger)
local Threading = require(script.Threading)
local State = require(script.State)
local Validation = require(script.Validation)
local Store = require(script.Store)
local Events = require(script.Events)
local Utilities = require(script.Utilities)
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalizationService = game:GetService("LocalizationService")
local ScriptContext = game:GetService("ScriptContext")
local Postie = require(script.Postie)
local OnPlayerReadyEvent
local t1 = {}
local t2 = {}
local t3 = {}
local t4 = {}
local t5 = {}
local t6 = {}

local function addToInitializationQueue(func, ...)
    if t5 ~= nil then
        table.insert(t5, {
            Func = func,
            Args = { ... }
        })
        Logger:i("Added event to initialization queue")
    else
        Logger:w("Initialization queue already cleared.")
    end
end

local function addToInitializationQueueByUserId(p1, func, ...)
    if not GameAnalytics:isPlayerReady(p1) then
        if t6[p1] == nil then
            t6[p1] = {}
        end

        table.insert(t6[p1], {
            Func = func,
            Args = { ... }
        })
        Logger:i("Added event to player initialization queue")
    else
        Logger:w("Player initialization queue already cleared.")
    end
end

local function isSdkReady(sdk)
    local playerId = sdk.playerId or nil
    local needsInitialized = sdk.needsInitialized or true
    local shouldWarn = sdk.shouldWarn or false
    local message = sdk.message or ""

    if needsInitialized and not State.Initialized then
        if shouldWarn then
            Logger:w(message .. " SDK is not initialized")
        end

        return false
    end

    if needsInitialized and playerId and not State:isEnabled(playerId) then
        if shouldWarn then
            Logger:w(message .. " SDK is disabled")
        end
    else
        if not (needsInitialized and playerId) or State:sessionIsStarted(playerId) then
            return true
        end

        if shouldWarn then
            Logger:w(message .. " Session has not started yet")
        end
    end

    return false
end

function GameAnalytics.configureAvailableCustomDimensions01(_, availableCustomDimensions01)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available custom dimensions must be set before SDK is initialized")
    else
        State:setAvailableCustomDimensions01(availableCustomDimensions01)
    end
end

function GameAnalytics.configureAvailableCustomDimensions02(_, availableCustomDimensions02)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available custom dimensions must be set before SDK is initialized")
    else
        State:setAvailableCustomDimensions02(availableCustomDimensions02)
    end
end

function GameAnalytics.configureAvailableCustomDimensions03(_, availableCustomDimensions03)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available custom dimensions must be set before SDK is initialized")
    else
        State:setAvailableCustomDimensions03(availableCustomDimensions03)
    end
end

function GameAnalytics.configureAvailableResourceCurrencies(_, availableResourceCurrencies)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available resource currencies must be set before SDK is initialized")
    else
        Events:setAvailableResourceCurrencies(availableResourceCurrencies)
    end
end

function GameAnalytics.configureAvailableResourceItemTypes(_, availableResourceItemTypes)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available resource item types must be set before SDK is initialized")
    else
        Events:setAvailableResourceItemTypes(availableResourceItemTypes)
    end
end

function GameAnalytics.configureBuild(_, build)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Build version must be set before SDK is initialized.")
    else
        Events:setBuild(build)
    end
end

function GameAnalytics.configureAvailableGamepasses(_, availableGamepasses)
    if isSdkReady({
        needsInitialized = true,
        shouldWarn = false
    }) then
        Logger:w("Available gamepasses must be set before SDK is initialized.")
    else
        State:setAvailableGamepasses(availableGamepasses)
    end
end

function GameAnalytics.startNewSession(_, p10, p11)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not State.Initialized then
            Logger:w("Cannot start new session. SDK is not initialized yet.")
        else
            State:startNewSession(p10, p11)
        end
    end)
end

function GameAnalytics.endSession(_, p13)
    Threading:performTaskOnGAThread(function()
        if State:isEventSubmissionEnabled() then
            State:endSession(p13)
        end
    end)
end

function GameAnalytics.filterForBusinessEvent(_, name)
    return string.gsub(name, "[^A-Za-z0-9%s%-_%.%(%)!%?]", "")
end

function GameAnalytics.addBusinessEvent(_, userId, p16)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not isSdkReady({
            needsInitialized = true,
            shouldWarn = false,
            message = "Could not add business event",
            playerId = userId
        }) then
            if userId then
                addToInitializationQueueByUserId(userId, GameAnalytics.addBusinessEvent, GameAnalytics, userId, p16)
            else
                addToInitializationQueue(GameAnalytics.addBusinessEvent, GameAnalytics, userId, p16)
            end
        else
            local amount = p16.amount or 0
            local itemType = p16.itemType or ""
            local itemId = p16.itemId or ""
            local cartType = p16.cartType or ""
            local v1 = math.floor(amount * 0.7 * 0.35)
            local gamepassId = p16.gamepassId or nil

            Events:addBusinessEvent(userId, "USD", v1, itemType, itemId, cartType)

            if itemType == "Gamepass" and cartType ~= "Website" then
                local Player = Players:GetPlayerByUserId(userId)
                local PlayerData = Store:GetPlayerDataFromCache(userId)

                if not PlayerData.OwnedGamepasses then
                    PlayerData.OwnedGamepasses = {}
                end

                table.insert(PlayerData.OwnedGamepasses, gamepassId)
                Store.PlayerCache[userId] = PlayerData
                Store:SavePlayerData(Player)
            end
        end
    end)
end

function GameAnalytics.addResourceEvent(_, p18, p19)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not isSdkReady({
            needsInitialized = true,
            shouldWarn = false,
            message = "Could not add resource event",
            playerId = p18
        }) then
            if p18 then
                addToInitializationQueueByUserId(p18, GameAnalytics.addResourceEvent, GameAnalytics, p18, p19)
            else
                addToInitializationQueue(GameAnalytics.addResourceEvent, GameAnalytics, p18, p19)
            end
        else
            local flowType = p19.flowType or 0
            local currency = p19.currency or ""
            local amount = p19.amount or 0
            local itemType = p19.itemType or ""
            local itemId = p19.itemId or ""

            Events:addResourceEvent(p18, flowType, currency, amount, itemType, itemId)
        end
    end)
end

function GameAnalytics.addProgressionEvent(_, p21, p22)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not isSdkReady({
            needsInitialized = true,
            shouldWarn = false,
            message = "Could not add progression event",
            playerId = p21
        }) then
            if p21 then
                addToInitializationQueueByUserId(p21, GameAnalytics.addProgressionEvent, GameAnalytics, p21, p22)
            else
                addToInitializationQueue(GameAnalytics.addProgressionEvent, GameAnalytics, p21, p22)
            end
        else
            local progressionStatus = p22.progressionStatus or 0
            local progression01 = p22.progression01 or ""
            local progression02 = p22.progression02 or nil
            local progression03 = p22.progression03 or nil
            local score = p22.score or nil

            Events:addProgressionEvent(p21, progressionStatus, progression01, progression02, progression03, score)
        end
    end)
end

function GameAnalytics.addDesignEvent(_, p24, p25)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not isSdkReady({
            needsInitialized = true,
            shouldWarn = false,
            message = "Could not add design event",
            playerId = p24
        }) then
            if p24 then
                addToInitializationQueueByUserId(p24, GameAnalytics.addDesignEvent, GameAnalytics, p24, p25)
            else
                addToInitializationQueue(GameAnalytics.addDesignEvent, GameAnalytics, p24, p25)
            end
        else
            local eventId = p25.eventId or ""
            local value = p25.value or nil

            Events:addDesignEvent(p24, eventId, value)
        end
    end)
end

function GameAnalytics.addErrorEvent(_, p27, p28)
    Threading:performTaskOnGAThread(function()
        if not State:isEventSubmissionEnabled() then
            return
        end

        if not isSdkReady({
            needsInitialized = true,
            shouldWarn = false,
            message = "Could not add error event",
            playerId = p27
        }) then
            if p27 then
                addToInitializationQueueByUserId(p27, GameAnalytics.addErrorEvent, GameAnalytics, p27, p28)
            else
                addToInitializationQueue(GameAnalytics.addErrorEvent, GameAnalytics, p27, p28)
            end
        else
            local severity = p28.severity or 0
            local message = p28.message or ""

            Events:addErrorEvent(p27, severity, message)
        end
    end)
end

function GameAnalytics.setEnabledDebugLog(_, enableDebugLog)
    if RunService:IsStudio() then
        if enableDebugLog then
            Logger:setDebugLog(enableDebugLog)
            Logger:i("Debug logging enabled")
        else
            Logger:i("Debug logging disabled")
            Logger:setDebugLog(enableDebugLog)
        end
    else
        Logger:i("setEnabledDebugLog can only be used in studio")
    end
end

function GameAnalytics.setEnabledInfoLog(_, enableInfoLog)
    if enableInfoLog then
        Logger:setInfoLog(enableInfoLog)
        Logger:i("Info logging enabled")
    else
        Logger:i("Info logging disabled")
        Logger:setInfoLog(enableInfoLog)
    end
end

function GameAnalytics.setEnabledVerboseLog(_, enableVerboseLog)
    if enableVerboseLog then
        Logger:setVerboseLog(enableVerboseLog)
        Logger:ii("Verbose logging enabled")
    else
        Logger:ii("Verbose logging disabled")
        Logger:setVerboseLog(enableVerboseLog)
    end
end

function GameAnalytics.setEnabledEventSubmission(_, enabledEventSubmission)
    Threading:performTaskOnGAThread(function()
        if enabledEventSubmission then
            State:setEventSubmission(enabledEventSubmission)
            Logger:i("Event submission enabled")
        else
            Logger:i("Event submission disabled")
            State:setEventSubmission(enabledEventSubmission)
        end
    end)
end

function GameAnalytics.setCustomDimension01(_, p34, p35)
    Threading:performTaskOnGAThread(function()
        if not Validation:validateDimension(State._availableCustomDimensions01, p35) then
            Logger:w("Could not set custom01 dimension value to '" .. p35 .. "'. Value not found in available custom01 dimension values")
        elseif isSdkReady({
            needsInitialized = true,
            shouldWarn = true,
            message = "Could not set custom01 dimension",
            playerId = p34
        }) then
            State:setCustomDimension01(p34, p35)
        end
    end)
end

function GameAnalytics.setCustomDimension02(_, p37, p38)
    Threading:performTaskOnGAThread(function()
        if not Validation:validateDimension(State._availableCustomDimensions02, p38) then
            Logger:w("Could not set custom02 dimension value to '" .. p38 .. "'. Value not found in available custom02 dimension values")
        elseif isSdkReady({
            needsInitialized = true,
            shouldWarn = true,
            message = "Could not set custom02 dimension",
            playerId = p37
        }) then
            State:setCustomDimension02(p37, p38)
        end
    end)
end

function GameAnalytics.setCustomDimension03(_, p40, p41)
    Threading:performTaskOnGAThread(function()
        if not Validation:validateDimension(State._availableCustomDimensions03, p41) then
            Logger:w("Could not set custom03 dimension value to '" .. p41 .. "'. Value not found in available custom03 dimension values")
        elseif isSdkReady({
            needsInitialized = true,
            shouldWarn = true,
            message = "Could not set custom03 dimension",
            playerId = p40
        }) then
            State:setCustomDimension03(p40, p41)
        end
    end)
end

function GameAnalytics.setEnabledReportErrors(_, reportErrors)
    Threading:performTaskOnGAThread(function()
        State.ReportErrors = reportErrors
    end)
end

function GameAnalytics.setEnabledCustomUserId(_, useCustomUserId)
    Threading:performTaskOnGAThread(function()
        State.UseCustomUserId = useCustomUserId
    end)
end

function GameAnalytics.setEnabledAutomaticSendBusinessEvents(_, automaticSendBusinessEvents)
    Threading:performTaskOnGAThread(function()
        State.AutomaticSendBusinessEvents = automaticSendBusinessEvents
    end)
end

function GameAnalytics.addGameAnalyticsTeleportData(_, list, p46)
    local gameanalyticsData = {}

    for _, value in ipairs(list) do
        local PlayerData = Store:GetPlayerDataFromCache(value)

        PlayerData.PlayerTeleporting = true

        local t8 = {
            SessionID = PlayerData.SessionID,
            Sessions = PlayerData.Sessions,
            SessionStart = PlayerData.SessionStart
        }

        gameanalyticsData[tostring(value)] = t8
    end

    p46.gameanalyticsData = gameanalyticsData

    return p46
end

function GameAnalytics.getRemoteConfigsValueAsString(_, p48, p49)
    local key = p49.key or ""
    local defaultValue = p49.defaultValue or nil

    return State:getRemoteConfigsStringValue(p48, key, defaultValue)
end

function GameAnalytics.isRemoteConfigsReady(_, p51)
    return State:isRemoteConfigsReady(p51)
end

function GameAnalytics.getRemoteConfigsContentAsString(_, p53)
    return State:getRemoteConfigsContentAsString(p53)
end

function GameAnalytics.PlayerJoined(_, player)
    local TeleportData = player:GetJoinData().TeleportData
    local PlayerData = Store:GetPlayerData(player)
    local v2 = if TeleportData then TeleportData.gameanalyticsData and TeleportData.gameanalyticsData[tostring(player.UserId)] else nil
    local PlayerData2 = Store:GetPlayerDataFromCache(player.UserId)

    if PlayerData2 then
        if v2 then
            PlayerData2.SessionID = v2.SessionID
            PlayerData2.SessionStart = v2.SessionStart
        end

        PlayerData2.PlayerTeleporting = false

        return
    end

    local v3, v6 = Postie.invokeClient("getPlatform", player, 5)
    local v4 = if v3 then v6 else "unknown"

    for key, value in pairs(Store.BasePlayerData) do
        if not PlayerData[key] then
            if typeof(value) == "table" then
                PlayerData[key] = Utilities:copyTable(value)
            else
                PlayerData[key] = value
            end
        end
    end

    local ok, result = pcall(function()
        return LocalizationService:GetCountryRegionForPlayerAsync(player)
    end)

    if ok then
        PlayerData.CountryCode = result
    end

    Store.PlayerCache[player.UserId] = PlayerData
    PlayerData.Platform = v4 == "Console" and "uwp_console"
        or v4 == "Mobile" and "uwp_mobile"
        or v4 == "Desktop" and "uwp_desktop"
        or "uwp_desktop"
    PlayerData.OS = PlayerData.Platform .. " 0.0.0"

    if not ok then
        Events:addSdkErrorEvent(
            player.UserId,
            "event_validation",
            "player_joined",
            "string_empty_or_null",
            "country_code",
            ""
        )
    end

    local customUserId = ""

    if State.UseCustomUserId then
        local v7, v8 = Postie.invokeClient("getCustomUserId", player, 5)

        if v7 then
            customUserId = v8
        end
    end

    if not Utilities:isStringNullOrEmpty(customUserId) then
        Logger:i("Using custom id: " .. customUserId)
        PlayerData.CustomUserId = customUserId
    end

    GameAnalytics:startNewSession(player, v2)
    OnPlayerReadyEvent = OnPlayerReadyEvent or ReplicatedStorage:WaitForChild("OnPlayerReadyEvent")
    OnPlayerReadyEvent:Fire(player)

    if State.AutomaticSendBusinessEvents then
        if PlayerData.OwnedGamepasses == nil then
            PlayerData.OwnedGamepasses = {}

            for _, availableGamepass in ipairs(State._availableGamepasses) do
                if MarketplaceService:UserOwnsGamePassAsync(player.UserId, availableGamepass) then
                    table.insert(PlayerData.OwnedGamepasses, availableGamepass)
                end
            end
        else
            local availableGamepass_2s = {}

            for _, availableGamepass in ipairs(State._availableGamepasses) do
                if MarketplaceService:UserOwnsGamePassAsync(player.UserId, availableGamepass) then
                    table.insert(availableGamepass_2s, availableGamepass)
                end
            end

            local seen = {}

            for _, ownedGamepass in ipairs(PlayerData.OwnedGamepasses) do
                seen[ownedGamepass] = true
            end

            for _, ownedGamepass in ipairs(availableGamepass_2s) do
                if not seen[ownedGamepass] then
                    table.insert(PlayerData.OwnedGamepasses, ownedGamepass)

                    local ProductInfo = t1[ownedGamepass]

                    if not ProductInfo then
                        ProductInfo = MarketplaceService:GetProductInfo(ownedGamepass, Enum.InfoType.GamePass)
                        t1[ownedGamepass] = ProductInfo
                    end

                    GameAnalytics:addBusinessEvent(player.UserId, {
                        itemType = "Gamepass",
                        cartType = "Website",
                        amount = ProductInfo.PriceInRobux,
                        itemId = GameAnalytics:filterForBusinessEvent(ProductInfo.Name)
                    })
                end
            end
        end

        Store.PlayerCache[player.UserId] = PlayerData
        Store:SavePlayerData(player)
    end

    local v5 = t6[player.UserId]

    if v5 then
        t6[player.UserId] = nil

        for _, value in ipairs(v5) do
            value.Func(unpack(value.Args))
        end

        Logger:i("Player initialization queue called #" .. #v5 .. " events")
    end
end

function GameAnalytics.PlayerRemoved(_, player)
    Store:SavePlayerData(player)

    local PlayerData = Store:GetPlayerDataFromCache(player.UserId)

    if PlayerData then
        if not PlayerData.PlayerTeleporting then
            GameAnalytics:endSession(player.UserId)
        else
            Store.PlayerCache[player.UserId] = nil
            Store.DataStoreQueue.RemoveKey(player.UserId)
        end
    end
end

function GameAnalytics.isPlayerReady(_, p57)
    if Store:GetPlayerDataFromCache(p57) then
        return true
    end

    return false
end

function GameAnalytics.ProcessReceiptCallback(_, receiptCallback)
    local v9 = t1[receiptCallback.ProductId]

    if not v9 then
        pcall(function()
            v9 = MarketplaceService:GetProductInfo(receiptCallback.ProductId, Enum.InfoType.Product)
            t1[receiptCallback.ProductId] = v9
        end)
    end

    if v9 then
        GameAnalytics:addBusinessEvent(receiptCallback.PlayerId, {
            itemType = "DeveloperProduct",
            amount = receiptCallback.CurrencySpent,
            itemId = GameAnalytics:filterForBusinessEvent(v9.Name)
        })
    end
end

function GameAnalytics.GamepassPurchased(_, player, gamepassId, p60)
    local ProductInfo = t1[gamepassId]

    if not ProductInfo then
        ProductInfo = MarketplaceService:GetProductInfo(gamepassId, Enum.InfoType.GamePass)
        t1[gamepassId] = ProductInfo
    end

    local PriceInRobux = 0
    local Name = "GamePass"

    if p60 then
        PriceInRobux = p60.PriceInRobux
        Name = p60.Name
    elseif ProductInfo then
        PriceInRobux = ProductInfo.PriceInRobux
        Name = ProductInfo.Name
    end

    GameAnalytics:addBusinessEvent(player.UserId, {
        itemType = "Gamepass",
        amount = PriceInRobux or 0,
        itemId = GameAnalytics:filterForBusinessEvent(Name),
        gamepassId = gamepassId
    })
end

local t7 = { "gameKey", "secretKey" }

function GameAnalytics.initServer(_: table, gameKey: string, secretKey: string)
    GameAnalytics:initialize({
        gameKey = gameKey,
        secretKey = secretKey
    })
end

function GameAnalytics.initialize(_, p63)
    Threading:performTaskOnGAThread(function()
        for _, value in ipairs(t7) do
            if p63[value] == nil then
                Logger:e("Initialize '" .. value .. "' option missing")

                return
            end
        end

        if p63.enableInfoLog ~= nil and p63.enableInfoLog then
            GameAnalytics:setEnabledInfoLog(p63.enableInfoLog)
        end

        if p63.enableVerboseLog ~= nil and p63.enableVerboseLog then
            GameAnalytics:setEnabledVerboseLog(p63.enableVerboseLog)
        end

        if p63.availableCustomDimensions01 ~= nil and #p63.availableCustomDimensions01 > 0 then
            GameAnalytics:configureAvailableCustomDimensions01(p63.availableCustomDimensions01)
        end

        if p63.availableCustomDimensions02 ~= nil and #p63.availableCustomDimensions02 > 0 then
            GameAnalytics:configureAvailableCustomDimensions02(p63.availableCustomDimensions02)
        end

        if p63.availableCustomDimensions03 ~= nil and #p63.availableCustomDimensions03 > 0 then
            GameAnalytics:configureAvailableCustomDimensions03(p63.availableCustomDimensions03)
        end

        if p63.availableResourceCurrencies ~= nil and #p63.availableResourceCurrencies > 0 then
            GameAnalytics:configureAvailableResourceCurrencies(p63.availableResourceCurrencies)
        end

        if p63.availableResourceItemTypes ~= nil and #p63.availableResourceItemTypes > 0 then
            GameAnalytics:configureAvailableResourceItemTypes(p63.availableResourceItemTypes)
        end

        if p63.build ~= nil and #p63.build > 0 then
            GameAnalytics:configureBuild(p63.build)
        end

        if p63.availableGamepasses ~= nil and #p63.availableGamepasses > 0 then
            GameAnalytics:configureAvailableGamepasses(p63.availableGamepasses)
        end

        if p63.enableDebugLog ~= nil then
            GameAnalytics:setEnabledDebugLog(p63.enableDebugLog)
        end

        if p63.automaticSendBusinessEvents ~= nil then
            GameAnalytics:setEnabledAutomaticSendBusinessEvents(p63.automaticSendBusinessEvents)
        end

        if p63.reportErrors ~= nil then
            GameAnalytics:setEnabledReportErrors(p63.reportErrors)
        end

        if p63.useCustomUserId ~= nil then
            GameAnalytics:setEnabledCustomUserId(p63.useCustomUserId)
        end

        if isSdkReady({
            needsInitialized = true,
            shouldWarn = false
        }) then
            Logger:w("SDK already initialized. Can only be called once.")

            return
        end

        local gameKey = p63.gameKey
        local secretKey = p63.secretKey

        if not Validation:validateKeys(gameKey, secretKey) then
            Logger:w("SDK failed initialize. Game key or secret key is invalid. Can only contain characters A-z 0-9, gameKey is 32 length, secretKey is 40 length. Failed keys - gameKey: " .. gameKey .. ", secretKey: " .. secretKey)

            return
        end

        Events.GameKey = gameKey
        Events.SecretKey = secretKey
        State.Initialized = true
        Players.PlayerAdded:Connect(function(player)
            GameAnalytics:PlayerJoined(player)
        end)
        Players.PlayerRemoving:Connect(function(player)
            GameAnalytics:PlayerRemoved(player)
        end)

        for _, player in ipairs(Players:GetPlayers()) do
            coroutine.wrap(GameAnalytics.PlayerJoined)(GameAnalytics, player)
        end

        for _, value in ipairs(t5) do
            task.spawn(value.Func, unpack(value.Args))
        end

        Logger:i("Server initialization queue called #" .. #t5 .. " events")
        t5 = nil
        Events:processEventQueue()
    end)
end

if not ReplicatedStorage:FindFirstChild("GameAnalyticsRemoteConfigs") then
    local RemoteEvent = Instance.new("RemoteEvent")

    RemoteEvent.Name = "GameAnalyticsRemoteConfigs"
    RemoteEvent.Parent = ReplicatedStorage
end

if not ReplicatedStorage:FindFirstChild("OnPlayerReadyEvent") then
    local BindableEvent = Instance.new("BindableEvent")

    BindableEvent.Name = "OnPlayerReadyEvent"
    BindableEvent.Parent = ReplicatedStorage
end

task.spawn(function()
    t2 = Store:GetErrorDataStore((math.floor(os.time() / 3600)))

    while task.wait(3600) do
        local v10 = math.floor(os.time() / 3600)

        t2 = Store:GetErrorDataStore(v10)
        t3 = {}
        t4 = {}
    end
end)
task.spawn(function()
    while task.wait(Store.AutoSaveData) do
        for _, value in pairs(t4) do
            local v11 = t3[value]
            local v12 = v11.currentCount - v11.countInDS

            t3[value].countInDS = Store:IncrementErrorCount(t2, value, v12)
            t3[value].currentCount = t3[value].countInDS
        end
    end
end)

local function ErrorHandler(p64, p65, p66, player)
    local message = (if p66 ~= nil then p66 else "(null)") .. ": message=" .. (if p64 ~= nil then p64 else "(null)") .. ", trace=" .. (if p65 ~= nil then p65 else "(null)")

    if #message > 8192 then
        message = string.sub(message, 1, 8192)
    end

    local UserId

    if player then
        UserId = player.UserId
        message = message:gsub(player.Name, "[LocalPlayer]")
    end

    local v13 = message

    if #v13 > 50 then
        v13 = string.sub(v13, 1, 50)
    end

    if t3[v13] == nil then
        t4[#t4 + 1] = v13
        t3[v13] = {}
        t3[v13].countInDS = 0
        t3[v13].currentCount = 0
    end

    if t3[v13].currentCount > 10 then
        return
    end

    GameAnalytics:addErrorEvent(UserId, {
        severity = GameAnalytics.EGAErrorSeverity.error,
        message = message
    })
    t3[v13].currentCount += 1
end

local function ErrorHandlerFromServer(p67, p68, instance)
    if not State.ReportErrors or not instance then
        return
    end

    local v14

    if not pcall(function()
        v14 = instance:GetFullName()
    end) then
        return
    end

    return ErrorHandler(p67, p68, v14)
end

local function ErrorHandlerFromClient(p69, p70, p71, player)
    if not State.ReportErrors then
        return
    end

    return ErrorHandler(p69, p70, p71, player)
end

ScriptContext.Error:Connect(ErrorHandlerFromServer)

if not ReplicatedStorage:FindFirstChild("GameAnalyticsError") then
    local RemoteEvent = Instance.new("RemoteEvent")

    RemoteEvent.Name = "GameAnalyticsError"
    RemoteEvent.Parent = ReplicatedStorage
end

ReplicatedStorage.GameAnalyticsError.OnServerEvent:Connect(function(player, p72, p73, p74)
    if not State.ReportErrors then
        return
    end

    ErrorHandler(p72, p73, p74, player)
end)
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, gamepassId, p75)
    if State.AutomaticSendBusinessEvents and p75 then
        GameAnalytics:GamepassPurchased(player, gamepassId)
    end
end)

return GameAnalytics
