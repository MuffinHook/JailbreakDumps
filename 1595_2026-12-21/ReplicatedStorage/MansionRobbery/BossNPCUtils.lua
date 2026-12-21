local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local BossNPCConsts = require(ReplicatedStorage.MansionRobbery.BossNPCConsts)
local BossNPCUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")
end

function BossNPCUtils.setMovementState(obj, movementState)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")
    obj:SetAttribute(BossNPCConsts.MOVEMENT_STATE_ATTR_NAME, movementState)

    return true
end

function BossNPCUtils.getMovementState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")

    return obj:GetAttribute(BossNPCConsts.MOVEMENT_STATE_ATTR_NAME)
end

function BossNPCUtils.getMovementStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")

    return obj:GetAttributeChangedSignal(BossNPCConsts.MOVEMENT_STATE_ATTR_NAME)
end

function BossNPCUtils.setAttackState(obj, attackState)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")
    obj:SetAttribute(BossNPCConsts.ATTACK_STATE_ATTR_NAME, attackState)
end

function BossNPCUtils.getAttackState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")

    return obj:GetAttribute(BossNPCConsts.ATTACK_STATE_ATTR_NAME)
end

function BossNPCUtils.getAttackStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, BossNPCConsts.TAG_NAME), "Obj does not have tag")

    return obj:GetAttributeChangedSignal(BossNPCConsts.ATTACK_STATE_ATTR_NAME)
end

return BossNPCUtils
