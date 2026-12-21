local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local SecondTexture = require(ReplicatedStorage.Game.Garage.Customize.SecondTexture)
local getDefaultVehicleModel = require(ReplicatedStorage.Game.getDefaultVehicleModel)
local Texture = require(script.Parent.Texture)

local function GetInstance(p1)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacketForCustomize()
    local defaultVehicleModel = getDefaultVehicleModel(LocalVehiclePacket.Make, LocalVehiclePacket.Type)
    local t1 = {
        Model = defaultVehicleModel,
        Make = LocalVehiclePacket.Make,
        Type = LocalVehiclePacket.Type
    }

    if p1.None then
        SecondTexture(nil, t1)
    else
        SecondTexture(p1, t1)
    end

    return defaultVehicleModel
end

local newTexture = table.clone(Texture)

newTexture.GetInstance = GetInstance

return newTexture
