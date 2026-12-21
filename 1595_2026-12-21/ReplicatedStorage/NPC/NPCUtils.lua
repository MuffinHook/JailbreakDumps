local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local NPCUtils = {}

function NPCUtils.getTargetType(npc)
    return npc:GetAttribute(NPCConsts.DEST_TYPE_ATTR_NAME)
end

function NPCUtils.setTargetType(npc, targetType: number)
    npc:SetAttribute(NPCConsts.DEST_TYPE_ATTR_NAME, targetType)
end

function NPCUtils.getTarget(npc)
    local targetType = NPCUtils.getTargetType(npc)

    if targetType == NPCConsts.DEST_TYPE.POS or targetType == NPCConsts.DEST_TYPE.IDLE then
        return npc:GetAttribute(NPCConsts.DEST_POS_ATTR_NAME)
    end

    if targetType == NPCConsts.DEST_TYPE.OBJ then
        local destObjValue = npc:FindFirstChild(NPCConsts.DEST_OBJ_VALUE_NAME)

        if destObjValue then
            return destObjValue.Value
        end
    end

    return nil
end

function NPCUtils.setTarget(npc, value, targetType: number?)
    if targetType == nil then
        if typeof(value) == "Vector3" then
            targetType = NPCConsts.DEST_TYPE.POS
        elseif typeof(value) == "Instance" and value:IsA("BasePart") or value == nil then
            targetType = NPCConsts.DEST_TYPE.OBJ
        else
            error("Unknown targetType")
        end
    end

    if targetType == NPCConsts.DEST_TYPE.POS or targetType == NPCConsts.DEST_TYPE.IDLE then
        npc:SetAttribute(NPCConsts.DEST_POS_ATTR_NAME, value)
    elseif targetType == NPCConsts.DEST_TYPE.OBJ then
        local destObjValue = npc:FindFirstChild(NPCConsts.DEST_OBJ_VALUE_NAME)

        if not destObjValue then
            error("Could not find destObj")
        end

        destObjValue.Value = value
    end

    if NPCUtils.getTargetType(npc) ~= targetType then
        NPCUtils.setTargetType(npc, targetType)
    end
end

function NPCUtils.setHomePosition(npc, homePosition)
    npc:SetAttribute(NPCConsts.HOME_POSITION_OBJ_NAME, homePosition)
end

function NPCUtils.getHomePosition(npc)
    return npc:GetAttribute(NPCConsts.HOME_POSITION_OBJ_NAME)
end

function NPCUtils.getLookAtType(npc)
    return npc:GetAttribute(NPCConsts.LOOK_AT_TYPE_ATTR_NAME)
end

function NPCUtils.setLookAtType(npc, lookAtType: number)
    npc:SetAttribute(NPCConsts.LOOK_AT_TYPE_ATTR_NAME, lookAtType)
end

function NPCUtils.getLookAt(npc)
    local lookAtType = NPCUtils.getLookAtType(npc)

    if lookAtType == NPCConsts.DEST_TYPE.POS or lookAtType == NPCConsts.DEST_TYPE.IDLE then
        return npc:GetAttribute(NPCConsts.LOOK_AT_POS_ATTR_NAME)
    end

    if lookAtType == NPCConsts.DEST_TYPE.OBJ then
        local lookAtObjValue = npc:FindFirstChild(NPCConsts.LOOK_AT_OBJ_VALUE_NAME)

        if lookAtObjValue then
            return lookAtObjValue.Value
        end
    end

    return nil
end

function NPCUtils.setLookAt(npc, value, lookAtType: number?)
    if lookAtType == nil then
        if typeof(value) == "Vector3" then
            lookAtType = NPCConsts.DEST_TYPE.POS
        elseif typeof(value) == "Instance" and value:IsA("BasePart") or value == nil then
            lookAtType = NPCConsts.DEST_TYPE.OBJ
        else
            error("Unknown targetType")
        end
    end

    if lookAtType == NPCConsts.DEST_TYPE.POS or lookAtType == NPCConsts.DEST_TYPE.IDLE then
        npc:SetAttribute(NPCConsts.LOOK_AT_POS_ATTR_NAME, value)
    elseif lookAtType == NPCConsts.DEST_TYPE.OBJ then
        local lookAtObjValue = npc:FindFirstChild(NPCConsts.LOOK_AT_OBJ_VALUE_NAME)

        if not lookAtObjValue then
            error("Could not find destObj")
        end

        lookAtObjValue.Value = value
    end

    if NPCUtils.getLookAtType(npc) ~= lookAtType then
        NPCUtils.setLookAtType(npc, lookAtType)
    end
end

function NPCUtils.getNetworkOwner(npc)
    local networkOwnerId = npc:GetAttribute(NPCConsts.NETWORK_OWNER_ID_ATTR_NAME)

    if not networkOwnerId then
        return
    end

    return Players:GetPlayerByUserId(networkOwnerId)
end

function NPCUtils.setExtrapolateTargetMovement(npc, extrapolateTargetMovement: boolean)
    return npc:SetAttribute(NPCConsts.EXTRAPOLATE_TARGET_MOVEMENT_ATTR_NAME, extrapolateTargetMovement)
end

function NPCUtils.getExtrapolateTargetMovement(npc)
    return npc:GetAttribute(NPCConsts.EXTRAPOLATE_TARGET_MOVEMENT_ATTR_NAME)
end

function NPCUtils.setCustomNetworkOwnership(npc, customNetworkOwnership: boolean)
    npc:SetAttribute(NPCConsts.CUSTOM_NETWORK_OWNERSHIP_ATTR_NAME, customNetworkOwnership)
end

function NPCUtils.getCustomNetworkOwnership(npc)
    return npc:GetAttribute(NPCConsts.CUSTOM_NETWORK_OWNERSHIP_ATTR_NAME)
end

return NPCUtils
