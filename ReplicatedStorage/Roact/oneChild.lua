local function oneChild(p1)
    if not p1 then
        return nil
    end

    local key, value = next(p1)

    if not value then
        return nil
    end

    if next(p1, key) then
        error("Expected at most child, had more than one child.", 2)
    end

    return value
end

return oneChild
