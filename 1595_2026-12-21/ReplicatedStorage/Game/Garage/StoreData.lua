local RunService = game:GetService("RunService")
local t1 = {}
local seen = {}

for _, child in script:GetChildren() do
    seen[child.Name] = false
end

local function GetCategoryByName(name: string)
    assert(name)

    if not seen[name] then
        local child = script:FindFirstChild(name)

        if not child then
            print(("No category module: %s"):format(name))
            error("No category module")
        end

        t1[name] = require(child)
        seen[name] = true
    end

    return t1[name]
end

local function GetItemByName(p1, name)
    assert(p1)
    assert(name)

    local Category = GetCategoryByName(p1)

    if Category then
        assert(Category, p1)

        if Category.GetItemByName then
            return Category.GetItemByName(name)
        end

        for _, v2 in if Category.GetItems then Category.GetItems() else Category.Items do
            if v2.Name == name then
                return v2
            end
        end
    end

    local v1 = ("No CategoryName/ItemName: %s/%s"):format(p1, name)

    if RunService:IsServer() then
        warn(v1)
    end

    return nil
end

return {
    GetCategoryByName = GetCategoryByName,
    GetItemByName = GetItemByName,
    GetMapFromSelection = function(names)
        assert(names)

        local map = {}

        for key, name in pairs(names) do
            map[key] = GetItemByName(key, name)
        end

        return map
    end
}
