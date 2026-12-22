local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Maid = require(ReplicatedStorage.Std.Maid)
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local SnowballProjectile = {}

local function getLaunchDrop(player, p1: number)
    local model = player and player.Character
    local humanoid = model and model:FindFirstChildOfClass("Humanoid")
    local v1 = model and model.PrimaryPart

    if humanoid and v1 then
        return humanoid.HipHeight + v1.Size.Y / 2 - p1
    end

    return 2.5
end

function SnowballProjectile.throw(player, cframe: CFrame)
    local Snowball = ReplicatedStorage.Resource:FindFirstChild("Snowball")

    if not Snowball then
        return
    end

    local Unit = cframe.LookVector * Vector3.new(1, 0, 1)

    if Unit.Magnitude < 0.001 then
        return
    end

    Unit = Unit.Unit

    local maid = Maid.new()
    local clone = Snowball:Clone()

    maid:GiveTask(clone)

    local v2 = clone:FindFirstChildWhichIsA("ParticleEmitter", true)
    local v3 = clone.Size.Y / 2
    local model = player and player.Character
    local humanoid = model and model:FindFirstChildOfClass("Humanoid")
    local v4 = model and model.PrimaryPart
    local v5 = if humanoid and v4 then humanoid.HipHeight + v4.Size.Y / 2 - v3 else 2.5
    local v6 = (workspace.Gravity * 0.3333333333333333 * 0.3333333333333333 / 2 - v5) / 0.3333333333333333

    clone.Anchored = false
    clone.CanCollide = true
    clone.CollisionGroup = DestructibleConsts.DESTRUCTIBLE_COLLISION_GROUP_NAME
    clone.CFrame = CFrame.new(cframe.Position + Unit * 2)
    clone.Parent = workspace
    clone.AssemblyLinearVelocity = Unit * 30 + Vector3.new(0, 1, 0) * v6

    local v7 = player and player.Character
    local v8 = false

    maid:GiveTask(clone.Touched:Connect(function(hit)
        if v8 then
            return
        end

        local Model = hit:FindFirstAncestorOfClass("Model")

        if not Model or Model == v7 or not Players:GetPlayerFromCharacter(Model) then
            return
        end

        v8 = true

        if v2 then
            v2:Emit(1)
        end

        clone.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        clone.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end))

    local startTime = os.clock()

    maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        if os.clock() - startTime < 0.3333333333333333 then
            return
        end

        local v9 = math.exp(-2 * dt)
        local AssemblyLinearVelocity = clone.AssemblyLinearVelocity

        clone.AssemblyLinearVelocity = Vector3.new(
            AssemblyLinearVelocity.X * v9,
            AssemblyLinearVelocity.Y,
            AssemblyLinearVelocity.Z * v9
        )
        clone.AssemblyAngularVelocity *= v9
    end))
    task.delay(1, function()
        TweenService:Create(clone, TweenInfo.new(0.5), {
            Transparency = 1
        }):Play()
    end)
    task.delay(1.5, function()
        maid:DoCleaning()
    end)
end

return SnowballProjectile
