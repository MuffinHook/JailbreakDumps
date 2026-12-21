local Terrain = workspace:FindFirstChild("Terrain")
local CollectionService = game:GetService("CollectionService")
game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Pool = require(ReplicatedStorage.Std.Debug.Pool)
local VoxelDestructionConsts = require(ReplicatedStorage.VoxelDestruction.VoxelDestructionConsts)
local pool = Pool.new(function()
    local Part = Instance.new("Part")

    Part.Anchored = true
    Part.TopSurface = Enum.SurfaceType.SmoothNoOutlines
    Part.BottomSurface = Enum.SurfaceType.SmoothNoOutlines

    return Part
end, function(p1)
    p1:Destroy()
end)

pool:Populate(5000)

local function vec3Func(callback: (...any) -> ...any, p2: vector)
    return (Vector3.new(callback(p2.X), callback(p2.Y), callback(p2.Z)))
end

local function slice(part, point: vector, p3: vector)
    local Size = part.Size
    local _CFrame = part.CFrame
    local v2 = _CFrame - _CFrame.Position
    local dot = p3:Dot(Size)
    local v3 = Size - p3 * dot
    local v4 = dot / 2
    local v5 = -dot / 2
    local dot2 = p3:Dot(_CFrame:PointToObjectSpace(point))
    local v6 = v4 - dot2
    local v7 = dot2 - v5

    if not (v5 <= dot2 and dot2 <= v4 and v6 > 0.001 and v7 > 0.001) then
        return nil, nil
    end

    local v8 = _CFrame * (p3 * (v6 / 2 + dot2))
    local v9 = _CFrame * (p3 * (-v7 / 2 + dot2))

    part.CFrame = CFrame.new(v8) * v2
    part.Size = v3 + p3 * v6

    local clone = part:Clone()

    clone.CFrame = CFrame.new(v9) * v2
    clone.Size = v3 + p3 * v7
    clone.Parent = part.Parent

    return part, clone
end

local function cut(cframe: CFrame, p4: vector, filterDescendantsInstances: table)
    local v10 = p4 / 2
    local CFrame = filterDescendantsInstances[1].CFrame
    local parts = {}
    local seen = {}

    for i = 1, #filterDescendantsInstances do
        seen[filterDescendantsInstances[i]] = true
    end

    for _, enumItem in Enum.Axis:GetEnumItems() do
        local vector = Vector3.FromAxis(enumItem)
        local point = cframe * (vector * v10)
        local v11 = cframe * (-vector * v10)
        local localVector = CFrame:VectorToObjectSpace(cframe:VectorToWorldSpace(vector))

        local function v12(p5)
            return (math.min(1, (math.abs(p5))))
        end

        local X = localVector.X
        local x = math.min(1, (math.abs(X)))
        local Y = localVector.Y
        local y = math.min(1, (math.abs(Y)))
        local Z = localVector.Z
        local vector2 = Vector3.new(x, y, (math.min(1, (math.abs(Z)))))

        for i = 1, #filterDescendantsInstances do
            local v13, part = slice(filterDescendantsInstances[i], point, vector2)

            if v13 ~= nil and part ~= nil then
                if not seen[part] then
                    seen[part] = true
                    table.insert(parts, part)
                end

                local filterDescendantsInstance, v14 = slice(part, v11, vector2)

                if filterDescendantsInstance ~= nil and v14 ~= nil then
                    filterDescendantsInstances[i] = filterDescendantsInstance

                    if not seen[v14] then
                        seen[v14] = true
                        table.insert(parts, v14)
                    end
                else
                    filterDescendantsInstances[i] = part
                end
            else
                local filterDescendantsInstance, v15 = slice(filterDescendantsInstances[i], v11, vector2)

                if filterDescendantsInstance ~= nil and v15 ~= nil then
                    filterDescendantsInstances[i] = filterDescendantsInstance

                    if not seen[v15] then
                        seen[v15] = true
                        table.insert(parts, v15)
                    end
                end
            end
        end
    end

    return parts
end

local function voxelizeToXYZ(_: CFrame, p7: vector, p8: vector)
    local v16 = p7 / p8
    local vector = Vector3.new(math.ceil(v16.X), math.ceil(v16.Y), (math.ceil(v16.Z)))

    local function f()
        for i = 1, vector.X do
            for j = 1, vector.Y do
                for k = 1, vector.Z do
                    coroutine.yield(i, j, k)
                end
            end
        end
    end

    return coroutine.wrap(f)
end

