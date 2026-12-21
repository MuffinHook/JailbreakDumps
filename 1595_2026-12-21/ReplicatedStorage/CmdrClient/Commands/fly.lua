local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Game.VehicleSystem)
require(ReplicatedStorage.Vehicle.VehicleUtils)
local connection

return {
    Name = "fly",
    Description = "Fly (good for cars)",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "integer",
            Name = "Speed",
            Description = "Fly speed (0 = off)"
        }
    },
    ClientRun = function(_, p2)
        if connection then
            connection:Disconnect()
            connection = nil
        end

        if p2 <= 0 then
            return "Off"
        end

        local GetMoveVector
        local PlayerModule = Players.LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5)

        if PlayerModule then
            local ControlModule = PlayerModule:WaitForChild("ControlModule", 5)

            if ControlModule then
                ControlModule = require(ControlModule)
                GetMoveVector = function()
                    return ControlModule:GetMoveVector()
                end
            end
        end

        if not GetMoveVector then
            return "Fail"
        end

        connection = RunService.Heartbeat:Connect(function(dt)
            local MoveVector = GetMoveVector()
            local _CFrame = workspace.CurrentCamera.CFrame
            local PrimaryPart = Players.LocalPlayer.Character.PrimaryPart
            local Unit = _CFrame.RightVector * MoveVector.X + _CFrame.LookVector * -MoveVector.Z

            if Unit.Magnitude > 0 then
                Unit = Unit.Unit
            end

            local v1 = PrimaryPart.Position + Unit * p2 * dt

            PrimaryPart.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            PrimaryPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
            PrimaryPart.CFrame = CFrame.new(v1, v1 + _CFrame.LookVector)
        end)

        return "Done"
    end
}
