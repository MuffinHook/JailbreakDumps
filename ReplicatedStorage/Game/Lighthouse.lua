local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local CurrentCamera = workspace.CurrentCamera
local Lighthouse = {}

function Lighthouse.Init()
    Binder.new("LighthouseLight", function(lighthouseLight)
        local maid = Maid.new()

        assert(lighthouseLight.PrimaryPart.Name == "Center", "LighthouseLight must have Center as PrimaryPart")
        maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
            local Pivot = lighthouseLight:GetPivot()
            local distance = (CurrentCamera.CFrame.Position - Pivot.Position).Magnitude

            if distance * distance > 1048576 then
                return
            end

            debug.profilebegin("Lighthouse")
            lighthouseLight:PivotTo(Pivot * CFrame.Angles(0, 0.5 * dt, 0))
            debug.profileend()
        end))

        return maid
    end):Start()
end

return Lighthouse
