local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local Color = require(script.Parent.Color)
local BodyColor = require(ReplicatedStorage.Game.Garage.Customize.BodyColor)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)

local function GetInstance(p1)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacketForCustomize()
    local defaultVehicleModel = getDefaultVehicleModel(LocalVehiclePacket.Make, LocalVehiclePacket.Type)

    defaultVehicleModel:FindFirstChild("Body", true).TextureID = ""

    local t1 = {
        Model = defaultVehicleModel,
        Make = LocalVehiclePacket.Make,
        Type = LocalVehiclePacket.Type
    }

    if p1.None then
        BodyColor(nil, t1)
    else
        BodyColor(p1, t1)
    end

    return defaultVehicleModel
end

return {
    Items = Color.Items,
    GetInstance = GetInstance,
    Update = function(p2, model)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, v2, 0) * CFrame.Angles(math.sin(v1) * 0.25 - 0.3, 0, 0) * CFrame.new(
            0,
            0,
            model:GetExtentsSize().Magnitude * 0.6
        )
    end
}
