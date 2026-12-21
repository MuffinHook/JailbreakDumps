local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PaintUtils = {}

function PaintUtils.drill(instance, vehiclePath)
    local t1 = {}

    for i, value in ipairs(vehiclePath) do
        t1[i] = value
    end

    while instance and #t1 > 0 do
        instance = instance:FindFirstChild(table.remove(t1))
    end

    return instance
end

function PaintUtils.getVehiclePath(p1)
    local current = p1
    local vehiclePath = { p1.Name }

    while not current:FindFirstChild("BoundingBox") do
        current = current.Parent

        if not current then
            warn(table.concat(vehiclePath, "."))
            error("getVehiclePath failed, reached nil")
        end

        table.insert(vehiclePath, current.Name)
    end

    return vehiclePath
end

function PaintUtils.GetDefaultVehiclePart(p2)
    local vehiclePath = PaintUtils.getVehiclePath(p2)

    if RunService:IsServer() then
        return PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Vehicles"), vehiclePath)
            or PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Plane"), vehiclePath)
            or PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Boat"), vehiclePath)
            or PaintUtils.drill(game:GetService("ServerStorage").Resource:FindFirstChild("ServerVehicles"), vehiclePath)
    end

    return PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Vehicles"), vehiclePath)
        or PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Plane"), vehiclePath)
        or PaintUtils.drill(ReplicatedStorage.Resource:FindFirstChild("Boat"), vehiclePath)
end

return PaintUtils
