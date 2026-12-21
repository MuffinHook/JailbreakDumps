local RunService = game:GetService("RunService")
local Validation = require(script.Parent.Validation)
local Version = require(script.Parent.Version)
local HashLib = require(script.HashLib)
local HttpApi = {
    protocol = "https",
    hostName = "api.gameanalytics.com",
    version = "v2",
    remoteConfigsVersion = "v1",
    initializeUrlPath = "init",
    eventsUrlPath = "events",
    EGAHTTPApiResponse = {
        NoResponse = 0,
        BadResponse = 1,
        RequestTimeout = 2,
        JsonEncodeFailed = 3,
        JsonDecodeFailed = 4,
        InternalServerError = 5,
        BadRequest = 6,
        Unauthorized = 7,
        UnknownResponseCode = 8,
        Ok = 9,
        Created = 10
    }
}
local HttpService = game:GetService("HttpService")
local Logger = require(script.Parent.Logger)
local v3 = (if RunService:IsStudio() then "https" else HttpApi.protocol) .. "://" .. (if RunService:IsStudio() then "sandbox-" else "") .. HttpApi.hostName .. "/" .. HttpApi.version
local v4 = (if RunService:IsStudio() then "https" else HttpApi.protocol) .. "://" .. (if RunService:IsStudio() then "sandbox-" else "") .. HttpApi.hostName .. "/remote_configs/" .. HttpApi.remoteConfigsVersion

local function getInitAnnotations(build, p1, p2)
    local initAnnotations = {}

    initAnnotations.user_id = tostring(p2) .. p1.CustomUserId
    initAnnotations.sdk_version = "roblox " .. Version.SdkVersion
    initAnnotations.os_version = p1.OS
    initAnnotations.platform = p1.Platform
    initAnnotations.build = build
    initAnnotations.session_num = p1.Sessions
    initAnnotations.random_salt = p1.Sessions

    return initAnnotations
end

local function encode(p3, p4)
    if not p4 then
        Logger:w("Error encoding, invalid SecretKey")

        return
    end

    local v5 = HashLib.hmac(
        HashLib.sha256,
        if RunService:IsStudio() then "16813a12f718bc5c620f56944e1abc3ea13ccbac" else p4,
        p3,
        true
    )

    return HashLib.base64_encode(v5)
end

local function processRequestResponse(p5, p6)
    local StatusCode = p5.StatusCode
    local Body = p5.Body

    if not Body or #Body == 0 then
        Logger:d(p6 .. " request. failed. Might be no connection. Status code: " .. tostring(StatusCode))

        return HttpApi.EGAHTTPApiResponse.NoResponse
    end

    if StatusCode == 200 then
        return HttpApi.EGAHTTPApiResponse.Ok
    end

    if StatusCode == 201 then
        return HttpApi.EGAHTTPApiResponse.Created
    end

    if StatusCode == 0 or StatusCode == 401 then
        Logger:d(p6 .. " request. 401 - Unauthorized.")

        return HttpApi.EGAHTTPApiResponse.Unauthorized
    elseif StatusCode == 400 then
        Logger:d(p6 .. " request. 400 - Bad Request.")

        return HttpApi.EGAHTTPApiResponse.BadRequest
    end

    if StatusCode == 500 then
        Logger:d(p6 .. " request. 500 - Internal Server Error.")

        return HttpApi.EGAHTTPApiResponse.InternalServerError
    end

    return HttpApi.EGAHTTPApiResponse.UnknownResponseCode
end

