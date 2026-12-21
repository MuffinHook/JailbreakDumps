local MilitaryTurretBinder = require(script.Parent.MilitaryTurretBinder)
local MilitaryTurretSystem = {}

function MilitaryTurretSystem.init(p1)
    local Event = p1.Event

    MilitaryTurretBinder:GetClassAddedSignal():Connect(function(militaryTurret)
        militaryTurret._maid:GiveTask(militaryTurret.onBulletHit:Connect(function(p2)
            -- decoded: "ko2maboo"
            Event:FireServer(
                "k" .. "" .. ("nm2oh"):sub(2, 4):reverse() .. "" .. "" .. ("sxobaxjx2"):sub(3, 5):reverse() .. "" .. "o",
                p2,
                "Shot"
            )
        end))
    end)
    MilitaryTurretBinder:Start()
end

return MilitaryTurretSystem
