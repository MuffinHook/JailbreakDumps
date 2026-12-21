local Pool = {}

Pool.__index = Pool

function Pool.new(getInst, destroyInst)
    local self = {}

    setmetatable(self, Pool)
    self._pool = {}
    self._getInst = getInst
    self._destroyInst = destroyInst

    return self
end

function Pool.Get(self)
    if #self._pool > 0 then
        return table.remove(self._pool)
    end

    return self._getInst()
end

function Pool.Populate(self, count)
    for _ = 1, count do
        self:Free((self._getInst()))
    end
end

function Pool.Free(self, p4)
    table.insert(self._pool, p4)
end

function Pool.Destroy(self)
    for _, value in ipairs(self._pool) do
        self._destroyInst(value)
    end

    self._pool = nil
end

return Pool
