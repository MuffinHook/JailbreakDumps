local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BulletEmitter = require(ReplicatedStorage.Game.ItemSystem.BulletEmitter)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Spring = require(ReplicatedStorage.Std.Spring)
local Audio = require(ReplicatedStorage.Std.Audio)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Interval = require(ReplicatedStorage.Std.Interval)
local RunService = game:GetService("RunService")
require(ReplicatedStorage.Clan.ClanUtils)

local function randomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local function offsetLookAtTarget(p1, p2, _, x, y, z)
    if x == 0 or y == 0 or z == 0 then
        return 0, 0
    end

    local v1 = x * x + z * z
    local v2 = (z < 0 and math.atan(x / z) or 3.141592653589793 - math.atan(-x / z)) + (p1 * p1 < v1
        and math.asin(p1 / v1 ^ 0.5) or math.asin(v1 ^ 0.5 / p1))
    local v3 = math.cos(v2)
    local v4 = math.sin(v2)
    local v5 = x * v3 - z * v4

    z = z * v3 + x * v4
    x = v5

    local v6 = y * y + z * z

    return v2, (z < 0 and math.atan(-y / z) or math.atan(y / z)) - (p2 * p2 < v6 and math.asin(p2 / v6 ^ 0.5) or math.asin(v6 ^ 0.5 / p2))
end

local function shortAngleDist(p4, p5)
    local v7 = (p5 - p4) % 6.283185307179586

    return 2 * v7 % 6.283185307179586 - v7
end

local function getNearestPlayer(position, p6)
    local v8 = p6 or (1/0)
    local nearestPlayer

    for _, player in ipairs(Players:GetPlayers()) do
        local rootPart = PlayerUtils.getRootPart(player)

        if rootPart then
            local distance = (rootPart.Position - position).Magnitude

            if distance < v8 then
                v8 = distance
                nearestPlayer = player
            end
        end
    end

    return nearestPlayer
end

local function getNearestOpp(home, position, p7)
    local v9 = p7 or (1/0)
    local nearestOpp

    for _, player in Players:GetPlayers() do
        if not home:HasPermissionToEnter(player) then
            local humanoid = PlayerUtils.getHumanoid(player)

            if humanoid and humanoid.Health > 0 then
                local RootPart = humanoid.RootPart

                if RootPart then
                    local distance = (RootPart.Position - position).Magnitude

                    if distance < v9 then
                        v9 = distance
                        nearestOpp = player
                    end
                end
            end
        end
    end

    return nearestOpp
end

local _ = {
    bullet_impact_bass = 2837091387,
    reload = 6602025903,
    shoot = 6602025330,
    detected = 6602024939,
    motor = 6602024532
}
local Event
local Turret = {}

function Turret.init(p8)
    Event = p8.Event
end