local function voxelizeToRelativeVoxelV3(_: CFrame, p10: vector, p11: vector)
    local v17 = p10 / p11
    local vector = Vector3.new(math.ceil(v17.X), math.ceil(v17.Y), (math.ceil(v17.Z)))
    local v18 = -(p11 + vector * p11) / 2

    local function f()
        for i = 1, vector.X do
            for j = 1, vector.Y do
                for z = 1, vector.Z do
                    local v19 = Vector3.new(i, j, z) * p11 + v18

                    coroutine.yield(v19)
                end
            end
        end
    end

    return coroutine.wrap(f)
end

local function vec3Hash(p12: vector)
    return (p12.X * 73856093 + p12.Y * 19351301 + p12.Z * 83492791) % 100000000
end

local function xyzHash(p13: number, p14: number, p15: number)
    return (p13 * 73856093 + p14 * 19351301 + p15 * 83492791) % 100000000
end

local function greedyMesh(count, p16, p17, cachedHasVoxelAt: (...any) -> ...any)
    local seen = {}

    local function isXFilled(x: number, p18: number, y: number, i: number)
        for i2 = x, p18 do
            local v20 = (i2 * 73856093 + y * 19351301 + i * 83492791) % 100000000

            if seen[v20] or not cachedHasVoxelAt(v20, i2, y, i) then
                return false
            end
        end

        return true
    end

    local function isXZFilled(x: number, p19: number, i: number, z: number, p20: number)
        for i2 = z, p20 do
            for j = x, p19 do
                local v21 = (j * 73856093 + i * 19351301 + i2 * 83492791) % 100000000

                if seen[v21] or not cachedHasVoxelAt(v21, j, i, i2) then
                    return false
                end
            end
        end

        return true
    end

    local function getChunkSize(x: number, y: number, z: number)
        local n1 = 0
        local n2 = 0
        local n3 = 0

        for i = x + 1, count do
            local v26 = (i * 73856093 + y * 19351301 + z * 83492791) % 100000000

            if not seen[v26] then
                if not cachedHasVoxelAt(v26, i, y, z) then
                    break
                end

                seen[v26] = true
                n1 += 1
            else
                break
            end
        end

        local v22 = z + 1
        local v23 = (x * 73856093 + y * 19351301 + v22 * 83492791) % 100000000

        if not seen[v23] and cachedHasVoxelAt(v23, x, y, z + 1) then
            for i = z + 1, p17 do
                if not isXFilled(x, x + n1, y, i) then
                    break
                end

                for j = x, x + n1 do
                    seen[(j * 73856093 + y * 19351301 + i * 83492791) % 100000000] = true
                end

                n3 += 1
            end
        end

        local v24 = y + 1
        local v25 = (x * 73856093 + v24 * 19351301 + z * 83492791) % 100000000

        if not seen[v25] and cachedHasVoxelAt(v25, x, y + 1, z) then
            for i = y + 1, p16 do
                if not isXZFilled(x, x + n1, i, z, z + n3) then
                    break
                end

                for j = z, z + n3 do
                    for k = x, x + n1 do
                        seen[(k * 73856093 + i * 19351301 + j * 83492791) % 100000000] = true
                    end
                end

                n2 += 1
            end
        end

        return n1, n2, n3
    end

    local function f()
        for i = 1, count do
            for j = 1, p16 do
                for z = 1, p17 do
                    local v27 = (i * 73856093 + j * 19351301 + z * 83492791) % 100000000

                    if not seen[v27] and cachedHasVoxelAt(v27, i, j, z) then
                        local v28, v29, v30 = getChunkSize(i, j, z)

                        coroutine.yield(i, j, z, v28 + 1, v29 + 1, v30 + 1)
                    end
                end
            end
        end
    end

    return coroutine.wrap(f)
end

local Model = Instance.new("Model")

Model.Name = "VoxelDestructionDebris"
Model.Parent = workspace

local function tossDebris(spherePosition, position, p21, p22)
    local part = pool:Get()

    part.CastShadow = false
    part.Size = Vector3.new(math.min(p21.X, p22.Size.X), math.min(p21.Y, p22.Size.Y), (math.min(p21.Z, p22.Size.Z)))
    part.Material = p22.Material
    part.Color = p22.Color
    part.Transparency = p22.Transparency
    part.CanTouch = false
    part.CanCollide = math.random() < 0.1
    part.CollisionGroup = "NoCollide"
    part.CanQuery = false
    part.Anchored = false
    part.Position = position
    part.Parent = Model
    part.AssemblyLinearVelocity = ((position - spherePosition).Unit * 0.5 + GeomUtils.randomPointInSphere() * 0.5 + Vector3.new(0, 1, 0)) * 100
    part.AssemblyAngularVelocity = GeomUtils.randomPointInSphere() * 100
    task.delay(math.random(), function()
        part.Parent = nil
        pool:Free(part)
    end)
end

