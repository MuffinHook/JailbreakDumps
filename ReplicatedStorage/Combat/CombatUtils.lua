local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CombatConsts = require(ReplicatedStorage.Combat.CombatConsts)
local CombatUtils = {}

function CombatUtils.getRootPartHitRadius(combat)
    if combat.Name ~= "HumanoidRootPart" then
        warn("HumanoidRootPart expected")
    end

    return combat:GetAttribute(CombatConsts.ROOT_PART_HIT_RADIUS_ATTR_NAME) or CombatConsts.DEFAULT_ROOT_PART_HIT_RADIUS
end

function CombatUtils.setRootPartHitRadius(combat, rootPartHitRadius: number)
    if combat.Name ~= "HumanoidRootPart" then
        warn("HumanoidRootPart expected")
    end

    combat:SetAttribute(CombatConsts.ROOT_PART_HIT_RADIUS_ATTR_NAME, rootPartHitRadius)
end

return CombatUtils
