local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
require(ReplicatedStorage.Std.Signal)
local PolicyService = {}

PolicyService._data = {}
PolicyService._observing = {}

function PolicyService.setCachedPlayerPolicyInfo(player, cachedPlayerPolicyInfo)
    PolicyService._data[player.UserId] = cachedPlayerPolicyInfo

    local v1 = PolicyService._observing[player.UserId]

    if v1 then
        PolicyService._observing[player.UserId] = nil

        for _, value in v1 do
            value(cachedPlayerPolicyInfo)
        end
    end
end

function PolicyService.getCachedPlayerPolicyInfo(player)
    return PolicyService._data[player.UserId]
end

function PolicyService.promiseCachedPlayerPolicyInfo(player)
    local cachedPlayerPolicyInfo = PolicyService.getCachedPlayerPolicyInfo(player)

    if cachedPlayerPolicyInfo then
        return Promise.resolve(cachedPlayerPolicyInfo)
    end

    return Promise.new(function(resolve, _, onCancel)
        local UserId = player.UserId

        if not PolicyService._observing[UserId] then
            PolicyService._observing[UserId] = {}
        end

        if not onCancel(function()
            if PolicyService._observing[UserId] then
                local index = table.find(PolicyService._observing[UserId], resolve)

                if index then
                    table.remove(PolicyService._observing[UserId], index)
                end
            end
        end) then
            table.insert(PolicyService._observing[UserId], resolve)
        end
    end)
end

function PolicyService.removeCachedPlayerPolicyInfo(player)
    PolicyService._data[player.UserId] = nil
end

return PolicyService
