local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BezierPath = require(ReplicatedStorage.Game.BezierPath)
local positions = {}
local allPositions = {}
local i
local v1 = false

local function gather()
    if v1 then
        return
    end

    v1 = true

    local NodesLanding = workspace:WaitForChild("NodesLanding")

    if NodesLanding then
        for i2 = 1, #NodesLanding:GetChildren() do
            local part = assert(NodesLanding:FindFirstChild(("Node%d"):format(i2)))

            part.CanCollide = false
            part.Transparency = 1
            table.insert(positions, part.Position)
        end
    end

    local NodesTakeoff = workspace:WaitForChild("NodesTakeoff")

    if NodesTakeoff then
        for i2 = 1, #NodesTakeoff:GetChildren() do
            local part = assert(NodesTakeoff:FindFirstChild(("Node%d"):format(i2)))

            part.CanCollide = false
            part.Transparency = 1
            table.insert(allPositions, part.Position)

            if part:FindFirstChild("CloseRobbery") then
                i = i2
            end
        end
    end
end

return {
    GetFlightData = function()
        if not v1 then
            gather()
        end

        assert(#allPositions > 0, "Missing PointsLeave")
        assert(#positions > 0, "Missing PointsEnter")

        local flightData = {}
        local bezierPath = BezierPath.new()

        bezierPath:SetPoints(positions)
        bezierPath:SetNodeOffset(0, 2)
        flightData.PathEnter = bezierPath

        local v2 = bezierPath:ApproximateLength(1000) / 120
        local bezierPath2 = BezierPath.new()

        bezierPath2:SetPoints(allPositions)
        bezierPath2:SetNodeOffset(1, 1)
        flightData.PathLeave = bezierPath2

        local v3 = bezierPath2:ApproximateLength(1000) / 120

        flightData.SeqsLayout = {
            { "SeqEnter", v2 },
            { "SeqNone", 2 },
            { "SeqCargoOpen", 3 },
            { "SeqLoadCrates", 10 },
            { "SeqNone", 10 },
            { "SeqCargoClose", 3 },
            { "SeqLeave", v3 }
        }
        flightData.CloseRobberyIndex = i

        return flightData
    end
}
