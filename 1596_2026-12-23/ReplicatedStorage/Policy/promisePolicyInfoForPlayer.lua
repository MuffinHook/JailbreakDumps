local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)

return function(p1)
    return Promise.new(function(resolve, _, onCancel)
        local PolicyInfo = PolicyService:GetPolicyInfoForPlayerAsync(p1)

        if not onCancel() then
            resolve(PolicyInfo)
        end
    end)
end
