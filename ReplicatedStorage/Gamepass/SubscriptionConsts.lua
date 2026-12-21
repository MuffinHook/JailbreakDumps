local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local RunUtils = require(ReplicatedStorage.App.RunUtils)

return require(ReplicatedStorage.Std.TableUtils).requireValidIndexAndFreeze({
    VIP = {
        NAME = "VIP",
        SUBSCRIPTION_ATTR_NAME = "VIPSubscription",
        SUBSCRIPTION_RENEWING_ATTR_NAME = "VIPSubscriptionRenewing",
        LIFETIME_ATTR_NAME = "VIPLifetime",
        SUBSCRIPTION_ID = if RunUtils.getEnv() == RunConsts.PROD_NAME then "EXP-8575012294898090471" else "EXP-2590014400584876529"
    }
})
