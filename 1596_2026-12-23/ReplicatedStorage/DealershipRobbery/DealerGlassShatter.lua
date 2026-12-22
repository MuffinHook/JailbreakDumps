local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local Audio = require(ReplicatedStorage.Std.Audio)
local DealerGlassShatter = {}

local function clipToRect(p1: table, x: number, y: number)
    local function clip(p2, callback, p3)
        local t1 = {}

        for key, value in p2 do
            local v5 = p2[key % #p2 + 1]
            local v6 = callback(value)
            local v7 = callback(v5)

            if v6 and v7 then
                table.insert(t1, v5)
            elseif not v6 then
                if v7 then
                    table.insert(t1, p3(value, v5))
                    table.insert(t1, v5)
                elseif v6 and not v7 then
                    table.insert(t1, p3(value, v5))
                end
            elseif v6 and not v7 then
                table.insert(t1, p3(value, v5))
            end
        end

        return t1
    end

    local function atX(p4)
        return function(start, goal)
            return start:Lerp(goal, (p4 - start.X) / (goal.X - start.X))
        end
    end

    local function atY(p5)
        return function(start, goal)
            return start:Lerp(goal, (p5 - start.Y) / (goal.Y - start.Y))
        end
    end

    p1 = clip(p1, function(p6)
        return p6.X <= x
    end, function(start, goal)
        return start:Lerp(goal, (x - start.X) / (goal.X - start.X))
    end)

    local v1 = p1

    local function callback(p7)
        return p7.X >= -x
    end

    local v2 = -x

    p1 = clip(v1, callback, function(start, goal)
        return start:Lerp(goal, (v2 - start.X) / (goal.X - start.X))
    end)
    p1 = clip(p1, function(p8)
        return p8.Y <= y
    end, function(start, goal)
        return start:Lerp(goal, (y - start.Y) / (goal.Y - start.Y))
    end)

    local v3 = p1

    local function v8(p9)
        return p9.Y >= -y
    end

    local v4 = -y

    p1 = clip(v3, v8, function(start, goal)
        return start:Lerp(goal, (v4 - start.Y) / (goal.Y - start.Y))
    end)

    return p1
end

local function drawTriangle(p10: vector, p11: vector, p12: vector, x: number, wedgePart)
    local v9 = p11 - p10
    local v10 = p12 - p10
    local v11 = p12 - p11
    local dot = v9:Dot(v9)
    local dot2 = v10:Dot(v10)
    local dot3 = v11:Dot(v11)

    if dot2 < dot and dot3 < dot then
        p10, p12 = p12, p10
    elseif dot3 < dot2 then
        if dot < dot2 then
            p11, p10 = p10, p11
        end
    end

    local v12 = p11 - p10
    local v13 = p12 - p10
    local v14 = p12 - p11
    local cross = v13:Cross(v12)

    if cross.Magnitude < 1e-6 then
        return {}
    end

    cross = cross.Unit

    local direction = v14:Cross(cross).Unit
    local direction2 = v14.Unit
    local y = math.abs((v12:Dot(direction)))
    local t2 = {}
    local z = math.abs((v12:Dot(direction2)))
    local v15 = math.abs((v13:Dot(direction2)))

    if y < 0.05 then
        return t2
    end

    if z >= 0.05 then
        local clone = wedgePart:Clone()

        clone.Size = Vector3.new(x, y, z)
        clone.CFrame = CFrame.fromMatrix((p10 + p11) / 2, cross, direction, direction2)
        table.insert(t2, clone)
    end

    if v15 >= 0.05 then
        local clone = wedgePart:Clone()

        clone.Size = Vector3.new(x, y, v15)
        clone.CFrame = CFrame.fromMatrix((p10 + p12) / 2, -cross, direction, -direction2)
        table.insert(t2, clone)
    end

    return t2
end

function DealerGlassShatter.shatter(part, cframe: CFrame, p13: vector, p14: vector, p15: vector, p16)
    p16 = p16 or {}

    local holeCenter = p16.holeCenter and cframe:PointToObjectSpace(p16.holeCenter)
    local v16 = holeCenter and Vector2.new(holeCenter.X, holeCenter.Y)
    local holeRadius = p16.holeRadius or 0
    local x = p13.X / 2
    local y = p13.Y / 2
    local localPoint = cframe:PointToObjectSpace(p14)
    local vector2 = Vector2.new(math.clamp(localPoint.X, -x, x), (math.clamp(localPoint.Y, -y, y)))
    local n1 = 0
    local _ = { Vector2.new(x, y), Vector2.new(-x, y), Vector2.new(x, -y), Vector2.new(-x, -y) }

    for _, v17 in {} do
        n1 = math.max(n1, (v17 - vector2).Magnitude)
    end

    local n_2s = {}
    local n2 = 1.5

    while n2 < n1 * 1.5 do
        table.insert(n_2s, n2)
        n2 *= 2.2
    end

    table.insert(n_2s, n2)

    local t3 = {}

    for i = 1, 5 do
        t3[i] = {}

        for j = 1, #n_2s do
            t3[i][j] = 1.2566370614359172 * (i + (math.random() - 0.5) * 0.5)
        end
    end

    local function point(p17, p18)
        local v18 = t3[p17][p18]

        return vector2 + Vector2.new(math.cos(v18), (math.sin(v18))) * n_2s[p18]
    end

    local WedgePart = Instance.new("WedgePart")

    WedgePart.Name = "DealerGlassShard"
    WedgePart.Anchored = true
    WedgePart.CanCollide = true
    WedgePart.CanTouch = false
    WedgePart.CanQuery = false
    WedgePart.CastShadow = false
    WedgePart.TopSurface = Enum.SurfaceType.Smooth
    WedgePart.BottomSurface = Enum.SurfaceType.Smooth
    WedgePart.Color = part.Color
    WedgePart.Material = part.Material
    WedgePart.MaterialVariant = part.MaterialVariant
    WedgePart.Transparency = part.Transparency
    WedgePart.Reflectance = part.Reflectance
    WedgePart.CollisionGroup = DestructibleConsts.DESTRUCTIBLE_COLLISION_GROUP_NAME

    local Folder = Instance.new("Folder")

    Folder.Name = "DealerGlassShards"

    local t4 = {}
    local t5 = {}

    for i = 1, 5 do
        local v19 = (i - 2) % 5 + 1

        for j = 1, #n_2s do
            local t6

            if j == 1 then
                local v21 = t3[i][1]
                local v22 = vector2 + Vector2.new(math.cos(v21), (math.sin(v21))) * n_2s[1]
                local v23 = t3[v19][1]

                t6 = { vector2, v22, vector2 + Vector2.new(math.cos(v23), (math.sin(v23))) * n_2s[1] }
            else
                local v24 = t3[i][j]
                local v25 = vector2 + Vector2.new(math.cos(v24), (math.sin(v24))) * n_2s[j]
                local v26 = j - 1
                local v27 = t3[i][v26]
                local v28 = vector2 + Vector2.new(math.cos(v27), (math.sin(v27))) * n_2s[v26]
                local v29 = j - 1
                local v30 = t3[v19][v29]
                local v31 = vector2 + Vector2.new(math.cos(v30), (math.sin(v30))) * n_2s[v29]
                local v32 = t3[v19][j]

                t6 = { v25, v28, v31, vector2 + Vector2.new(math.cos(v32), (math.sin(v32))) * n_2s[j] }
            end

            local v20 = clipToRect(t6, x, y)

            for k = 3, #v20 do
                if not (v16 and ((v20[1] + v20[k - 1] + v20[k]) / 3 - v16).Magnitude < holeRadius) then
                    for _, v33 in drawTriangle(
                        cframe:PointToWorldSpace((Vector3.new(v20[1].X, v20[1].Y, 0))),
                        cframe:PointToWorldSpace((Vector3.new(v20[k - 1].X, v20[k - 1].Y, 0))),
                        cframe:PointToWorldSpace((Vector3.new(v20[k].X, v20[k].Y, 0))),
                        p13.Z,
                        WedgePart
                    ) do
                        v33.Parent = Folder
                        table.insert(t4, v33)
                        t5[v33] = (i - 1) * 0.01 + j * 0.03
                    end
                end
            end
        end
    end

    Folder.Parent = workspace

    for _, value in t4 do
        task.delay(t5[value], function()
            if not value.Parent then
                return
            end

            local v34 = value.Position - p14
            local v35 = v34 - cframe.ZVector * v34:Dot(cframe.ZVector)
            local v36 = if v35.Magnitude > 0.001 then v35.Unit else Vector3.new(0, 0, 0)
            local v37 = math.clamp(1 - v34.Magnitude / (n1 * 1.5), 0.35, 1)
            local v38 = Vector3.new(math.random() - 0.5, math.random() * 0.6, math.random() - 0.5) * 10

            value.Anchored = false
            value.AssemblyLinearVelocity = p15 * v37 + v36 * 12 * (0.5 + math.random() * 0.5) + v38
            value.AssemblyAngularVelocity = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 10
        end)
    end

    Audio.WorldPositionLocal(p14, DealershipRobberyConsts.GLASS_SHATTER_SOUND, {
        Volume = 1,
        EmitterSize = 10
    })
    task.delay(4, function()
        for _, value in t4 do
            if value.Parent and value.AssemblyLinearVelocity.Magnitude < 2 then
                value.Anchored = true
                value.CanCollide = false
            end
        end
    end)
    task.delay(13, function()
        local tweenInfo = TweenInfo.new(2, Enum.EasingStyle.Linear)

        for _, value in t4 do
            if value.Parent then
                TweenService:Create(value, tweenInfo, {
                    Transparency = 1
                }):Play()
            end
        end
    end)
    Debris:AddItem(Folder, 15)

    return Folder
end

return DealerGlassShatter