function Turret.setup(p9)
    local _obj = p9._obj
    local t1 = {}
    local n1 = 0
    local n2 = 0
    local spring = Spring.new(n1, 0, 0.6, 15)
    local spring2 = Spring.new(n2, 0, 0.6, 15)
    local spring3 = Spring.new(0, 0, 0.7, 70)
    local bulletEmitter = BulletEmitter.new(true)

    bulletEmitter.IgnoreList = assert(t1)
    bulletEmitter.LifeSpan = 1
    bulletEmitter.IgnoreLocalPlayer = false
    bulletEmitter.ShieldBlockPct = 0.5
    bulletEmitter.GravityVector = Vector3.new(0, -49.05, 0)
    p9._maid:GiveTask(bulletEmitter.OnLocalHitPlayer:Connect(function(p10)
        local Player = Players:GetPlayerFromCharacter(p10.Parent)

        if not Player then
            return
        end

        if Player == LocalPlayer then
            local Home = p9:GetHome()

            if not (Home and Home:HasPermissionToEnter(Player)) then
                -- decoded: "l5as3lze"
                Event:FireServer(
                    "l" .. ("c8455b9w"):sub(5, 5):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("hhyagj5"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("e45l3stod4"):sub(4, 6):reverse():reverse():reverse() .. "" .. "ze",
                    3,
                    "Shot"
                )
            end
        end

        Audio.ObjectLocal(p10.RootPart, 2837091387, {
            Volume = 1
        })
    end))

    local lastTime = os.clock()

    local function updateRotation(position)
        local now = os.clock()
        local dt = now - lastTime

        lastTime = now

        local _CFrame = _obj.Pivot.CFrame
        local localPoint = _CFrame:PointToObjectSpace(position)
        local v11, v16 = offsetLookAtTarget(
            0.3935546875,
            1.7648589611053467,
            nil,
            localPoint.x,
            localPoint.y,
            localPoint.z
        )

        n1 = v16

        local v12 = (v11 - n2) % 6.283185307179586

        n2 += math.clamp(2 * v12 % 6.283185307179586 - v12, -2.5132741228718345 * dt, 2.5132741228718345 * dt)

        local v13 = spring:SetTarget(n1)
        local v14 = spring2:SetTarget(n2)
        local v15 = spring3:Update()

        _obj.Top:SetPrimaryPartCFrame(_CFrame * CFrame.Angles(0, v14, 0) * CFrame.Angles(v13, 0, 0) * CFrame.new(0, 0, v15))
    end

    p9._maid:GiveTask(bulletEmitter)

    local function fire()
        local CFrame = _obj.Top.Tip.CFrame

        bulletEmitter:Emit(
            CFrame.p,
            CFrame.LookVector + Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit * 0.01,
            300
        )
        spring3:Accelerate(40)
        Audio.ObjectLocal(_obj.Top.Tip, 6602025330, {
            Volume = 0.5
        })
    end

    local sound = Audio.ObjectLocal(_obj.Pivot, 6602024532, {
        Looped = true,
        DoNotPlay = true,
        Volume = 0.3
    })
    local n3 = 20
    local lastTime2 = os.clock()
    local Position
    local lastTime3 = os.clock()

    p9._maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local rootPart = PlayerUtils.getRootPart(LocalPlayer)

        if not rootPart or (rootPart.Position - p9._obj.PrimaryPart.Position).Magnitude > 128 then
            return
        end

        bulletEmitter:Update()

        local Position2, Parent
        local Home = p9:GetHome()
        local OwnerId = Home:GetOwnerId()

        if not p9:GetGhosted() and not p9:IsBeingDragged() then
            if OwnerId then
                local nearestOpp = getNearestOpp(Home, p9._obj.PrimaryPart.Position, 64)

                if nearestOpp then
                    local rootPart = PlayerUtils.getRootPart(nearestOpp)

                    Parent = rootPart.Parent
                    Position2 = rootPart.Position
                end
            else
                local nearestPlayer = getNearestPlayer(p9._obj.PrimaryPart.Position, 64)

                if nearestPlayer then
                    local rootPart = PlayerUtils.getRootPart(nearestPlayer)

                    Parent = rootPart.Parent
                    Position2 = rootPart.Position
                end
            end
        end

        if Position2 then
            local TipPosition = _obj.Top.Tip.Position
            local v17 = Position2 - TipPosition
            local hit, position = RayCast.RayIgnoreNonCollide(TipPosition, v17.Unit, v17.Magnitude, _obj)

            if (position - Position2).Magnitude > 1 and (not Parent or hit and not hit:IsDescendantOf(Parent)) then
                Position2 = nil
            end
        end

        if Position2 then
            if not Position then
                if not sound.IsPlaying then
                    sound:Play()
                end

                if now - lastTime3 > 2 then
                    lastTime3 = now
                    Audio.ObjectLocal(_obj.Pivot, 6602024939, {
                        Volume = 1
                    })
                    lastTime2 = now + 0.5
                end
            end

            updateRotation(Position2)

            if now - lastTime2 > 0.1 then
                lastTime2 = now

                if n3 > 0 then
                    n3 -= 1
                    fire()
                else
                    lastTime2 = now + 3
                    n3 = 20
                    Audio.ObjectLocal(_obj.Pivot, 6602025903, {
                        Volume = 1
                    })
                end
            end
        end

        if not Position2 and Position and sound.IsPlaying then
            sound:Stop()
        end

        Position = Position2
    end))

    local v10 = false

    p9._maid:GiveTask(Interval.every(0.5):Connect(function()
        v10 = not v10
        _obj.Top.Light.Color = v10 and Color3.new(0, 1, 0) or Color3.new(1, 0, 0)
    end))
end

return Turret
