local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SeekingMissileConsts = require(ReplicatedStorage.SeekingMissile.SeekingMissileConsts)
local SeekingMissileUtils = {}

function SeekingMissileUtils.getAccel(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.ACCEL_ATTR_NAME)
end

function SeekingMissileUtils.setAccel(seekingMissile, accel)
    seekingMissile:SetAttribute(SeekingMissileConsts.ACCEL_ATTR_NAME, accel)
end

function SeekingMissileUtils.getLifeSpan(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.LIFE_SPAN_ATTR_NAME)
end

function SeekingMissileUtils.setLifeSpan(seekingMissile, lifeSpan)
    seekingMissile:SetAttribute(SeekingMissileConsts.LIFE_SPAN_ATTR_NAME, lifeSpan)
end

function SeekingMissileUtils.getSeekAfterDuration(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.SEEK_AFTER_DURATION_ATTR_NAME)
end

function SeekingMissileUtils.setSeekAfterDuration(seekingMissile, seekAfterDuration)
    seekingMissile:SetAttribute(SeekingMissileConsts.SEEK_AFTER_DURATION_ATTR_NAME, seekAfterDuration)
end

function SeekingMissileUtils.getNoImprovementExplodeDuration(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.NO_IMPROVEMENT_EXPLODE_DURATION_ATTR_NAME)
end

function SeekingMissileUtils.setNoImprovementExplodeDuration(seekingMissile, noImprovementExplodeDuration)
    seekingMissile:SetAttribute(
        SeekingMissileConsts.NO_IMPROVEMENT_EXPLODE_DURATION_ATTR_NAME,
        noImprovementExplodeDuration
    )
end

function SeekingMissileUtils.getConnectHitAfterDuration(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.CONNECT_HIT_AFTER_DURATION_ATTR_NAME)
end

function SeekingMissileUtils.setConnectHitAfterDuration(seekingMissile, connectHitAfterDuration)
    seekingMissile:SetAttribute(SeekingMissileConsts.CONNECT_HIT_AFTER_DURATION_ATTR_NAME, connectHitAfterDuration)
end

function SeekingMissileUtils.getDropDuration(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.DROP_DURATION_ATTR_NAME)
end

function SeekingMissileUtils.setDropDuration(seekingMissile, dropDuration)
    seekingMissile:SetAttribute(SeekingMissileConsts.DROP_DURATION_ATTR_NAME, dropDuration)
end

function SeekingMissileUtils.getApplyingThrust(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.APPLYING_THRUST_ATTR_NAME)
end

function SeekingMissileUtils.getApplyingThrustChangedSignal(seekingMissile)
    return seekingMissile:GetAttributeChangedSignal(SeekingMissileConsts.APPLYING_THRUST_ATTR_NAME)
end

function SeekingMissileUtils.setApplyingThrust(seekingMissile, applyingThrust)
    seekingMissile:SetAttribute(SeekingMissileConsts.APPLYING_THRUST_ATTR_NAME, applyingThrust)
end

function SeekingMissileUtils.getTargetPos(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.TARGET_POS_ATTR_NAME)
end

function SeekingMissileUtils.getTargetPosChangedSignal(seekingMissile)
    return seekingMissile:GetAttributeChangedSignal(SeekingMissileConsts.TARGET_POS_ATTR_NAME)
end

function SeekingMissileUtils.setTargetPos(seekingMissile, targetPos)
    seekingMissile:SetAttribute(SeekingMissileConsts.TARGET_POS_ATTR_NAME, targetPos)
end

function SeekingMissileUtils.getForwardDrag(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.FORWARD_DRAG_ATTR_NAME)
end

function SeekingMissileUtils.setForwardDrag(seekingMissile, forwardDrag)
    seekingMissile:SetAttribute(SeekingMissileConsts.FORWARD_DRAG_ATTR_NAME, forwardDrag)
end

function SeekingMissileUtils.getLateralDrag(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.LATERAL_DRAG_ATTR_NAME)
end

function SeekingMissileUtils.setLateralDrag(seekingMissile, lateralDrag)
    seekingMissile:SetAttribute(SeekingMissileConsts.LATERAL_DRAG_ATTR_NAME, lateralDrag)
end

function SeekingMissileUtils.getAlignResponsiveness(seekingMissile)
    return seekingMissile:GetAttribute(SeekingMissileConsts.ALIGN_RESPONSIVENESS_ATTR_NAME)
end

function SeekingMissileUtils.setAlignResponsiveness(seekingMissile, alignResponsiveness)
    seekingMissile:SetAttribute(SeekingMissileConsts.ALIGN_RESPONSIVENESS_ATTR_NAME, alignResponsiveness)
end

return SeekingMissileUtils
