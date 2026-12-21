local Utilities = {}

function Utilities.isStringNullOrEmpty(_, p2)
    return not p2 or #p2 == 0
end

function Utilities.stringArrayContainsString(_, list, p4)
    if #list == 0 then
        return false
    end

    for _, value in ipairs(list) do
        if value == p4 then
            return true
        end
    end

    return false
end

function Utilities.copyTable(self, p6)
    local t1 = {}

    for key, value in pairs(p6) do
        if typeof(value) == "table" then
            t1[key] = self:copyTable(value)
        else
            t1[key] = value
        end
    end

    return t1
end

return Utilities
