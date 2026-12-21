local LocalPlayer = game:GetService("Players").LocalPlayer
local LocalizationService = game:GetService("LocalizationService")
local v1

if LocalPlayer then
    task.spawn(function()
        local ok, result = pcall(function()
            v1 = LocalizationService:GetTranslatorForPlayerAsync(LocalPlayer)
        end)

        if ok then
            return
        end

        warn(result)
        v1 = nil
    end)
end

local Translator = LocalizationService.GameLocalizationTable:GetTranslator(LocalizationService.RobloxLocaleId)
local Translator2 = LocalizationService.GameLocalizationTable:GetTranslator("en-us")
local Localization = {}

local function _formatByKey(key, ...)
    local args = { ... }
    local key2
    local v2 = pcall(function()
        key2 = v1:FormatByKey(key, unpack(args))
    end) or pcall(function()
        key2 = Translator:FormatByKey(key, unpack(args))
    end) or pcall(function()
        key2 = Translator2:FormatByKey(key, unpack(args))
    end)

    if not v2 then
        key2 = key
    end

    return v2, key2
end

function Localization.FormatByKey(_, ...)
    local v3, v4 = _formatByKey(...)

    if not v3 then
        warn("No valid translation for: " .. v4)
    end

    return v4
end

function Localization.AttemptFormatByKey(_, ...)
    local v5, v6 = _formatByKey(...)

    return v5, v6
end

function Localization.EnglishFormatByKey(_, p4, ...)
    local args = { ... }
    local v7

    if not pcall(function()
        v7 = Translator2:FormatByKey(p4, unpack(args))
    end) then
        v7 = p4
    end

    return v7
end

return Localization
