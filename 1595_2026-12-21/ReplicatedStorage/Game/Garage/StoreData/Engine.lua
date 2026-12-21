local ReplicatedStorage = game:GetService("ReplicatedStorage")
local items = {
    {
        Name = "Level 1",
        Speed = 0,
        Price = 0,
        Hidden = true
    },
    {
        Name = "Level 2",
        Speed = 0.75,
        Price = 8000,
        Hidden = true
    },
    {
        Name = "Level 3",
        Speed = 1.5,
        Price = 18000,
        Hidden = true
    },
    {
        Name = "Level 4",
        Speed = 2.25,
        Price = 32000,
        Hidden = true
    },
    {
        Name = "Level 5",
        Speed = 3,
        Price = 50000,
        Hidden = true
    }
}

local function GetInstance(p1)
    local child = ReplicatedStorage.Resource.Engine:FindFirstChild(p1.Name)

    if not child then
        error("No Engine named: " .. p1.Name)
    end

    local clone = child:Clone()

    clone.CFrame = CFrame.new(0, 0, 0)

    return clone
end

return {
    Items = items,
    GetInstance = GetInstance,
    Update = function(p2, p3)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.1 - 0.3, 0, 0) * CFrame.new(0, 0, p3.Size.Magnitude)
    end
}
