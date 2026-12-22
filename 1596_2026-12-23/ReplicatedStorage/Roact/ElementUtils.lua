local Type = require(script.Parent.Type)
local Symbol = require(script.Parent.Symbol)

local function noop()
    return nil
end

local ElementUtils = {}

ElementUtils.UseParentKey = Symbol.named("UseParentKey")

function ElementUtils.iterateElements(p1)
    if Type.of(p1) == Type.Element then
        local v2 = false

        return function(_, _)
            if v2 then
                return nil
            end

            v2 = true

            return ElementUtils.UseParentKey, p1
        end
    end

    local v1 = typeof(p1)

    if p1 == nil or v1 == "boolean" then
        return noop
    end

    if v1 == "table" then
        return pairs(p1)
    end

    error("Invalid elements")
end

function ElementUtils.getElementByKey(p4, p5)
    if p4 == nil or typeof(p4) == "boolean" then
        return nil
    end

    if Type.of(p4) == Type.Element then
        return if p5 == ElementUtils.UseParentKey then p4 else nil
    end

    if typeof(p4) == "table" then
        return p4[p5]
    end

    error("Invalid elements")
end

return ElementUtils
