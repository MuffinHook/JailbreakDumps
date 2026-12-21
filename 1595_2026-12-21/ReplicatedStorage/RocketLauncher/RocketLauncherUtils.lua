local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local RocketLauncherConsts = require(script.Parent.RocketLauncherConsts)
local RocketLauncherUtils = {}
local _ = {
    explosion_large_02 = 2205008239
}

function RocketLauncherUtils.getMissileItemPoolObj(p1)
    assert(typeof(p1) == "Instance")

    return p1:FindFirstChild(RocketLauncherConsts.MISSILE_OBJ_POOL_NAME)
end

function RocketLauncherUtils.explodeAt(position)
    assert(position)

    local Part = Instance.new("Part")

    Part.Size = Vector3.new(0.1, 0.1, 0.1)
    Part.CanCollide = false
    Part.Anchored = true
    Part.Transparency = 1
    Part.Position = position
    Part.Parent = workspace

    local clone = ReplicatedStorage.Resource.ItemSystem.Projectiles.Explosion:Clone()

    clone.Parent = Part
    clone:Emit(4)

    local clone2 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Debris:Clone()

    clone2.Parent = Part
    clone2:Emit(50)

    local clone3 = ReplicatedStorage.Resource.ItemSystem.Projectiles.Smoke:Clone()

    clone3.Parent = Part
    clone3:Emit(3)

    local clone4 = ReplicatedStorage.Resource.ItemSystem.Projectiles.LandingSmoke:Clone()

    clone4.Enabled = true
    clone4.Parent = Part
    delay(10 - clone4.Lifetime.Max, function()
        clone4.Enabled = false
    end)
    game.Debris:AddItem(Part, 10)
    Audio.ObjectLocal(Part, 2205008239, {
        Volume = 1
    }).EmitterSize = 20
end

return RocketLauncherUtils
