local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuardNPCConsts = require(ReplicatedStorage.GuardNPC.GuardNPCConsts)
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local GuardNPCUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, GuardNPCConsts.TAG_NAME), "Obj does not have guard npc tag")
end

function GuardNPCUtils.setBulletSpread(obj, bulletSpread)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, GuardNPCConsts.TAG_NAME), "Obj does not have guard npc tag")
    obj:SetAttribute(GuardNPCConsts.BULLET_SPREAD_ATTR_NAME, bulletSpread)

    return true
end

function GuardNPCUtils.getBulletSpread(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, GuardNPCConsts.TAG_NAME), "Obj does not have guard npc tag")

    return obj:GetAttribute(GuardNPCConsts.BULLET_SPREAD_ATTR_NAME)
end

function GuardNPCUtils.getTriggerPressFreq(guardNPC)
    return guardNPC:GetAttribute(GuardNPCConsts.TRIGGER_PRESS_FREQ_ATTR_NAME)
end

function GuardNPCUtils.getTriggerPressFreqChanged(guardNPC)
    return guardNPC:GetAttributeChangedSignal(GuardNPCConsts.TRIGGER_PRESS_FREQ_ATTR_NAME)
end

function GuardNPCUtils.setTriggerPressFreq(guardNPC, triggerPressFreq)
    guardNPC:SetAttribute(GuardNPCConsts.TRIGGER_PRESS_FREQ_ATTR_NAME, triggerPressFreq)

    return true
end

function GuardNPCUtils.getItemName(guardNPC)
    return guardNPC:GetAttribute(GuardNPCConsts.ITEM_NAME_ATTR_NAME)
end

function GuardNPCUtils.setItemName(guardNPC, itemName)
    guardNPC:SetAttribute(GuardNPCConsts.ITEM_NAME_ATTR_NAME, itemName)

    return true
end

function GuardNPCUtils.getItemNameChangedSignal(guardNPC)
    return guardNPC:GetAttributeChangedSignal(GuardNPCConsts.ITEM_NAME_ATTR_NAME)
end

function GuardNPCUtils.setDefenseTargetType(parent, defenseTargetType)
    parent:SetAttribute(GuardNPCConsts.DEFENSE_TARGET_TYPE_ATTR_NAME, defenseTargetType)
end

function GuardNPCUtils.getDefenseTargetType(guardNPC)
    return guardNPC:GetAttribute(GuardNPCConsts.DEFENSE_TARGET_TYPE_ATTR_NAME)
end

function GuardNPCUtils.setDefenseTarget(parent, value)
    if value:IsA("BasePart") then
        GuardNPCUtils.setDefenseTargetType(parent, NPCConsts.DEST_TYPE.OBJ)

        local defenseObjValue = parent:FindFirstChild(GuardNPCConsts.DEFENSE_OBJ_VALUE_NAME)

        if not defenseObjValue then
            defenseObjValue = Instance.new("ObjectValue")
            defenseObjValue.Name = GuardNPCConsts.DEFENSE_OBJ_VALUE_NAME
            defenseObjValue.Value = nil
            defenseObjValue.Parent = parent
        end

        defenseObjValue.Value = value
    else
        error("Unknown target type")
    end

    return true
end

function GuardNPCUtils.getDefenseTarget(instance)
    if GuardNPCUtils.getDefenseTargetType(instance) == NPCConsts.DEST_TYPE.OBJ then
        return instance:FindFirstChild(GuardNPCConsts.DEFENSE_OBJ_VALUE_NAME).Value
    end
end

function GuardNPCUtils.getDefenseTargetPos(instance)
    if GuardNPCUtils.getDefenseTargetType(instance) == NPCConsts.DEST_TYPE.OBJ then
        return instance:FindFirstChild(GuardNPCConsts.DEFENSE_OBJ_VALUE_NAME).Value.Position
    end
end

function GuardNPCUtils.setIsDocile(obj, isDocile)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, GuardNPCConsts.TAG_NAME), "Obj does not have guard npc tag")
    obj:SetAttribute(GuardNPCConsts.IS_DOCILE_ATTR_NAME, isDocile)

    return true
end

function GuardNPCUtils.getIsDocile(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, GuardNPCConsts.TAG_NAME), "Obj does not have guard npc tag")

    return obj:GetAttribute(GuardNPCConsts.IS_DOCILE_ATTR_NAME)
end

function GuardNPCUtils.setMaxAllowedShootDistanceFromDefenseTarget(guardNPC, maxAllowedShootDistanceFromDefenseTarget)
    guardNPC:SetAttribute(
        GuardNPCConsts.MAX_ALLOWED_SHOOT_DIST_FROM_DEFENSE_TARGET_ATTR_NAME,
        maxAllowedShootDistanceFromDefenseTarget
    )

    return true
end

function GuardNPCUtils.getMaxAllowedShootDistanceFromDefenseTarget(guardNPC, _)
    return guardNPC:GetAttribute(GuardNPCConsts.MAX_ALLOWED_SHOOT_DIST_FROM_DEFENSE_TARGET_ATTR_NAME)
end

function GuardNPCUtils.setMaxShootDist(guardNPC, maxShootDist)
    guardNPC:SetAttribute(GuardNPCConsts.MAX_SHOOT_DIST_ATTR_NAME, maxShootDist)

    return true
end

function GuardNPCUtils.getMaxShootDist(guardNPC)
    return guardNPC:GetAttribute(GuardNPCConsts.MAX_SHOOT_DIST_ATTR_NAME)
end

function GuardNPCUtils.setIsTargetingInvolvedPlayer(guardNPC, isTargetingInvolvedPlayer)
    guardNPC:SetAttribute(GuardNPCConsts.TARGETING_INVOLVED_PLAYER_ATTR_NAME, isTargetingInvolvedPlayer)

    return true
end

function GuardNPCUtils.getIsTargetingInvolvedPlayer(guardNPC)
    return guardNPC:GetAttribute(GuardNPCConsts.TARGETING_INVOLVED_PLAYER_ATTR_NAME)
end

function GuardNPCUtils.clearDamager(instance, p2)
    local damagersFolder = instance:FindFirstChild(GuardNPCConsts.DAMAGERS_FOLDER_NAME)

    if damagersFolder then
        local child = damagersFolder:FindFirstChild((tostring(p2)))

        if child then
            child:Destroy()

            return true
        end
    end

    return false
end

function GuardNPCUtils.addDamager(parent, name, p3)
    local damagersFolder = parent:FindFirstChild(GuardNPCConsts.DAMAGERS_FOLDER_NAME)

    if not damagersFolder then
        damagersFolder = Instance.new("Folder")
        damagersFolder.Name = GuardNPCConsts.DAMAGERS_FOLDER_NAME
        damagersFolder.Parent = parent
    end

    local child = damagersFolder:FindFirstChild((tostring(name)))

    if not child then
        child = Instance.new("NumberValue")
        child.Name = name
        child.Parent = damagersFolder
        child.Value = 0
    end

    child.Value += p3

    return true
end

function GuardNPCUtils.getDamagers(instance)
    local damagersFolder = instance:FindFirstChild(GuardNPCConsts.DAMAGERS_FOLDER_NAME)

    if not damagersFolder then
        return nil
    end

    local damagers = {}

    for _, child in damagersFolder:GetChildren() do
        damagers[tonumber(child.Name)] = child.Value
    end

    return damagers
end

return GuardNPCUtils
