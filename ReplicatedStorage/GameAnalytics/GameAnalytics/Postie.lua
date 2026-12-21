local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not ReplicatedStorage:FindFirstChild("PostieSent") then
    local RemoteEvent = Instance.new("RemoteEvent")

    RemoteEvent.Name = "PostieSent"
    RemoteEvent.Parent = ReplicatedStorage
end

if not ReplicatedStorage:FindFirstChild("PostieReceived") then
    local RemoteEvent = Instance.new("RemoteEvent")

    RemoteEvent.Name = "PostieReceived"
    RemoteEvent.Parent = ReplicatedStorage
end

local PostieSent = ReplicatedStorage.PostieSent
local PostieReceived = ReplicatedStorage.PostieReceived
local v1 = RunService:IsServer()
local t1 = {}
local t2 = {}
local Postie = {}

function Postie.invokeClient(p1: string, player, duration: number, ...)
    assert(v1, "Postie.invokeClient can only be called from the server")

    local thread = coroutine.running()
    local v2 = false
    local GUID = HttpService:GenerateGUID(false)

    t2[GUID] = function(p2, p3, ...)
        if p2 ~= player then
            return
        end

        v2 = true
        t2[GUID] = nil

        if p3 then
            task.spawn(thread, true, ...)
        else
            task.spawn(thread, false)
        end
    end
    task.delay(duration, function()
        if v2 then
            return
        end

        t2[GUID] = nil
        task.spawn(thread, false)
    end)
    PostieSent:FireClient(player, p1, GUID, ...)

    return coroutine.yield()
end

function Postie.invokeServer(p4: string, duration: number, ...)
    assert(not v1, "Postie.invokeServer can only be called from the client")

    local thread = coroutine.running()
    local v3 = false
    local GUID = HttpService:GenerateGUID(false)

    t2[GUID] = function(p5, ...)
        v3 = true
        t2[GUID] = nil

        if p5 then
            task.spawn(thread, true, ...)
        else
            task.spawn(thread, false)
        end
    end
    task.delay(duration, function()
        if v3 then
            return
        end

        t2[GUID] = nil
        task.spawn(thread, false)
    end)
    PostieSent:FireServer(p4, GUID, ...)

    return coroutine.yield()
end

function Postie.setCallback(p6: string, callback: ((...any) -> ...any)?)
    t1[p6] = callback
end

function Postie.getCallback(p7: string)
    return t1[p7]
end

if v1 then
    PostieReceived.OnServerEvent:Connect(function(player, p8, p9, ...)
        local v4 = t2[p8]

        if v4 then
            v4(player, p9, ...)
        end
    end)
    PostieSent.OnServerEvent:Connect(function(player, p10, p11, ...)
        local v5 = t1[p10]

        if v5 then
            PostieReceived:FireClient(player, p11, true, v5(player, ...))
        else
            PostieReceived:FireClient(player, p11, false)
        end
    end)
else
    PostieReceived.OnClientEvent:Connect(function(p12, p13, ...)
        local v6 = t2[p12]

        if v6 then
            v6(p13, ...)
        end
    end)
    PostieSent.OnClientEvent:Connect(function(p14, p15, ...)
        local v7 = t1[p14]

        if v7 then
            PostieReceived:FireServer(p15, true, v7(...))
        else
            PostieReceived:FireServer(p15, false)
        end
    end)
end

return Postie
