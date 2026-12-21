local LocalizationService = game:GetService("LocalizationService")
local HawkeyeRemoteFunction = game:GetService("ReplicatedStorage"):WaitForChild("HawkeyeRemoteFunction")

function HawkeyeRemoteFunction.OnClientInvoke()
    local t1 = {}

    t1.system_locale = LocalizationService.SystemLocaleId
    t1.account_locale = LocalizationService.RobloxLocaleId

    return t1
end
