local SpringPhysics = {}
local cos = math.cos
local sin = math.sin
local _tick = tick
local new = Vector3.new

SpringPhysics.Spring = {}
SpringPhysics.NumberSpring = {}
SpringPhysics.VectorSpring = {}

function SpringPhysics.Spring.New(p1)
    local lastTime = _tick()
    local v1 = p1 or 0
    local v2 = p1 or 0
    local v3 = p1 and 0 * p1 or 0
    local n1 = 1
    local n2 = 1
    local v4

    local function PositionVelocity(p2)
        local v5 = p2 - lastTime
        local v6 = v2 - v1

        if n2 == 0 then
            return v2, 0
        end

        if n1 < 1 then
            local v9 = (1 - n1 * n1) ^ 0.5
            local v10 = (v3 / n2 + n1 * v6) / v9
            local v11 = cos(v9 * n2 * v5)
            local v12 = sin(v9 * n2 * v5)
            local v13 = 2.718281828459045 ^ (n1 * n2 * v5)

            return v1 + (v6 * v11 + v10 * v12) / v13, n2 * ((v9 * v10 - n1 * v6) * v11 - (v9 * v6 + n1 * v10) * v12) / v13
        end

        local v7 = v3 / n2 + v6
        local v8 = 2.718281828459045 ^ (n2 * v5)

        return v1 + (v6 + v7 * n2 * v5) / v8, n2 * (v7 - v6 - v7 * n2 * v5) / v8
    end

    v4 = setmetatable({
        Impulse = function(_, p4)
            v4.Velocity += p4
        end,
        TimeSkip = function(_, p6)
            local now = _tick()

            v2, v3 = PositionVelocity(now + p6)
            lastTime = now
        end
    }, {
        __index = function(_, key)
            if key == "Value" or key == "Position" or key == "p" then
                return (PositionVelocity(_tick()))
            end

            if key == "Velocity" or key == "v" then
                local _, v14 = PositionVelocity(_tick())

                return v14
            end

            if key == "Target" or key == "t" then
                return v1
            end

            if key == "Damper" or key == "d" then
                return n1
            end

            if key == "Speed" or key == "s" then
                return n2
            end

            error(key .. " is not a valid member of Spring")
        end,
        __newindex = function(_, key, value)
            local now = _tick()

            if key == "Value" or key == "Position" or key == "p" then
                local _, v15 = PositionVelocity(now)

                v2 = value
                v3 = v15
            elseif key == "Velocity" or key == "v" then
                v2 = PositionVelocity(now)
                v3 = value
            elseif key == "Target" or key == "t" then
                v2, v3 = PositionVelocity(now)
                v1 = value
            elseif key == "Damper" or key == "d" then
                v2, v3 = PositionVelocity(now)
                n1 = value < 0 and 0 or value < 1 and value or 1
            elseif key == "Speed" or key == "s" then
                v2, v3 = PositionVelocity(now)
                n2 = if value < 0 then 0 else value
            else
                error(key .. " is not a valid member of Spring")
            end

            lastTime = now
        end
    })

    return v4
end

function SpringPhysics.NumberSpring.New(p9)
    return SpringPhysics.Spring.New(p9)
end

function SpringPhysics.VectorSpring.New(p10)
    return SpringPhysics.Spring.New(p10 or new())
end

return SpringPhysics