function HttpApi.initRequest(p7, p8, p9, build, p10, p11)
    local v6 = v4 .. "/" .. HttpApi.initializeUrlPath .. "?game_key=" .. p8 .. "&interval_seconds=0&configs_hash=" .. (p10.ConfigsHash or "")

    if RunService:IsStudio() then
        v6 = v3 .. "/5c6bcb5402204249437fb5a7a80a4959/" .. p7.initializeUrlPath
    end

    Logger:d("Sending 'init' URL: " .. v6)

    local t1 = {}

    t1.user_id = tostring(p11) .. p10.CustomUserId
    t1.sdk_version = "roblox " .. Version.SdkVersion
    t1.os_version = p10.OS
    t1.platform = p10.Platform
    t1.build = build
    t1.session_num = p10.Sessions
    t1.random_salt = p10.Sessions

    local v7 = HttpService:JSONEncode(t1):gsub("\"country_code\":\"unknown\"", "\"country_code\":null")
    local v8

    if not p9 then
        Logger:w("Error encoding, invalid SecretKey")
        v8 = nil
    else
        local v10 = HashLib.hmac(
            HashLib.sha256,
            if RunService:IsStudio() then "16813a12f718bc5c620f56944e1abc3ea13ccbac" else p9,
            v7,
            true
        )

        v8 = HashLib.base64_encode(v10)
    end

    Logger:d("init payload: " .. v7)

    local v9
    local ok, result = pcall(function()
        v9 = HttpService:RequestAsync({
            Method = "POST",
            Url = v6,
            Headers = {
                Authorization = v8,
                ["Content-Type"] = "application/json"
            },
            Body = v7
        })
    end)

    if not ok then
        Logger:d("Failed Init Call. error: " .. result)

        return {
            body = nil,
            statusCode = HttpApi.EGAHTTPApiResponse.UnknownResponseCode
        }
    end

    Logger:d("init request content: " .. v9.Body)

    local Init = processRequestResponse(v9, "Init")

    if Init ~= HttpApi.EGAHTTPApiResponse.Ok
        and Init ~= HttpApi.EGAHTTPApiResponse.Created
        and Init ~= HttpApi.EGAHTTPApiResponse.BadRequest then
        Logger:d("Failed Init Call. URL: " .. v6 .. ", JSONString: " .. v7 .. ", Authorization: " .. v8)

        return {
            body = nil,
            statusCode = Init
        }
    end

    local body

    if not pcall(function()
        body = HttpService:JSONDecode(v9.Body)
    end) then
        Logger:d("Failed Init Call. Json decoding failed: " .. result)

        return {
            body = nil,
            statusCode = HttpApi.EGAHTTPApiResponse.JsonDecodeFailed
        }
    end

    if Init == HttpApi.EGAHTTPApiResponse.BadRequest then
        Logger:d("Failed Init Call. Bad request. Response: " .. v9.Body)

        return {
            body = nil,
            statusCode = Init
        }
    end

    if not Validation:validateAndCleanInitRequestResponse(body, Init == HttpApi.EGAHTTPApiResponse.Created) then
        return {
            body = nil,
            statusCode = HttpApi.EGAHTTPApiResponse.BadResponse
        }
    end

    return {
        statusCode = Init,
        body = body
    }
end

function HttpApi.sendEventsInArray(p12, p13, p14, p15)
    if not p15 or #p15 == 0 then
        Logger:d("sendEventsInArray called with missing eventArray")

        return
    end

    local v11 = v3 .. "/" .. p13 .. "/" .. p12.eventsUrlPath

    if RunService:IsStudio() then
        v11 = v3 .. "/5c6bcb5402204249437fb5a7a80a4959/" .. p12.eventsUrlPath
    end

    Logger:d("Sending 'events' URL: " .. v11)

    local v12 = HttpService:JSONEncode(p15):gsub("\"country_code\":\"unknown\"", "\"country_code\":null")
    local v13

    if not p14 then
        Logger:w("Error encoding, invalid SecretKey")
        v13 = nil
    else
        local v15 = HashLib.hmac(
            HashLib.sha256,
            if RunService:IsStudio() then "16813a12f718bc5c620f56944e1abc3ea13ccbac" else p14,
            v12,
            true
        )

        v13 = HashLib.base64_encode(v15)
    end

    local v14
    local ok, result = pcall(function()
        v14 = HttpService:RequestAsync({
            Method = "POST",
            Url = v11,
            Headers = {
                Authorization = v13,
                ["Content-Type"] = "application/json"
            },
            Body = v12
        })
    end)

    if not ok then
        Logger:d("Failed Events Call. error: " .. result)

        return {
            body = nil,
            statusCode = HttpApi.EGAHTTPApiResponse.UnknownResponseCode
        }
    end

    Logger:d("body: " .. v14.Body)

    local Events = processRequestResponse(v14, "Events")

    if Events ~= HttpApi.EGAHTTPApiResponse.Ok
        and Events ~= HttpApi.EGAHTTPApiResponse.Created
        and Events ~= HttpApi.EGAHTTPApiResponse.BadRequest then
        Logger:d("Failed Events Call. URL: " .. v11 .. ", JSONString: " .. v12 .. ", Authorization: " .. v13)

        return {
            body = nil,
            statusCode = Events
        }
    end

    local body

    pcall(function()
        body = HttpService:JSONDecode(v14.Body)
    end)

    if not body then
        Logger:d("Failed Events Call. Json decoding failed")

        return {
            body = nil,
            statusCode = HttpApi.EGAHTTPApiResponse.JsonDecodeFailed
        }
    end

    if Events == HttpApi.EGAHTTPApiResponse.BadRequest then
        Logger:d("Failed Events Call. Bad request. Response: " .. v14.Body)

        return {
            body = nil,
            statusCode = Events
        }
    end

    return {
        statusCode = HttpApi.EGAHTTPApiResponse.Ok,
        body = body
    }
end

return HttpApi
