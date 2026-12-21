local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HashMutex = require(ReplicatedStorage.Mutex.HashMutex)
local t1 = {}
local HashMutexService = {}

function HashMutexService.getForNamespace(namespace)
    if t1[namespace] then
        return t1[namespace]
    end

    local hashMutex = HashMutex.new()

    t1[namespace] = hashMutex

    return hashMutex
end

return HashMutexService
