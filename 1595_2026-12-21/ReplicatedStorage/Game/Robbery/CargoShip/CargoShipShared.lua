local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BezierPath = require(ReplicatedStorage.Game.BezierPath)
local CargoShipShared = {}

CargoShipShared.Speed = 50

function CargoShipShared.GetPath()
    local closeRobberyIndex
    local PathCargoShip = workspace:WaitForChild("PathCargoShip")
    local positions = {}

    for i = 1, #PathCargoShip:GetChildren() do
        local part = assert(PathCargoShip:FindFirstChild(("Node%d"):format(i)))

        part.CanCollide = false
        part.Transparency = 1
        table.insert(positions, part.Position)

        if part:FindFirstChild("CloseRobbery") then
            closeRobberyIndex = i
        end
    end

    local bezierPath = BezierPath.new()

    bezierPath:SetPoints(positions)
    bezierPath:SetNodeOffset(0, 1)
    bezierPath.ApproxLength = bezierPath:ApproximateLength(1000)
    bezierPath.ApproxLengthTraveled = 0
    bezierPath.CloseRobberyIndex = closeRobberyIndex

    return bezierPath
end

return CargoShipShared
