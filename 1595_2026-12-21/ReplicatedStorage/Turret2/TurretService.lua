local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Turret = require(script.Parent.Turret)
local TurretConsts = require(script.Parent.TurretConsts)
local Binder = require(ReplicatedStorage.Std.Binder)
local TurretService = {}

function TurretService.init()
    local Turret2 = Binder.new("Turret2", Turret)

    Turret2:GetClassAddedSignal():Connect(function(turret2)
        local targetPtr = turret2.Model:FindFirstChild(TurretConsts.TARGET_PTR_NAME)

        turret2.Maid:GiveTask(RunService.Heartbeat:Connect(function()
            if targetPtr.Value then
                local Value = targetPtr.Value

                assert(Value:IsA("BasePart"))
                turret2:PointAt(Value.Position)
            else
                turret2:PointAt()
            end

            turret2:Update()
        end))
        turret2.Maid:GiveTask(turret2.onLocalPlayerHit:Connect(function()
            local reportHitRemote = turret2.Model:FindFirstChild(TurretConsts.REPORT_HIT_REMOTE_NAME)

            assert(reportHitRemote)
            reportHitRemote:FireServer()
        end))
    end)
    Turret2:Start()
end

return TurretService
