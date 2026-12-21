local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BriefcaseConsts = require(ReplicatedStorage.AirDrop.BriefcaseConsts)

local function getQuatBtwn(p1, p2, p3)
    local dot = p1:Dot(p2)
    local cross = p1:Cross(p2)

    if dot < -0.99999 then
        return CFrame.fromAxisAngle(p3, 3.141592653589793)
    end

    return CFrame.new(0, 0, 0, cross.x, cross.y, cross.z, 1 + dot)
end

local BriefcaseUtils = {}

function BriefcaseUtils.getOrigin(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.ORIGIN_ATTR_NAME)
end

function BriefcaseUtils.setOrigin(briefcase, origin)
    briefcase:SetAttribute(BriefcaseConsts.ORIGIN_ATTR_NAME, origin)
end

function BriefcaseUtils.getTarget(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.TARGET_ATTR_NAME)
end

function BriefcaseUtils.setTarget(briefcase, target)
    briefcase:SetAttribute(BriefcaseConsts.TARGET_ATTR_NAME, target)
end

function BriefcaseUtils.getTargetNormal(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.TARGET_NORMAL_ATTR_NAME)
end

function BriefcaseUtils.setTargetNormal(briefcase, targetNormal)
    briefcase:SetAttribute(BriefcaseConsts.TARGET_NORMAL_ATTR_NAME, targetNormal)
end

function BriefcaseUtils.getCollected(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.COLLECTED_ATTR_NAME)
end

function BriefcaseUtils.setCollected(briefcase, collected)
    briefcase:SetAttribute(BriefcaseConsts.COLLECTED_ATTR_NAME, collected)
end

function BriefcaseUtils.getCollectedChangedSignal(briefcase)
    return briefcase:GetAttributeChangedSignal(BriefcaseConsts.COLLECTED_ATTR_NAME)
end

function BriefcaseUtils.getBornAt(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.BORN_AT_ATTR_NAME)
end

function BriefcaseUtils.setBornAt(briefcase, bornAt)
    briefcase:SetAttribute(BriefcaseConsts.BORN_AT_ATTR_NAME, bornAt)
end

function BriefcaseUtils.getSpeed(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.SPEED_ATTR_NAME)
end

function BriefcaseUtils.setSpeed(briefcase, speed)
    briefcase:SetAttribute(BriefcaseConsts.SPEED_ATTR_NAME, speed)
end

function BriefcaseUtils.getLanded(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.LANDED_ATTR_NAME)
end

function BriefcaseUtils.setLanded(briefcase, landed)
    briefcase:SetAttribute(BriefcaseConsts.LANDED_ATTR_NAME, landed)
end

function BriefcaseUtils.getLandedTime(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.BRIEFCASE_LANDING_TIME_ATTRIBUTE_NAME)
end

function BriefcaseUtils.setLandedTime(briefcase, landedTime)
    briefcase:SetAttribute(BriefcaseConsts.BRIEFCASE_LANDING_TIME_ATTRIBUTE_NAME, landedTime)
end

function BriefcaseUtils.getRarityProbabilities(instance)
    local briefcaseRarityProbabilitiesFolder = instance:FindFirstChild(BriefcaseConsts.BRIEFCASE_RARITY_PROBABILITIES_FOLDER_NAME)

    assert(briefcaseRarityProbabilitiesFolder, "No rarity folder found")

    local rarityProbabilities = {}

    for _, child in briefcaseRarityProbabilitiesFolder:GetChildren() do
        rarityProbabilities[child.Name] = child.Value
    end

    return rarityProbabilities
end

function BriefcaseUtils.getTimeSinceBriefcaseLanded(instance)
    local landedTime = BriefcaseUtils.getLandedTime(instance)

    assert(landedTime, "Briefcase hasn't landed yet but trying to collect reward")

    return workspace:GetServerTimeNow() - landedTime
end

function BriefcaseUtils.setBriefcaseActiveDurationStart(briefcase, briefcaseActiveDurationStart)
    briefcase:SetAttribute(BriefcaseConsts.BRIEFCASE_ACTIVE_DURATION_START, briefcaseActiveDurationStart)
