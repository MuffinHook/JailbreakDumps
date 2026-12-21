local t1 = {}

function t1.__index(self, key)
    if t1[key] then
        return t1[key]
    end

    if self._map[key] then
        return self._map[key]
    end

    error(("Enum does not contain item: `%s`"):format(key))
end

function t1.GetEnumItems(self)
    return self._array
end

function t1.GetValueFromEnum(self, enum)
    return self._array[enum]
end

function t1.__iter(self)
    error("Cannot iter enum")

    return next, self._map
end

return function(array)
    local self = {}

    self._array = array
    self._map = {}

    for key, value in array do
        self._map[value] = key
    end

    table.freeze(self._map)

    if not table.isfrozen(self._array) then
        table.freeze(self._array)
    end

    setmetatable(self, t1)
    table.freeze(self)

    return self
end
