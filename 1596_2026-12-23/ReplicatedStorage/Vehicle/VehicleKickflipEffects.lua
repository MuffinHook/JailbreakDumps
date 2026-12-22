local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VehicleKickflipEffects = {}
local raycastParams = RaycastParams.new()

raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

local function setEffectsEnabled(instance, enabled)
    for _, descendant in instance:GetDescendants() do
        if descendant:IsA("ParticleEmitter")
            or descendant:IsA("Beam")
            or descendant:IsA("Trail")
            or descendant:IsA("Light") then
            descendant.Enabled = enabled
        end
    end
end

local self = setmetatable({}, {
    __mode = "k"
})
local t1 = {}

local function scaleRange(p1, p2)
    return NumberRange.new(p1.Min * p2, p1.Max * p2)
end

local function applyScale(p3, p4, p5)
    p3.Rate = p4.rate * 2 * p5

    local speed = p4.speed

    p3.Speed = NumberRange.new(speed.Min * p5, speed.Max * p5)

    local lifetime = p4.lifetime
    local v1 = 1 / p5

    p3.Lifetime = NumberRange.new(lifetime.Min * v1, lifetime.Max * v1)
end

local function restore(p6)
    local v2 = self[p6]

    if v2 then
        p6.Rate = v2.rate
        p6.Speed = v2.speed
        p6.Lifetime = v2.lifetime
        p6.VelocityInheritance = v2.velocityInheritance
    end
end

local function getSpeedScale(p7)
    local BasePart = p7:FindFirstAncestorWhichIsA("BasePart")

    return (math.clamp((if BasePart then BasePart.AssemblyLinearVelocity.Magnitude else 0) / 80, 1, 4))
end

local function stopScaling(p8)
    local v3 = t1[p8]

    if not v3 then
        return
    end

    t1[p8] = nil
    v3.connection:Disconnect()

    for key in v3.emitters do
        local v4 = self[key]

        if v4 then
            key.Rate = v4.rate
            key.Speed = v4.speed
            key.Lifetime = v4.lifetime
            key.VelocityInheritance = v4.velocityInheritance
        end
    end
end

local function updateScaling(p9)
    local v5 = t1[p9]

    if not p9.Parent then
        local v6 = t1[p9]

        if not v6 then
            return
        end

        t1[p9] = nil
        v6.connection:Disconnect()

        for key in v6.emitters do
            local v7 = self[key]

            if v7 then
                key.Rate = v7.rate
                key.Speed = v7.speed
                key.Lifetime = v7.lifetime
                key.VelocityInheritance = v7.velocityInheritance
            end
        end
    else
        for key, emitter in v5.emitters do
            local BasePart = key:FindFirstAncestorWhichIsA("BasePart")
            local emitter2 = math.clamp((if BasePart then BasePart.AssemblyLinearVelocity.Magnitude else 0) / 80, 1, 4)

            if math.abs(emitter2 - emitter) >= 0.05 then
                v5.emitters[key] = emitter2

                local v8 = self[key]

                key.Rate = v8.rate * 2 * emitter2

                local speed = v8.speed

                key.Speed = NumberRange.new(speed.Min * emitter2, speed.Max * emitter2)

                local lifetime = v8.lifetime
                local v9 = 1 / emitter2

                key.Lifetime = NumberRange.new(lifetime.Min * v9, lifetime.Max * v9)
            end
        end
    end
end

local function setThrusterEffects(p10, instance, enabled)
    for _, descendant in instance:GetDescendants() do
        if descendant:IsA("ParticleEmitter") then
            local t3 = t1[p10]

            if enabled then
                if not self[descendant] then
                    self[descendant] = {
                        rate = descendant.Rate,
                        speed = descendant.Speed,
                        lifetime = descendant.Lifetime,
                        velocityInheritance = descendant.VelocityInheritance
                    }
                end

                if descendant.VelocityInheritance == 0 then
                    descendant.VelocityInheritance = 0.7
                end

                if not t3 then
                    t3 = {
                        emitters = {}
                    }
                    t3.connection = RunService.Heartbeat:Connect(function()
                        updateScaling(p10)
                    end)
                    t1[p10] = t3
                end

                local BasePart = descendant:FindFirstAncestorWhichIsA("BasePart")
                local emitter = math.clamp(
                    (if BasePart then BasePart.AssemblyLinearVelocity.Magnitude else 0) / 80,
                    1,
                    4
                )

                t3.emitters[descendant] = emitter

                local v10 = self[descendant]

                descendant.Rate = v10.rate * 2 * emitter

                local speed = v10.speed

                descendant.Speed = NumberRange.new(speed.Min * emitter, speed.Max * emitter)

                local lifetime = v10.lifetime
                local v11 = 1 / emitter

                descendant.Lifetime = NumberRange.new(lifetime.Min * v11, lifetime.Max * v11)
                descendant.Enabled = true
            else
                descendant.Enabled = false

                if t3 and t3.emitters[descendant] then
                    t3.emitters[descendant] = nil

                    local v12 = self[descendant]

                    if v12 then
                        descendant.Rate = v12.rate
                        descendant.Speed = v12.speed
                        descendant.Lifetime = v12.lifetime
                        descendant.VelocityInheritance = v12.velocityInheritance
                    end
                end
            end
        elseif descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("Light") then
            descendant.Enabled = enabled
        end
    end
end

local t2 = {}

local function stopGroundSmoke(p11)
    local v13 = t2[p11]

    if not v13 then
        return
    end

    t2[p11] = nil
    v13.connection:Disconnect()
    setEffectsEnabled(v13.smoke, false)
    task.delay(v13.maxLifetime + 0.5, v13.smoke.Destroy, v13.smoke)
