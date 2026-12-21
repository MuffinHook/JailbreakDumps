local PartUtils = {}

function PartUtils.setAnchored(root, anchored: boolean)
    return PartUtils.setProperty(root, "Anchored", anchored)
end

function PartUtils.setCanCollide(root, canCollide: boolean)
    return PartUtils.setProperty(root, "CanCollide", canCollide)
end

function PartUtils.setCanQuery(root, canQuery: boolean)
    return PartUtils.setProperty(root, "CanQuery", canQuery)
end

function PartUtils.setCanTouch(root, canTouch: boolean)
    return PartUtils.setProperty(root, "CanTouch", canTouch)
end

function PartUtils.setProperty(root, p1: string, p2)
    assert(root ~= nil, "missing root")

    if root:IsA("BasePart") then
        root[p1] = p2
    end

    for _, descendant in ipairs(root:GetDescendants()) do
        if descendant:IsA("BasePart") then
            descendant[p1] = p2
        end
    end
end

local t1 = {}

function PartUtils.setPropertyWithRollback(instance, p3: string, p4)
    local t2 = {}

    if instance:IsA("BasePart") then
        t2[instance] = if instance[p3] == nil then t1 else instance[p3]
        instance[p3] = p4
    end

    for _, descendant in ipairs(instance:GetDescendants()) do
        if descendant:IsA("BasePart") then
            t2[descendant] = if descendant[p3] == nil then t1 else descendant[p3]
            descendant[p3] = p4
        end
    end

    return function()
        for key, value in t2 do
            if value == t1 then
                key[p3] = nil
            else
                key[p3] = value
            end
        end
    end
end

return PartUtils