local function decompose(p23: CFrame, p24: vector, p25: vector, spherePosition: vector, sphereRadius: number, clone, fx: boolean)
    local t1 = {}
    local n4 = 0
    local v31 = p24 / p25
    local vector = Vector3.new(math.round(v31.X), math.round(v31.Y), (math.round(v31.Z)))
    local v32 = -(p25 + vector * p25) / 2

    local function hasVoxelAt(x: number, y: number, z: number)
        local v34 = Vector3.new(x, y, z) * p25 + v32

        if (p23 * v34 - spherePosition).Magnitude > sphereRadius + math.noise(
            v34.X * 10 + 3845.013130122367,
            v34.Y * 10 + 10782.895910767973,
            v34.Z * 10 + 6047.444858337303
        ) * 0.5 then
            return true
        end

        return false
    end

    local v33 = 0.2 * (p25.Magnitude * 0.5773502691896257)

    local function cachedHasVoxelAt(p26: number, x: number, y: number, z: number)
        if t1[p26] then
            return t1[p26]
        end

        local v35 = Vector3.new(x, y, z) * p25 + v32
        local v36 = (p23 * v35 - spherePosition).Magnitude > sphereRadius + math.noise(
            v35.X * 10 + 3845.013130122367,
            v35.Y * 10 + 10782.895910767973,
            v35.Z * 10 + 6047.444858337303
        ) * 0.5

        t1[p26] = v36

        if fx and not v36 and math.random() < v33 then
            local position = p23 * (Vector3.new(x, y, z) * p25 + v32)

            task.delay(math.random() * 0.2, function()
                tossDebris(spherePosition, position, p25, clone)
            end)
        end

        if v36 then
            n4 += 1
        end

        return v36
    end

    local Model = Instance.new("Model")

    Model.Parent = clone.Parent

    local n5 = 0
    local BasePart = clone:IsA("BasePart")

    for v37, v38, v39, x, y, z in greedyMesh(vector.X, vector.Y, vector.Z, cachedHasVoxelAt) do
        local vector = Vector3.new(x, y, z)
        local v40 = (Vector3.new(v37 - 0.5, v38 - 0.5, v39 - 0.5) + vector * 0.5) * p25 + v32
        local part

        if BasePart then
            local part2 = Instance.new(clone.ClassName)

            part2.Anchored = clone.Anchored
            part2.CanCollide = clone.CanCollide
            part2.CastShadow = false
            part2.Material = clone.Material
            part2.MaterialVariant = clone.MaterialVariant
            part2.Color = clone.Color
            part2.Transparency = clone.Transparency
            part2.Size = vector * p25
            part2.CFrame = p23 * CFrame.new(v40)

            local TopSurface = clone.TopSurface
            local BottomSurface = clone.BottomSurface

            part2.TopSurface = TopSurface
            part2.BottomSurface = BottomSurface
            part = part2
        end

        part.Parent = Model
        n5 += 1
    end

    return Model
end

local function getBoundingBoxParts(cframe: CFrame, size: vector)
    local Part = Instance.new("Part")

    Part.Name = "CollisionDetectionDummyPart"
    Part.Size = size
    Part.CFrame = cframe
    Part.Anchored = false
    Part.CanCollide = true
    Part.Parent = workspace

    local connection = Part.Touched:Connect(function()
    end)
    local TouchingParts = Part:GetTouchingParts()

    connection:Disconnect()
    Part:Destroy()

    return TouchingParts
end

local function alignToVoxelGrid(p27: CFrame, p28: vector, p29: vector, p30: vector)
    local v41 = (p27 * (-p28 / 2 + p29 / 2) + p30) / p29
    local v42 = Vector3.new(math.round(v41.X), math.round(v41.Y), (math.round(v41.Z))) * p29 - p30 - p29 / 2
    local v43 = (p27 * (p28 / 2 - p29 / 2) + p30) / p29
    local v44 = Vector3.new(math.round(v43.X), math.round(v43.Y), (math.round(v43.Z))) * p29 - p30 + p29 / 2

    p27 = CFrame.new((v42 + v44) / 2)
    p28 = v44 - v42

    return p27, p28
end

local function getVoxelSize(p31: table, instance)
    local voxelSize = instance:GetAttribute(VoxelDestructionConsts.VOXEL_SIZE_ATTR_NAME)

    if voxelSize then
        return voxelSize
    end

    if p31.voxelSize then
        return p31.voxelSize
    end

    return Vector3.new(1, 1, 1)
end

local function isWaterAroundPosition(spherePosition: vector, p32: number)
    local materials = Terrain:ReadVoxels(
        Region3.new(spherePosition - Vector3.new(1, 1, 1) * p32 * 4, spherePosition + Vector3.new(1, 1, 1) * p32 * 4),
        4
    )
    local Size = materials.Size

    for i = 1, Size.X do
        for j = 1, Size.Y do
            for k = 1, Size.Z do
                if materials[i][j][k] == Enum.Material.Water then
                    return true
                end
            end
        end
    end

    return false
