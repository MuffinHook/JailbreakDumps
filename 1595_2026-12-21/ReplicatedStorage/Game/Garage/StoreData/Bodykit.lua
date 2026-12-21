local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BodykitData = require(ReplicatedStorage.Game.Garage.BodykitData)
local items = {
    {
        Name = "None",
        None = true,
        Price = 0
    }
}

for make, value in pairs(BodykitData) do
    for _, v1 in ipairs(value) do
        table.insert(items, {
            NoTrade = true,
            Name = v1.Name,
            Mesh = v1.Mesh,
            Make = make,
            Makes = {
                [make] = true
            },
            Default = v1.Default,
            Price = v1.Price
        })
    end
end

local function GetItemByName(name)
    for _, item in ipairs(items) do
        if item.Name == name then
            return item
        end
    end

    return nil
end

local function GetInstance(p1)
    if p1.None then
        local Part = Instance.new("Part")

        Part.Transparency = 1
        Part.Anchored = true
        Part.CFrame = CFrame.new(0, 0, 0)

        return Part
    end

    local child = ReplicatedStorage.Resource.Bodykit:FindFirstChild(p1.Mesh)

    assert(child, "No Bodykit mesh named: " .. tostring(p1.Mesh))

    local clone = child:Clone()

    clone.Anchored = true
    clone.CanCollide = false
    clone.CFrame = CFrame.new(0, 0, 0)

    return clone
end

return {
    Items = items,
    GetItemByName = GetItemByName,
    GetInstance = GetInstance,
    Update = function(p2, p3)
        local v2 = os.clock() / 2
        local v3 = v2 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, v3, 0) * CFrame.Angles(math.sin(v2) * 0.5, 0, 0) * CFrame.new(0, 0, p3.Size.Magnitude * 0.707)
    end
}
