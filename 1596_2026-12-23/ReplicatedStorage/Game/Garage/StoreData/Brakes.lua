local ReplicatedStorage = game:GetService("ReplicatedStorage")
local items = {
    {
        Name = "Level 1",
        Price = 0,
        Amount = 0
    },
    {
        Name = "Level 2",
        Price = 2000,
        Amount = 2.5
    },
    {
        Name = "Level 3",
        Price = 4500,
        Amount = 5
    }
}

local function GetInstance(p1)
    local child = ReplicatedStorage.Resource.Brakes:FindFirstChild(p1.Name)

    if not child then
        error("No Brakes named: " .. p1.Name)
    end

    local clone = child:Clone()

    clone.PrimaryPart = clone.Center
    clone:SetPrimaryPartCFrame(CFrame.new() * CFrame.Angles(1.5707963267948966, 0, 0))

    return clone
end

return {
    Items = items,
    GetInstance = GetInstance,
    Update = function(p2, _)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.5 - 0.2, 0, 0) * CFrame.new(0, 0, 10)
    end
}