end

local VoxelDestructionUtils = {}

function VoxelDestructionUtils.subtractSphere(p33: table)
    if not p33.fx then
        p33.fx = false
    end

    assert(p33.fx ~= nil)

    if not p33.copy then
        p33.copy = false
    end

    if not p33.terrainDamageDisabled then
        local v45 = p33.sphereRadius * 0.4

        if not isWaterAroundPosition(p33.spherePosition, v45) then
            Terrain:FillBall(p33.spherePosition, p33.sphereRadius, Enum.Material.Air)
        end
    end

    local t2 = {}
    local clones = {}

    for _, part in (workspace:GetPartBoundsInRadius(p33.spherePosition, p33.sphereRadius, p33.overlapParams)) do
        if not CollectionService:HasTag(part, VoxelDestructionConsts.VOXEL_INDESTRUCTIBLE_TAG_NAME)
            and (not p33.partsOnly or part:IsA("Part"))
            and part.CanCollide
            and part.Transparency ~= 1 then
            local v46 = part:GetAttribute(VoxelDestructionConsts.VOXEL_SIZE_ATTR_NAME)
                or (if p33.voxelSize then p33.voxelSize else Vector3.new(1, 1, 1))

            if part.Size.Magnitude <= v46.Magnitude + 0.1 then
                if p33.fx then
                    tossDebris(p33.spherePosition, part.Position, v46, part)
                end

                if p33.copy then
                    table.insert(t2, { part, part.Parent })
                    part.Parent = nil
                else
                    part:Destroy()
                end
            else
                local CFrame = part.CFrame
                local v47 = part.Size / v46
                local v48 = -(v46 + Vector3.new(math.round(v47.X), math.round(v47.Y), (math.round(v47.Z))) * v46) / 2
                local v49 = CFrame - CFrame.Position + p33.spherePosition
                local v50 = Vector3.new(1, 1, 1) * p33.sphereRadius * 2 + v46 * 2
                local v51, v54 = alignToVoxelGrid(CFrame:ToObjectSpace(v49), v50, v46, v48)
                local v52 = v54
                local cframe = CFrame:ToWorldSpace(v51)
                local clone = part

                if p33.copy then
                    clone = part:Clone()
                    clone.Parent = part.Parent
                    table.insert(t2, { part, part.Parent })
                    part.Parent = nil
                end

                local filterDescendantsInstances = { clone }
                local v53 = cut(cframe, v52, filterDescendantsInstances)

                table.insert(clones, clone)
                TableUtils.concatInPlace(clones, v53)

                local overlapParams = OverlapParams.new()

                overlapParams.FilterType = Enum.RaycastFilterType.Include
                overlapParams.FilterDescendantsInstances = filterDescendantsInstances

                local parts: vector = workspace:GetPartBoundsInBox(
                    cframe,
                    v52 - Vector3.new(0.1, 0.1, 0.1),
                    overlapParams
                )

                for i = 1, #parts do
                    local part = parts[i]
                    local CFrame2 = part.CFrame
                    local Size = part.Size
                    local v55, v56 = alignToVoxelGrid(CFrame:ToObjectSpace(CFrame2), Size, v46, v48)

                    table.insert(
                        clones,
                        (decompose(
                            CFrame:ToWorldSpace(v55),
                            v56,
                            v46,
                            p33.spherePosition,
                            p33.sphereRadius,
                            clone,
                            p33.fx
                        ))
                    )
                    part:Destroy()
                end
            end
        end
    end

    return function()
        for _, value in t2 do
            pcall(function()
                value[1].Parent = value[2]
            end)
        end

        for _, value2 in clones do
            value2:Destroy()
        end
    end
end

local toRestoreVoxelDestructionQueues = {}
local v1

function VoxelDestructionUtils.addToRestoreVoxelDestructionQueue(toRestoreVoxelDestructionQueue)
    if v1 then
        task.cancel(v1)
        v1 = nil
    end

    table.insert(toRestoreVoxelDestructionQueues, toRestoreVoxelDestructionQueue)

    local NetworkPing = Players.LocalPlayer:GetNetworkPing()

    if RunService:IsStudio() then
        NetworkPing = math.max(NetworkPing, 0.15)
    end

    v1 = task.delay(2 * NetworkPing + 0.1, function()
        for i = #toRestoreVoxelDestructionQueues, 1, -1 do
            toRestoreVoxelDestructionQueues[i]()
        end

        table.clear(toRestoreVoxelDestructionQueues)
    end)
end

return VoxelDestructionUtils
