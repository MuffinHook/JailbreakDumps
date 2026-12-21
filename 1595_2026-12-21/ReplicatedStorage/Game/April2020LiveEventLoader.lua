local ReplicatedStorage = game:GetService("ReplicatedStorage")
local v1
local v2 = false

local function Check()
    local April2020LiveEvent = ReplicatedStorage.Resource:FindFirstChild("April2020LiveEvent")

    if April2020LiveEvent ~= nil then
        v2 = true

        local April2020LiveEvent2 = April2020LiveEvent:WaitForChild("April2020LiveEvent")

        wait(0.1)
        require(April2020LiveEvent2).Init(v1)
        v1 = nil
        print("Loaded april 2020 live event")
    end
end

local function Launch()
    while v2 == false do
        local ok, result = pcall(Check)

        if not ok then
            warn(result)
        end

        wait(1)
    end
end

return {
    Init = function(p1)
        v1 = p1
        spawn(Launch)
    end
}
