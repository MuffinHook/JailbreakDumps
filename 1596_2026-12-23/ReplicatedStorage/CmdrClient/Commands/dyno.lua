game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Game.VehicleSystem)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local connection

return {
    Name = "dyno",
    Description = "Dyno test a car!",
    Group = "DefaultAdmin",
    Args = {},
    ClientRun = function(_, _, _)
        local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

        if not LocalVehiclePacket then
            return "No vehicle found!"
        end

        local Model = LocalVehiclePacket.Model

        if LocalVehiclePacket.Type ~= "Chassis" then
            return "Chassis not supported!"
        end

        if connection then
            connection:Disconnect()
            connection = nil

            return "Disabled dyno."
        end

        local Pivot = Model:GetPivot()

        connection = RunService.Heartbeat:Connect(function()
            if not VehicleUtils.GetLocalVehiclePacket() then
                connection:Disconnect()
                connection = nil
            else
                Model:PivotTo(Pivot)
            end
        end)

        return "Enabled dyno."
    end
}
