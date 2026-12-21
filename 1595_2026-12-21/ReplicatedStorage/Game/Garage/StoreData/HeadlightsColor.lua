local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Color = require(script.Parent.Color)
local Paint = require(ReplicatedStorage.Game.Garage.Paint)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)

local function GetInstance(p1)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacketForCustomize()
    local defaultVehicleModel = getDefaultVehicleModel(LocalVehiclePacket.Make, LocalVehiclePacket.Type)
    local Headlights = defaultVehicleModel.Model.Headlights

    Headlights.Transparency = 0
    Headlights.Color = Paint.GetColor(p1.Name)

    return defaultVehicleModel
end

return {
    Items = Color.Items,
    GetInstance = GetInstance,
    Update = function(p2, p3)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, 3.141592653589793 + math.cos(v2) * 0.1, 0) * CFrame.Angles(math.sin(v1) * 0.1 - 0.05, 0, 0) * CFrame.new(
            0,
            0,
            p3.BoundingBox.Size.Magnitude * 0.7
        )
    end
}
