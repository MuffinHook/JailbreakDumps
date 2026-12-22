local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local WindowTint = require(script.Parent.Parent.Customize.WindowTint)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)

return {
    Items = {
        {
            Name = "80",
            Price = 3000,
            Value = 0.8
        },
        {
            Name = "60",
            Price = 3000,
            Value = 0.6
        },
        {
            Name = "40",
            Price = 3000,
            Value = 0.4
        },
        {
            Name = "20",
            Price = 3000,
            Value = 0.2
        },
        {
            Name = "0",
            Value = 0
        }
    },
    GetInstance = function(p1)
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacketForCustomize()
        local defaultVehicleModel = getDefaultVehicleModel(LocalVehiclePacket.Make, LocalVehiclePacket.Type)
        local t1 = {
            Model = defaultVehicleModel,
            Make = LocalVehiclePacket.Make,
            Type = LocalVehiclePacket.Type
        }

        WindowTint(p1, t1)

        return defaultVehicleModel
    end,
    Update = function(p2, p3)
        local v1 = os.clock() / 2
        local v2 = v1 % 6.283185307179586

        p2.CFrame = CFrame.Angles(0, 2.356194490192345 + math.cos(v2) * 0.1, 0) * CFrame.Angles(math.sin(v1) * 0.25 - 0.3, 0, 0) * CFrame.new(
            0,
            0,
            p3.BoundingBox.Size.Magnitude * 0.6
        )
    end
}
