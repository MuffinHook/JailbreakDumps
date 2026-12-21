local HttpService = game:GetService("HttpService")
local DataStoreUtils = {}

local function _recurse(p1)
    for key, value in p1 do
        if typeof(key) == "string" then
            if #key >= 1000 then
                warn("Key is too long")

                return false
            end

            if not utf8.len(key) then
                warn("Key is not valid utf8")

                return false
            end
        elseif typeof(key) == "number" then
            if key ~= key then
                warn("Key is NaN")

                return false
            end
        else
            warn("Key is not a string or number")

            return false
        end

        if typeof(value) == "table" then
            if not _recurse(value) then
                warn(`SubTable at {tostring(key)} was not safe`)

                return false
            end
        elseif typeof(value) ~= "number" then
            if typeof(value) == "string" then
                if #value >= 4000000 then
                    warn("Value is too long")

                    return false
                end

                if not utf8.len(value) then
                    warn("Value is not valid utf8")

                    return false
                end
            elseif typeof(value) ~= "boolean" then
                warn("Value is not a table, number, or string")

                return false
            end
        end
    end

    return true
end

function DataStoreUtils.isTableSafe(p2, p3: table?)
    if typeof(p2) ~= "table" then
        return false
    end

    local v1
    local ok, result = pcall(function()
        v1 = #HttpService:JSONEncode(p2)
    end)

    if not ok then
        warn("Failed to encode to JSON: " .. tostring(result))

        return false
    end

    if (if p3 and p3.maxTotalLength then p3.maxTotalLength else 4194304) <= v1 then
        return false
    end

    return _recurse(p2)
end

function DataStoreUtils.isStringSafe(str: string)
    if typeof(str) ~= "string" or utf8.len(str) == nil or #str > 1000000 then
        return false
    end

    return true
end

return DataStoreUtils
