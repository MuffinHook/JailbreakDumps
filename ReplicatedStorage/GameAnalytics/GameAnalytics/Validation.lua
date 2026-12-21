local Validation = {}
local Logger = require(script.Parent.Logger)
local Utilities = require(script.Parent.Utilities)

function Validation.validateCustomDimensions(_, customDimensions)
    return Validation:validateArrayOfStrings(20, 32, false, "custom dimensions", customDimensions)
end

function Validation.validateDimension(_, p3, p4)
    if Utilities:isStringNullOrEmpty(p4) then
        return true
    end

    if not Utilities:stringArrayContainsString(p3, p4) then
        return false
    end

    return true
end

function Validation.validateResourceCurrencies(_, resourceCurrencies)
    if not Validation:validateArrayOfStrings(20, 64, false, "resource currencies", resourceCurrencies) then
        return false
    end

    for _, resourceCurrency in pairs(resourceCurrencies) do
        if not string.find(resourceCurrency, "^[A-Za-z]+$") then
            Logger:w("resource currencies validation failed: a resource currency can only be A-Z, a-z. String was: " .. resourceCurrency)

            return false
        end
    end

    return true
end

function Validation.validateResourceItemTypes(_, resourceItemTypes)
    if not Validation:validateArrayOfStrings(20, 32, false, "resource item types", resourceItemTypes) then
        return false
    end

    for _, eventPartCharacters in pairs(resourceItemTypes) do
        if not Validation:validateEventPartCharacters(eventPartCharacters) then
            Logger:w("resource item types validation failed: a resource item type cannot contain other characters than A-z, 0-9, -_., ()!?. String was: " .. eventPartCharacters)

            return false
        end
    end

    return true
end

function Validation.validateEventPartCharacters(_, eventPartCharacters)
    if not string.find(eventPartCharacters, "^[A-Za-z0-9%s%-_%.%(%)!%?]+$") then
        return false
    end

    return true
end

