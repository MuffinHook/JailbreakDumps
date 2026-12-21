local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local C4Consts = require(script.Parent.C4Consts)
local C4Utils = {}

function C4Utils.getDamageRatio(p1: vector, p2: vector, p3: number?)
    if not p3 then
        p3 = C4Consts.BLAST_RADIUS
    end

    return 1 - math.clamp((p2 - p1).Magnitude / p3, 0, 1)
end

function C4Utils.explosionVisual(position)
    local Part = Instance.new("Part")

    Part.Size = Vector3.new(0.1, 0.1, 0.1)
    Part.CanCollide = false
    Part.Anchored = true
    Part.Transparency = 1
    Part.Position = position
    Part.Parent = workspace
    game:GetService("Debris"):AddItem(Part, 5)

    local clone = ReplicatedStorage.Resource.ItemSystem.Projectiles.Explosion:Clone()

    clone.Parent = Part
    task.delay(0.03333333333333333, function()
        clone:Emit(4)
    end)

    local clone2 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Debris:Clone()

    clone2.Parent = Part
    task.delay(0.03333333333333333, function()
        clone2:Emit(50)
    end)

    local clone3 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Smoke:Clone()

    clone3.Parent = Part
    task.delay(0.03333333333333333, function()
        clone3:Emit(3)
    end)

    local clone4 = ReplicatedStorage.Resource.ItemSystem.Projectiles.LandingSmoke:Clone()

    clone4.Enabled = true
    clone4.Parent = Part
    task.delay(5 - clone4.Lifetime.Max, function()
        clone4.Enabled = false
    end)
    Audio.ObjectLocal(Part, 2205008239, {
        Volume = 1
    }).EmitterSize = 20
end

return C4Utils
