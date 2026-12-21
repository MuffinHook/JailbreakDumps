local RunService = game:GetService("RunService")
local new = Vector3.new
CFrame.new(0, 0, 0)
local v1 = Vector3.new(0, 0, 0)
local sin = math.sin
local cos = math.cos
local atan2 = math.atan2
local tanh = math.tanh
local random = math.random
local deg = math.deg
local insert = table.insert
local remove = table.remove

local function RandomVector(p1)
    local v2 = random()
    local v3 = random()

    if v3 < v2 then
        v3, v2 = v2, v3
    end

    return (new(v3 * p1 * cos(6.283185307179586 * v2 / v3), v3 * p1 * sin(6.283185307179586 * v2 / v3), 0))
end

local function MakeState()
    return {
        Frame = nil,
        Simulate = {},
        Fireworks = {}
    }
end

local function MakeParticle()
    return {
        Frame = nil,
        p = Vector3.new(0, 0, 0),
        v = Vector3.new(0, 0, 0),
        a = Vector3.new(0, 0, 0),
        ttl = 4,
        Fake = false,
        t = tick()
    }
end

local function Single(state, p, v, a)
    local Frame = Instance.new("Frame")

    Frame.Size = UDim2.new(0, 2, 0, 2)
    Frame.BackgroundColor3 = Color3.new(1, 1, 1)
    Frame.BorderSizePixel = 0
    Frame.ZIndex = 8
    Frame.Parent = state.Frame

    local t1 = {
        Frame = nil,
        p = Vector3.new(0, 0, 0),
        v = Vector3.new(0, 0, 0),
        a = Vector3.new(0, 0, 0),
        ttl = 4,
        Fake = false,
        t = tick()
    }

    t1.Frame = Frame
    t1.p = p
    t1.v = v
    t1.a = a
    insert(state.Simulate, t1)

    return t1
end

local function Firework(state, p2, p3, p4)
    local v4 = Single(state, p2, p3, p4)

    v4.Frame.Visible = false
    insert(state.Fireworks, v4)

    return v4
end

local function Explosion(state, p5)
    local backgroundColor3 = Color3.fromHSV(random(), 0.9, 0.9)

    for _ = 1, 30 do
        local v5 = 200 + random() * 100
        local v6 = random()
        local v7 = random()

        if v7 < v6 then
            v7, v6 = v6, v7
        end

        local v8 = Single(
            state,
            p5,
            new(v7 * v5 * cos(6.283185307179586 * v6 / v7), v7 * v5 * sin(6.283185307179586 * v6 / v7), 0),
            Vector3.new(0, 0, 0)
        )

        v8.ttl = 1
        v8.Frame.BackgroundColor3 = backgroundColor3
    end

    local color = Color3.fromHSV(random(), 0.9, 0.9)

    for _ = 1, 10 do
        local v9 = random()
        local v10 = random()

        if v10 < v9 then
            v10, v9 = v9, v10
        end

        local v11 = Single(
            state,
            p5,
            new(v10 * 100 * cos(6.283185307179586 * v9 / v10), v10 * 100 * sin(6.283185307179586 * v9 / v10), 0),
            Vector3.new(0, 0, 0)
        )

        v11.ttl = 1.5
        v11.Frame.BackgroundColor3 = color
    end
end

local function Update(state, p6)
    local now = tick()
    local Simulate = state.Simulate

    for i = #Simulate, 1, -1 do
        local v12 = Simulate[i]
        local p = v12.p
        local v = v12.v
        local a = v12.a
        local x = p.x
        local y = p.y
        local v13 = v + a * p6

        p += v13 * p6

        local x2 = p.x
        local y2 = p.y
        local v14 = x2 - x
        local v15 = y2 - y
        local xOffset = (v14 * v14 + v15 * v15) ^ 0.5

        v12.p = p
        v12.v = v13

        local Frame = v12.Frame

        if not v12.Fake then
            if xOffset < 2 then
                Frame.Position = UDim2.new(0, x2 - 1, 0, y2 - 1)
                Frame.Size = UDim2.new(0, 2, 0, 2)
            else
                Frame.Position = UDim2.new(0, x2 + (v14 - xOffset) * 0.5, 0, y2 + (v15 - xOffset) * 0.5)
                Frame.Size = UDim2.new(0, xOffset, 0, 3)
                Frame.Rotation = deg((atan2(v15, v14)))
            end
        end

        local elapsed = now - v12.t
        local ttl = v12.ttl

        if ttl <= elapsed then
            remove(Simulate, i)
            v12.Frame:Destroy()
        elseif ttl * 0.5 <= elapsed then
            local v16 = (elapsed - ttl * 0.5) / (ttl * 0.5)
            local transparency = tanh(v16) * 1.313

            v12.Frame.Transparency = transparency
        end
    end

    local Fireworks = state.Fireworks

    for i = #Fireworks, 1, -1 do
        local firework = Fireworks[i]

        if now - firework.t >= firework.ttl then
            remove(Fireworks, i)
            firework.Frame:Destroy()

            if firework.OnDestroy then
                firework:OnDestroy()
            end

            local backgroundColor3 = Color3.fromHSV(random(), 0.9, 0.9)

            for _ = 1, 30 do
                local p = firework.p
                local v19 = 200 + random() * 100
                local v20 = random()
                local v21 = random()

                if v21 < v20 then
                    v21, v20 = v20, v21
                end

                local v22 = Single(
                    state,
                    p,
                    new(
                        v21 * v19 * cos(6.283185307179586 * v20 / v21),
                        v21 * v19 * sin(6.283185307179586 * v20 / v21),
                        0
                    ),
                    Vector3.new(0, 0, 0)
                )

                v22.ttl = 1
                v22.Frame.BackgroundColor3 = backgroundColor3
            end

            local color = Color3.fromHSV(random(), 0.9, 0.9)

            for _ = 1, 10 do
                local p = firework.p
                local v23 = random()
                local v24 = random()

                if v24 < v23 then
                    v24, v23 = v23, v24
                end

                local v25 = Single(
                    state,
                    p,
                    new(
                        v24 * 100 * cos(6.283185307179586 * v23 / v24),
                        v24 * 100 * sin(6.283185307179586 * v23 / v24),
                        0
                    ),
                    Vector3.new(0, 0, 0)
                )

                v25.ttl = 1.5
                v25.Frame.BackgroundColor3 = color
            end
        end

        local p = firework.p
        local v17 = random()
        local v18 = random()

        if v18 < v17 then
            v18, v17 = v17, v18
        end

        Single(
            state,
            p,
            new(v18 * 60 * cos(6.283185307179586 * v17 / v18), v18 * 60 * sin(6.283185307179586 * v17 / v18), 0),
            Vector3.new(0, 400, 0)
        ).ttl = 0.8
    end
end

local function Clear(state)
    for _, value in next, state.Simulate do
        value.Frame:Destroy()
    end

    state.Simulate = {}
end

local function EasySimulate(state, duration)
    local function Heartbeat(dt)
        Update(state, dt)
    end

    local connection = RunService.Heartbeat:Connect(Heartbeat)

    local function Finish()
        connection:Disconnect()
        Clear(state)
    end

    delay(duration, Finish)
end

return {
    MakeState = MakeState,
    Single = Single,
    Firework = Firework,
    Explosion = Explosion,
    EasySimulate = EasySimulate,
    Update = Update,
    Clear = Clear
}
