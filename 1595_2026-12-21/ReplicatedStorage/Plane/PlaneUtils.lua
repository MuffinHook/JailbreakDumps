local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlaneConsts = require(ReplicatedStorage.Plane.PlaneConsts)
local PlaneUtils = {}

function PlaneUtils.getOrigin(plane)
    return plane:GetAttribute(PlaneConsts.ORIGIN_ATTR_NAME)
end

function PlaneUtils.setOrigin(plane, origin)
    plane:SetAttribute(PlaneConsts.ORIGIN_ATTR_NAME, origin)
end

function PlaneUtils.getTarget(plane)
    return plane:GetAttribute(PlaneConsts.TARGET_ATTR_NAME)
end

function PlaneUtils.setTarget(plane, target)
    plane:SetAttribute(PlaneConsts.TARGET_ATTR_NAME, target)
end

function PlaneUtils.setTypeEnum(plane, typeEnum)
    plane:SetAttribute(PlaneConsts.AIR_DROP_TYPE_ENUM_ATTRIBUTE_NAME, typeEnum)

    return true
end

function PlaneUtils.getTypeEnum(plane)
    local airDropTypeEnum = plane:GetAttribute(PlaneConsts.AIR_DROP_TYPE_ENUM_ATTRIBUTE_NAME)

    assert(airDropTypeEnum, "Airdrop has no type")

    return airDropTypeEnum
end

function PlaneUtils.getBornAt(plane)
    return plane:GetAttribute(PlaneConsts.BORN_AT_ATTR_NAME)
end

function PlaneUtils.setBornAt(plane, bornAt)
    plane:SetAttribute(PlaneConsts.BORN_AT_ATTR_NAME, bornAt)
end

function PlaneUtils.getSpeed(plane)
    return plane:GetAttribute(PlaneConsts.SPEED_ATTR_NAME)
end

function PlaneUtils.setSpeed(plane, speed)
    plane:SetAttribute(PlaneConsts.SPEED_ATTR_NAME, speed)
end

function PlaneUtils.getDuration(p1, p2, p3)
    return (p2 - p1).Magnitude / p3
end

function PlaneUtils.getPositionAt(p4, p5, p6, p7, p8)
    local v1 = p4 / p8
    local v2 = p6 - p5
    local cross = v2.Unit:Cross(Vector3.new(0, 1, 0))
    local v3 = math.cos(p4)

    return p5 + v2 * v1 + cross * p7 * v3
end

return PlaneUtils
