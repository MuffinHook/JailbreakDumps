local CFrameSerializer = {}
local Bitbuf = require(script.Parent.Bitbuf)
local Base85 = require(script.Parent.Base85)

local function isAxisAligned(cframe)
    local t1 = { cframe:GetComponents() }
    local n1 = 0
    local n2 = 0

    for i = 4, 12 do
        local v1 = t1[i]
        local v2 = math.abs(v1)

        if v2 == 1 then
            n2 += 1
        elseif v2 == 0 then
            n1 += 1
        end
    end

    return n1 == 6 and n2 == 3
end

local function toNormalId(p1)
    for _, enumItem in ipairs(Enum.NormalId:GetEnumItems()) do
        if Vector3.FromNormalId(enumItem):Dot(p1) == 1 then
            return enumItem.Value
        end
    end

    return -1
end

local function isLegalOrientId(p2)
    return math.floor(p2 / 6) % 3 ~= p2 % 3
end

local function getOrientId(cframe)
    if not isAxisAligned(cframe) then
        return -1
    end

    local v3 = toNormalId(cframe.RightVector)
    local v4 = toNormalId(cframe.UpVector)
    local orientId = 6 * v3 + v4

    if math.floor(orientId / 6) % 3 == orientId % 3 then
        return -1
    end

    return orientId
end

local function encodeMatrix(cframe)
    local v5, v8, v9, v10, v11, v12, v13, v14, v15 = select(4, cframe:GetComponents())
    local v6 = v5 + v11 + v15
    local n3 = 2
    local v7, v16, v17, v18

    if v6 > 0 then
        n3 *= math.sqrt(1 + v6)
        v18 = n3 / 4
        v7 = (v14 - v12) / n3
        v16 = (v9 - v13) / n3
        v17 = (v10 - v8) / n3
    elseif v11 < v5 and v15 < v5 then
        n3 *= math.sqrt(1 + v5 - v11 - v15)
        v18 = (v14 - v12) / n3
        v7 = n3 / 4
        v16 = (v10 + v8) / n3
        v17 = (v9 + v13) / n3
    elseif v15 < v11 then
        n3 *= math.sqrt(1 - v5 + v11 - v15)
        v18 = (v9 - v13) / n3
        v7 = (v10 + v8) / n3
        v16 = n3 / 4
        v17 = (v14 + v12) / n3
    else
        n3 *= math.sqrt(1 - v5 - v11 + v15)
        v18 = (v10 - v8) / n3
        v7 = (v9 + v13) / n3
        v16 = (v14 + v12) / n3
        v17 = n3 / 4
    end

    return { v7, v16, v17, v18 }
end

function CFrameSerializer.encode(cframe)
    local bitbuf = Bitbuf.new()
    local Position = cframe.Position

    bitbuf:WriteFloat(32, Position.X)
    bitbuf:WriteFloat(32, Position.Y)
    bitbuf:WriteFloat(32, Position.Z)

    local isAxisAligned2 = isAxisAligned(cframe)
    local v19

    if not isAxisAligned2 then
        v19 = -1
    else
        local v21 = toNormalId(cframe.RightVector)
        local v22 = toNormalId(cframe.UpVector)
        local v23 = 6 * v21 + v22

        v19 = if math.floor(v23 / 6) % 3 == v23 % 3 then -1 else v23
    end

    bitbuf:WriteByte(v19 + 1)

    if v19 < 0 then
        local v24 = encodeMatrix(cframe)

        bitbuf:WriteByte(#v24)

        for _, value in ipairs(v24) do
            bitbuf:WriteFloat(32, value)
        end
    end

    local v20 = bitbuf:String()

    return Base85.encode(v20)
end

function CFrameSerializer.decode(p3)
    local v25, v29 = Base85.decode(p3)

    if v25 then
        assert(v25)
    end

    local v26 = Bitbuf.fromString(v29)
    local x = v26:ReadFloat(32)
    local y = v26:ReadFloat(32)
    local z = v26:ReadFloat(32)
    local v27 = v26:ReadByte()

    if v27 > 0 then
        v27 -= 1

        if math.floor(v27 / 6) % 3 ~= v27 % 3 then
            local vector = Vector3.new(x, y, z)
            local vector2 = Vector3.FromNormalId(v27 / 6)
            local vector3 = Vector3.FromNormalId(v27 % 6)

            return CFrame.fromMatrix(vector, vector2, vector3)
        end

        return CFrame.new(x, y, z)
    end

    local count = v26:ReadByte()
    local v28 = table.create(count)

    for i = 1, count do
        v28[i] = v26:ReadFloat(32)
    end

    return CFrame.new(x, y, z, unpack(v28))
end

return CFrameSerializer
