local MilitaryTurretBinder = require(script.Parent.MilitaryTurretBinder)
local MilitaryTurretSystem = {}

function MilitaryTurretSystem.init(p1)
    local Event = p1.Event

    MilitaryTurretBinder:GetClassAddedSignal():Connect(function(militaryTurret)
        militaryTurret._maid:GiveTask(militaryTurret.onBulletHit:Connect(function(p2)
            -- decoded: "l5as3lze"
            Event:FireServer(
                "l" .. ("z25pjor"):sub(3, 3):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("qaulg"):sub(2, 2):reverse():reverse():reverse() .. "" .. "s3lze",
                p2,
                "Shot"
            )
        end))
    end)
    MilitaryTurretBinder:Start()
end

return MilitaryTurretSystem