function Validation.validateArrayOfStrings(_, p9, p10, p11, p12, list)
    local v1 = p12 or "Array"

    if not list then
        Logger:w(v1 .. " validation failed: array cannot be nil.")

        return false
    end

    if not p11 and #list == 0 then
        Logger:w(v1 .. " validation failed: array cannot be empty.")

        return false
    end

    if p9 > 0 and p9 < #list then
        Logger:w(v1 .. " validation failed: array cannot exceed " .. tostring(p9) .. " values. It has " .. #list .. " values.")

        return false
    end

    for _, value in ipairs(list) do
        local v2 = if value then #value else 0

        if v2 == 0 then
            Logger:w(v1 .. " validation failed: contained an empty string.")

            return false
        end

        if p10 > 0 and p10 < v2 then
            Logger:w(v1 .. " validation failed: a string exceeded max allowed length (which is: " .. tostring(p10) .. "). String was: " .. value)

            return false
        end
    end

    return true
end

function Validation.validateBuild(_, build)
    if not Validation:validateShortString(build, false) then
        return false
    end

    return true
end

function Validation.validateShortString(_, p15, p16)
    if p16 and Utilities:isStringNullOrEmpty(p15) then
        return true
    end

    if Utilities:isStringNullOrEmpty(p15) or #p15 > 32 then
        return false
    end

    return true
end

function Validation.validateKeys(_, p18, p19)
    if string.find(p18, "^[A-Za-z0-9]+$") and #p18 == 32 and string.find(p19, "^[A-Za-z0-9]+$") and #p19 == 40 then
        return true
    end

    return false
end

function Validation.validateAndCleanInitRequestResponse(_, p21, p22)
    if not p21 then
        Logger:w("validateInitRequestResponse failed - no response dictionary.")

        return nil
    end

    local t1 = {}
    local server_ts = p21.server_ts or -1

    if server_ts > 0 then
        t1.server_ts = server_ts
    end

    if p22 then
        t1.configs = p21.configs or {}
        t1.ab_id = p21.ab_id or ""
        t1.ab_variant_id = p21.ab_variant_id or ""
    end

    return t1
end

function Validation.validateClientTs(_, clientTs)
    if clientTs < 1000000000 or clientTs > 9999999999 then
        return false
    end

    return true
end

function Validation.validateCurrency(_, currency)
    if Utilities:isStringNullOrEmpty(currency) then
        return false
    end

    if string.find(currency, "^[A-Z]+$") and #currency == 3 then
        return true
    end

    return false
end

function Validation.validateEventPartLength(_, p26, p27)
    if p27 and Utilities:isStringNullOrEmpty(p26) then
        return true
    end

    if Utilities:isStringNullOrEmpty(p26) or #p26 == 0 or #p26 > 64 then
        return false
    end

    return true
end

function Validation.validateBusinessEvent(_, currency, amount, cartType, itemType, itemId)
    if not Validation:validateCurrency(currency) then
        Logger:w("Validation fail - business event - currency: Cannot be (null) and need to be A-Z, 3 characters and in the standard at openexchangerates.org. Failed currency: " .. currency)

        return false
    end

    if amount < 0 then
        Logger:w("Validation fail - business event - amount: Cannot be less then 0. Failed amount: " .. amount)

        return false
    end

    if not Validation:validateShortString(cartType, true) then
        Logger:w("Validation fail - business event - cartType. Cannot be above 32 length. String: " .. cartType)

        return false
    end

    if not Validation:validateEventPartLength(itemType, false) then
        Logger:w("Validation fail - business event - itemType: Cannot be (null), empty or above 64 characters. String: " .. itemType)

        return false
    end

    if not Validation:validateEventPartCharacters(itemType) then
        Logger:w("Validation fail - business event - itemType: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. itemType)

        return false
    end

    if not Validation:validateEventPartLength(itemId, false) then
        Logger:w("Validation fail - business event - itemId. Cannot be (null), empty or above 64 characters. String: " .. itemId)

        return false
    end

    if not Validation:validateEventPartCharacters(itemId) then
        Logger:w("Validation fail - business event - itemId: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. itemId)

        return false
    end

    return true
end

function Validation.validateResourceEvent(_, p30, flowType, currency, amount, itemType, itemId, p31, p32)
    if flowType ~= p30.Source and flowType ~= p30.Sink then
        Logger:w("Validation fail - resource event - flowType: Invalid flow type " .. tostring(flowType))

        return false
    end

    if Utilities:isStringNullOrEmpty(currency) then
        Logger:w("Validation fail - resource event - currency: Cannot be (null)")

        return false
    end

    if not Utilities:stringArrayContainsString(p31, currency) then
        Logger:w("Validation fail - resource event - currency: Not found in list of pre-defined available resource currencies. String: " .. currency)

        return false
    end

    if not (amount > 0) then
        Logger:w("Validation fail - resource event - amount: Float amount cannot be 0 or negative. Value: " .. tostring(amount))

        return false
    end

    if Utilities:isStringNullOrEmpty(itemType) then
        Logger:w("Validation fail - resource event - itemType: Cannot be (null)")

        return false
    end

    if not Validation:validateEventPartLength(itemType, false) then
        Logger:w("Validation fail - resource event - itemType: Cannot be (null), empty or above 64 characters. String: " .. itemType)

        return false
    end

    if not Validation:validateEventPartCharacters(itemType) then
        Logger:w("Validation fail - resource event - itemType: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. itemType)

        return false
    end

    if not Utilities:stringArrayContainsString(p32, itemType) then
        Logger:w("Validation fail - resource event - itemType: Not found in list of pre-defined available resource itemTypes. String: " .. itemType)

        return false
    end

    if not Validation:validateEventPartLength(itemId, false) then
        Logger:w("Validation fail - resource event - itemId: Cannot be (null), empty or above 64 characters. String: " .. itemId)

        return false
    end

    if not Validation:validateEventPartCharacters(itemId) then
        Logger:w("Validation fail - resource event - itemId: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. itemId)

        return false
    end

    return true
end

function Validation.validateProgressionEvent(_, p34, progressionStatus, progression01, progression02, progression03)
    if progressionStatus ~= p34.Start and progressionStatus ~= p34.Complete and progressionStatus ~= p34.Fail then
        Logger:w("Validation fail - progression event: Invalid progression status " .. tostring(progressionStatus))

        return false
    end

    if not Utilities:isStringNullOrEmpty(progression03)
        and Utilities:isStringNullOrEmpty(progression02)
        and not Utilities:isStringNullOrEmpty(progression01) then
        Logger:w("Validation fail - progression event: 03 found but 01+02 are invalid. Progression must be set as either 01, 01+02 or 01+02+03.")

        return false
    end

    if not Utilities:isStringNullOrEmpty(progression02) and Utilities:isStringNullOrEmpty(progression01) then
        Logger:w("Validation fail - progression event: 02 found but not 01. Progression must be set as either 01, 01+02 or 01+02+03")

        return false
    end

    if Utilities:isStringNullOrEmpty(progression01) then
        Logger:w("Validation fail - progression event: progression01 not valid. Progressions must be set as either 01, 01+02 or 01+02+03")

        return false
    end

    if not Validation:validateEventPartLength(progression01, false) then
        Logger:w("Validation fail - progression event - progression01: Cannot be (null), empty or above 64 characters. String: " .. progression01)

        return false
    end

    if not Validation:validateEventPartCharacters(progression01) then
        Logger:w("Validation fail - progression event - progression01: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. progression01)

        return false
    end

    if not Utilities:isStringNullOrEmpty(progression02) then
        if not Validation:validateEventPartLength(progression02, false) then
            Logger:w("Validation fail - progression event - progression02: Cannot be empty or above 64 characters. String: " .. progression02)

            return false
        end

        if not Validation:validateEventPartCharacters(progression02) then
            Logger:w("Validation fail - progression event - progression02: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. progression02)

            return false
        end
    end

    if not Utilities:isStringNullOrEmpty(progression03) then
        if not Validation:validateEventPartLength(progression03, false) then
            Logger:w("Validation fail - progression event - progression03: Cannot be empty or above 64 characters. String: " .. progression03)

            return false
        end

        if not Validation:validateEventPartCharacters(progression03) then
            Logger:w("Validation fail - progression event - progression03: Cannot contain other characters than A-z, 0-9, -_., ()!?. String: " .. progression03)

            return false
        end
    end

    return true
end

function Validation.validateEventIdLength(_, eventId)
    if Utilities:isStringNullOrEmpty(eventId) then
        return false
    end

    local n1 = 0

    for match in string.gmatch(eventId, "([^:]+)") do
        n1 += 1

        if n1 > 5 or #match > 64 then
            return false
        end
    end

    return true
end

function Validation.validateEventIdCharacters(_, eventId)
    if Utilities:isStringNullOrEmpty(eventId) then
        return false
    end

    local n2 = 0

    for match in string.gmatch(eventId, "([^:]+)") do
        n2 += 1

        if n2 > 5 or not string.find(match, "^[A-Za-z0-9%s%-_%.%(%)!%?]+$") then
            return false
        end
    end

    return true
end

function Validation.validateDesignEvent(_, eventId)
    if not Validation:validateEventIdLength(eventId) then
        Logger:w("Validation fail - design event - eventId: Cannot be (null) or empty. Only 5 event parts allowed seperated by :. Each part need to be 32 characters or less. String: " .. eventId)

        return false
    end

    if not Validation:validateEventIdCharacters(eventId) then
        Logger:w("Validation fail - design event - eventId: Non valid characters. Only allowed A-z, 0-9, -_., ()!?. String: " .. eventId)

        return false
    end

    return true
end

function Validation.validateLongString(_, p39, p40)
    if p40 and Utilities:isStringNullOrEmpty(p39) then
        return true
    end

    if Utilities:isStringNullOrEmpty(p39) or #p39 > 8192 then
        return false
    end

    return true
end

function Validation.validateErrorEvent(_, p42, severity, p43)
    if severity ~= p42.debug
        and severity ~= p42.info
        and severity ~= p42.warning
        and severity ~= p42.error
        and severity ~= p42.critical then
        Logger:w("Validation fail - error event - severity: Severity was unsupported value " .. tostring(severity))

        return false
    end

    if not Validation:validateLongString(p43, true) then
        Logger:w("Validation fail - error event - message: Message cannot be above 8192 characters.")

        return false
    end

    return true
end

return Validation
