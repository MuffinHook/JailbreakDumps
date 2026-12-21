local CollectionService = game:GetService("CollectionService")
local BinderUtils = {}

function BinderUtils.findFirstAncestor(binder, child)
    assert(type(binder) == "table", "Binder must be binder")
    assert(typeof(child) == "Instance", "Child parameter must be instance")

    local Parent = child.Parent

    while Parent do
        local v1 = binder:Get(Parent)

        if v1 then
            return v1
        end

        Parent = Parent.Parent
    end

    return nil
end

function BinderUtils.findFirstChild(binder, parent)
    assert(type(binder) == "table", "Binder must be binder")
    assert(typeof(parent) == "Instance", "Parent parameter must be instance")

    for _, child in pairs(parent:GetChildren()) do
        local v2 = binder:Get(child)

        if v2 then
            return v2
        end
    end

    return nil
end

function BinderUtils.getChildren(binder, parent)
    assert(type(binder) == "table", "Binder must be binder")
    assert(typeof(parent) == "Instance", "Parent parameter must be instance")

    local children = {}

    for _, child in pairs(parent:GetChildren()) do
        local v3 = binder:Get(child)

        if v3 then
            table.insert(children, v3)
        end
    end

    return children
end

function BinderUtils.mapBinderListToTable(bindersList)
    assert(type(bindersList) == "table", "bindersList must be a table of binders")

    local t1 = {}

    for _, value in pairs(bindersList) do
        t1[value:GetTag()] = value
    end

    return t1
end

function BinderUtils.getMappedFromList(p1, p2)
    local mapped = {}

    for _, value in pairs(p2) do
        for _, tag in pairs(CollectionService:GetTags(value)) do
            local v4 = p1[tag]

            if v4 then
                local v5 = v4:Get(value)

                if v5 then
                    table.insert(mapped, v5)
                end
            end
        end
    end

    return mapped
end

function BinderUtils.getChildrenOfBinders(bindersList, parent)
    assert(type(bindersList) == "table", "bindersList must be a table of binders")
    assert(typeof(parent) == "Instance", "Parent parameter must be instance")

    local v6 = BinderUtils.mapBinderListToTable(bindersList)

    return BinderUtils.getMappedFromList(v6, parent:GetChildren())
end

function BinderUtils.getLinkedChildren(p3, name, parent)
    local seen = {}
    local linkedChildren = {}

    for _, child in pairs(parent:GetChildren()) do
        if child.Name == name and child:IsA("ObjectValue") and child.Value then
            local linkedChild = p3:Get(child.Value)

            if linkedChild then
                if not seen[linkedChild] then
                    seen[linkedChild] = true
                    table.insert(linkedChildren, linkedChild)
                else
                    warn(("[BinderUtils.getLinkedChildren] - Double linked children at %q"):format(child:GetFullName()))
                end
            end
        end
    end

    return linkedChildren
end

function BinderUtils.getDescendants(binder, parent)
    assert(type(binder) == "table", "Binder must be binder")
    assert(typeof(parent) == "Instance", "Parent parameter must be instance")

    local descendants = {}

    for _, descendant in pairs(parent:GetDescendants()) do
        local v7 = binder:Get(descendant)

        if v7 then
            table.insert(descendants, v7)
        end
    end

    return descendants
end

BinderUtils.promiseBoundClass = require(script.Parent.promiseBoundClass)

return BinderUtils