end

function BriefcaseUtils.getBriefcaseActiveDurationStart(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.BRIEFCASE_ACTIVE_DURATION_START)
end

function BriefcaseUtils.getBriefcaseActiveDuration(instance)
    return if BriefcaseUtils.getBriefcaseActiveDurationStart(instance) then workspace:GetServerTimeNow() - BriefcaseUtils.getBriefcaseActiveDurationStart(instance) else nil
end

function BriefcaseUtils.setRarityProbabilities(parent, p4)
    if typeof(p4) ~= "table" then
        print(p4)
        error("Invalid rarityProbs given")
    end

    local briefcaseRarityProbabilitiesFolder = parent:FindFirstChild(BriefcaseConsts.BRIEFCASE_RARITY_PROBABILITIES_FOLDER_NAME)

    if not briefcaseRarityProbabilitiesFolder then
        briefcaseRarityProbabilitiesFolder = Instance.new("Folder")
        briefcaseRarityProbabilitiesFolder.Name = BriefcaseConsts.BRIEFCASE_RARITY_PROBABILITIES_FOLDER_NAME
        briefcaseRarityProbabilitiesFolder.Parent = parent
    end

    for name, value in p4 do
        local child = briefcaseRarityProbabilitiesFolder:FindFirstChild(name)

        if not child then
            child = Instance.new("NumberValue")
            child.Name = name
            child.Parent = briefcaseRarityProbabilitiesFolder
        end

        child.Value = value
    end

    for _, child in briefcaseRarityProbabilitiesFolder:GetChildren() do
        if not p4[tonumber(child.Name)] then
            child:Destroy()
        end
    end

    return true
end

function BriefcaseUtils.getLandedChangedSignal(briefcase)
    return briefcase:GetAttributeChangedSignal(BriefcaseConsts.LANDED_ATTR_NAME)
end

function BriefcaseUtils.getOpenDuration(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.OPEN_DURATION_ATTRIBUTE_NAME)
end

function BriefcaseUtils.setOpenDuration(briefcase, openDuration)
    briefcase:SetAttribute(BriefcaseConsts.OPEN_DURATION_ATTRIBUTE_NAME, openDuration)

    return true
end

function BriefcaseUtils.getPositionAt(p5, start, goal, p6)
    if p6 < p5 then
        p5 = p6
    end

    local alpha = p5 / p6

    return start + (goal - start) * alpha
end

function BriefcaseUtils.getCFrameAt(p7, p8, p9, goal, p10)
    if p10 < p7 then
        p7 = p10
    end

    local v1 = p7 / p10
    local v2 = p7 % 6.283185307179586
    local v3 = if p10 - 1 < p7 then (p7 - p10) / 1 + 1 else 0
    local alpha = v3 * v3
    local v4 = p9 - p8

    return getQuatBtwn(Vector3.new(0, 1, 0), (Vector3.new(0, 1, 0)):lerp(goal, alpha), Vector3.new(0, 0, 1)) * CFrame.Angles(
        math.cos(v2) * 0.2 * (1 - alpha),
        v2,
        math.sin(v2) * 0.2 * (1 - alpha)
    ) + p8 + v4 * v1
end

function BriefcaseUtils.setLastEPress(briefcase, lastEPress)
    briefcase:SetAttribute(BriefcaseConsts.LAST_E_PRESS_ATTR_NAME, lastEPress)

    return true
end

function BriefcaseUtils.getLastEPress(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.LAST_E_PRESS_ATTR_NAME)
end

function BriefcaseUtils.setIsCurrentlyEPressed(briefcase, isCurrentlyEPressed)
    briefcase:SetAttribute(BriefcaseConsts.IS_CURRENTLY_E_PRESSED_ATTR_NAME, isCurrentlyEPressed)

    return true
end

function BriefcaseUtils.getIsCurrentlyEPressed(briefcase)
    return briefcase:GetAttribute(BriefcaseConsts.IS_CURRENTLY_E_PRESSED_ATTR_NAME)
end

return BriefcaseUtils