end

local function startGroundSmoke(instance)
    local v14 = t2[instance]

    if v14 then
        return v14
    end

    local KickflipLanding = instance:FindFirstChild("KickflipLanding", true)

    if not KickflipLanding or not KickflipLanding:IsA("Attachment") then
        return nil
    end

    local t4 = { instance, workspace:FindFirstChild("Vehicles") }

    for _, player in Players:GetPlayers() do
        if player.Character then
            table.insert(t4, player.Character)
        end
    end

    local clone = KickflipLanding:Clone()

    clone.Name = "KickflipLandingSmoke"

    local t5 = {}
    local n1 = 0
    local n2 = 0

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("ParticleEmitter") then
            t5[descendant] = descendant.Rate
            descendant.EmissionDirection = Enum.NormalId.Top

            local n3 = 0

            for _, keypoint in descendant.Size.Keypoints do
                n3 = math.max(n3, keypoint.Value)
            end

            local v15 = n3 * 0.6
            local t7 = {}

            for _, keypoint in descendant.Size.Keypoints do
                local v17 = v15 + keypoint.Value * 0.4

                table.insert(t7, NumberSequenceKeypoint.new(keypoint.Time, v17, keypoint.Envelope))
            end

            descendant.Size = NumberSequence.new(t7)
            descendant.Lifetime = NumberRange.new(descendant.Lifetime.Min * 1.6, descendant.Lifetime.Max * 1.6)
            descendant.FlipbookFramerate = NumberRange.new(
                descendant.FlipbookFramerate.Min / 1.6,
                descendant.FlipbookFramerate.Max / 1.6
            )
            n1 = math.max(n1, descendant.Lifetime.Max)

            local v16 = if descendant.Orientation == Enum.ParticleOrientation.VelocityPerpendicular then 0.3 else t7[1].Value * 0.25

            n2 = math.max(n2, v16)
        end
    end

    setEffectsEnabled(clone, false)

    local t6 = {
        stopAt = nil,
        isOn = false,
        smoke = clone,
        maxLifetime = n1
    }

    local function update()
        if not instance.Parent or t6.stopAt and os.clock() >= t6.stopAt then
            local v18 = t2[instance]

            if not v18 then
                return
            end

            t2[instance] = nil
            v18.connection:Disconnect()
            setEffectsEnabled(v18.smoke, false)
            task.delay(v18.maxLifetime + 0.5, v18.smoke.Destroy, v18.smoke)

            return
        end

        local raycastResult
        local Parent = KickflipLanding.Parent

        if Parent then
            raycastParams.FilterDescendantsInstances = t4

            local origin = KickflipLanding.WorldPosition + Vector3.new(0, 5, 0)

            raycastResult = workspace:Raycast(origin, Vector3.new(0, -45, 0), raycastParams)
        end

        local isOn = raycastResult ~= nil

        if isOn then
            local LookVector = KickflipLanding.WorldCFrame.LookVector
            local vector: vector = Vector3.new(LookVector.X, 0, LookVector.Z)

            vector = if vector.Magnitude > 0.1 then vector.Unit else Vector3.new(0, 0, 1)
            clone.WorldCFrame = CFrame.lookAlong(raycastResult.Position + Vector3.new(0, n2, 0), vector)

            local v19 = if Parent:IsA("BasePart") then Parent.AssemblyLinearVelocity else Vector3.new(0, 0, 0)
            local v20 = math.clamp(Vector3.new(v19.X, 0, v19.Z).Magnitude / 80, 1, 4)

            for key, value in t5 do
                key.Rate = value * 3 * v20
            end
        end

        if isOn ~= t6.isOn then
            t6.isOn = isOn
            setEffectsEnabled(clone, isOn)
        end
    end

    clone.Parent = workspace.Terrain
    t6.connection = RunService.Heartbeat:Connect(update)
    t2[instance] = t6
    update()

    return t6
end

function VehicleKickflipEffects.setThrusters(instance, p12, p13, _)
    local KickflipThrusters = instance:FindFirstChild("KickflipThrusters", true)

    if KickflipThrusters then
        for name, enabled in p12 do
            local child = KickflipThrusters:FindFirstChild(name)

            if child then
                setThrusterEffects(instance, child, enabled)
            end
        end
    end

    for key, enabled in p12 do
        local Kickflip = instance:FindFirstChild("Kickflip" .. key, true)

        if Kickflip then
            setThrusterEffects(instance, Kickflip, enabled)
        end
    end

    local v21 = t1[instance]

    if v21 and next(v21.emitters) == nil then
        local v22 = t1[instance]

        if v22 then
            t1[instance] = nil
            v22.connection:Disconnect()

            for key in v22.emitters do
                local v23 = self[key]

                if v23 then
                    key.Rate = v23.rate
                    key.Speed = v23.speed
                    key.Lifetime = v23.lifetime
                    key.VelocityInheritance = v23.velocityInheritance
                end
            end
        end
    end

    if p13 == "Cushion" then
        startGroundSmoke(instance)
    elseif p13 == "Off" then
        local v24 = t2[instance]

        if v24 and not v24.stopAt then
            local v25 = t2[instance]

            if not v25 then
                return
            end

            t2[instance] = nil
            v25.connection:Disconnect()
            setEffectsEnabled(v25.smoke, false)
            task.delay(v25.maxLifetime + 0.5, v25.smoke.Destroy, v25.smoke)
        end
    end
end

function VehicleKickflipEffects.onLanded(instance, _, _)
    local v26 = startGroundSmoke(instance)

    if v26 then
        v26.stopAt = os.clock() + 0.5
    end
end

return VehicleKickflipEffects
