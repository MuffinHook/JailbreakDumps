local Customize = {}
local t1 = {}

for _, child in next, script:GetChildren() do
    t1[child.Name] = require(child)
end

local t2 = {}

for _, child in script.Parent:FindFirstChild("Category"):GetChildren() do
    t2[child.Name] = require(child)
end

function Customize.Apply(p1, key, p2, p3, p4)
    local v1 = t1[key]

    if v1 == nil then
        error("No category function exists on server for: " .. key)
    end

    return v1(p1, p2, p3, p4)
end

function Customize.ApplyAll(p5, p6, p7)
    for key in next, t1 do
        local v2 = p5[key]
        local v3 = t2[key]

        if not v3 or v3(p6) then
            Customize.Apply(v2, key, p6, p7)
        end
    end

    return true
end

return Customize
