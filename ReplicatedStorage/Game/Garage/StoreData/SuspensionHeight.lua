local ReplicatedStorage = game:GetService("ReplicatedStorage")
local items = {
    {
        Name = "Slammed",
        Price = 3000,
        Height = -0.5
    },
    {
        Name = "Low",
        Price = 2500,
        Height = -0.25
    },
    {
        Name = "Normal",
        Height = 0,
        Price = 0
    },
    {
        Name = "Raised",
        Price = 2500,
        Height = 0.2
    },
    {
        Name = "High",
        Price = 3000,
        Height = 0.5
    },
    {
        Name = "Monster",
        Price = 5000,
        Height = 1.5
    }
}

local function GetInstance(p1)
    local child = ReplicatedStorage.Resource.Suspension:FindFirstChild(p1.Name)

    if not child then
        error("No Suspension named: " .. p1.Name)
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

        p2.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.5 - 0.2, 0, 0) * CFrame.new(0, 0, p3.Size.Magnitude)
    end
}
