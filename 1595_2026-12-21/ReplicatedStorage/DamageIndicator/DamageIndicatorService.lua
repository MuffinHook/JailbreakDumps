local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local AccelTween = require(ReplicatedStorage.Std.AccelTween)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Signal = require(ReplicatedStorage.Std.Signal)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local CurrentCamera = workspace.CurrentCamera
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local DamageIndicatorService = {}

DamageIndicatorService.list = {}
DamageIndicatorService.onForceUpdate = Signal.new()

function DamageIndicatorService.add(p1)
    p1.key = p1.key or tostring(math.random() * 10000)
    p1.key = "damageIndicator_" .. p1.key
    p1.bornAt = os.clock()
    p1.strength = p1.strength or 1
    assert(p1.strength > 0 and p1.strength <= 1, "strength must be (0, 1]")
    p1.lifetime = p1.lifetime or 1
    p1.color = p1.color or Color3.new(1, 0, 0)

    local v1

    for i = 1, #DamageIndicatorService.list do
        local v3 = DamageIndicatorService.list[i]

        if v3.key == p1.key then
            v1 = v3
            break
        end
    end

    if v1 then
        v1.bornAt = p1.bornAt
        v1.lifetime = p1.lifetime
        v1.strength = p1.strength
        v1.worldPosition = p1.worldPosition

        return
    end

    p1.angle, p1.updateAngle = Roact.createBinding(0)
    p1.transparency, p1.updateTransparency = Roact.createBinding(0)
    table.insert(DamageIndicatorService.list, p1)

    local accelTween = AccelTween.new()

    accelTween.a = 10
    accelTween.p = 0
    accelTween.t = 1

    local rtime = accelTween.rtime

    accelTween.a = 500
    accelTween.p = 1
    accelTween.t = 0

    local remove

    local function getAngle()
        local localPoint = CurrentCamera.CFrame:PointToObjectSpace(p1.worldPosition)

        return (math.atan2(-localPoint.x, -localPoint.z))
    end

    local localPoint = CurrentCamera.CFrame:PointToObjectSpace(p1.worldPosition)
    local angle = math.atan2(-localPoint.x, -localPoint.z)

    local function update()
        local bornAt = p1.bornAt
        local localPoint = CurrentCamera.CFrame:PointToObjectSpace(p1.worldPosition)
        local angle2 = math.atan2(-localPoint.x, -localPoint.z)

        angle += GeomUtils.shortAngleDist(angle, angle2) / 5
        p1.updateAngle(-1.5707963267948966 - angle)

        local v4 = 1 - p1.strength
        local p = accelTween.p

        p1.updateTransparency(v4 * (1 - p) + 1 * p)

        local now = os.clock()

        if now - bornAt > p1.lifetime - rtime then
            if accelTween.t ~= 1 then
                accelTween.a = 10
                accelTween.v = 0
                accelTween.t = 1
            end
        elseif accelTween.t ~= 0 then
            accelTween.a = 500
            accelTween.v = 0
            accelTween.t = 0
        end

        if now - bornAt > p1.lifetime then
            remove()
        end
    end

    update()

    local connection = RunService.Heartbeat:Connect(update)

    DamageIndicatorService.onForceUpdate:Fire()

    local t1 = {}

    t1.name = p1.key
    t1.worldPosition = p1.worldPosition
    t1.flash = false
    t1.color, t1.updateColor = Roact.createBinding(Color3.new(1, 0, 0))

    local v2 = MinimapService.add(t1)
    local removed = false

    function remove()
        if removed then
            return false
        end

        removed = true
        connection:Disconnect()
        connection = nil
        v2()

        local index = table.find(DamageIndicatorService.list, p1)

        table.remove(DamageIndicatorService.list, index)
        DamageIndicatorService.onForceUpdate:Fire()

        return true
    end

    return remove
end

function DamageIndicatorService.init()
    waitForChild(ReplicatedStorage, "DamageIndicatorRemote"):andThen(function(remote)
        remote.OnClientEvent:Connect(function(p2)
            DamageIndicatorService.add(p2)
        end)
    end)
end

return DamageIndicatorService
