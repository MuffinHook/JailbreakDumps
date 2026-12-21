local OwnedPartUtils = {}

function OwnedPartUtils.getAll(p1, p2)
    assert(p1 ~= nil)
    assert(p2 ~= nil)

    local all = {}

    for _, value in ipairs(p1:GetAll()) do
        if value:GetOwner() == p2 then
            table.insert(all, value)
        end
    end

    return all
end

function OwnedPartUtils.getPool(p3, p4)
    assert(p3 ~= nil)
    assert(p4 ~= nil)

    local pool = {}

    for _, value in ipairs(p3:GetAll()) do
        if value:GetOwner() == p4 and value:IsInPool() then
            table.insert(pool, value)
        end
    end

    return pool
end

function OwnedPartUtils.cleanPool(p5, p6)
    local pool = OwnedPartUtils.getPool(p5, p6)

    print(("removing %d items from pool %s"):format(#pool, p6.Name))

    for _, value in ipairs(pool) do
        value._obj:Destroy()
    end
end

return OwnedPartUtils
