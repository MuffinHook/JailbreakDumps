local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminPermUtils = require(ReplicatedStorage.App.AdminPermUtils)
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local RunConsts = require(ReplicatedStorage.App.RunConsts)
local t1 = { 606723718, 2837719, 2025110 }
local userIds = { 174178041, 5613127327, 820499, 75308445, 55124844, 2235908458, 391034465 }
local CmdrPermission = {}

CmdrPermission.Help = true
CmdrPermission.UserAlias = true

local t2 = {
    groupId = 3059674,
    minRank = 253
}
local t3 = {
    groupId = 5770760,
    minRank = 100
}

if RunUtils.getEnv() == RunConsts.QA_NAME
    or RunUtils.getEnv() == RunConsts.DEV_NAME
    or RunUtils.getEnv() == RunConsts.STUDIO_NAME then
    CmdrPermission.DefaultAdmin = t3
    CmdrPermission.Op = {
        vipOwner = true,
        op = true,
        groupId = t3.groupId,
        minRank = t3.minRank,
        userIds = userIds
    }
    CmdrPermission.DefaultDebug = t3
    CmdrPermission.DefaultUtil = t3
    CmdrPermission.VipOwner = {
        vipOwner = true,
        groupId = t3.groupId,
        minRank = t3.minRank
    }
    CmdrPermission.Moderator = {
        groupId = t3.groupId,
        minRank = t3.minRank,
        userIds = userIds
    }
else
    CmdrPermission.DefaultAdmin = {
        userIds = t1
    }
    CmdrPermission.Op = {
        vipOwner = true,
        op = true,
        groupId = t2.groupId,
        minRank = t2.minRank,
        userIds = userIds
    }
    CmdrPermission.DefaultDebug = t2
    CmdrPermission.DefaultUtil = t2
    CmdrPermission.VipOwner = {
        vipOwner = true,
        groupId = t2.groupId,
        minRank = t2.minRank
    }
    CmdrPermission.Moderator = {
        groupId = t2.groupId,
        minRank = t2.minRank,
        userIds = userIds
    }
end

function CmdrPermission.isOp(player)
    return ReplicatedStorage:FindFirstChild("OpList"):FindFirstChild(player.UserId) ~= nil
end

function CmdrPermission.groupAllowed(player, group)
    assert(player ~= nil, "player missing")
    assert(player.Parent == game:GetService("Players"), "player is not a Player")
    assert(group ~= nil, "group missing")
    assert(typeof(group) == "string", "group must be a string")

    if RunUtils.isStudio() then
        return true
    end

    if (group == "VipOwner" or group == "Op")
        and workspace:GetAttribute("DisableOPCommandsLive")
        and not AdminPermUtils.isBadimo(player) then
        return false
    end

    local v1 = CmdrPermission[group]

    if v1 then
        if typeof(v1) == "boolean" then
            return true
        end

        if typeof(v1) == "table" then
            if v1.vipOwner then
                local VipOwnerId = ReplicatedStorage:FindFirstChild("VipOwnerId")

                if VipOwnerId then
                    assert(VipOwnerId.Value > 0, "vipOwnerId not > 0")

                    if player.UserId == VipOwnerId.Value then
                        return true
                    end
                end
            end

            if v1.op and CmdrPermission.isOp(player) or v1.userIds and table.find(v1.userIds, player.UserId) then
                return true
            end

            if v1.groupId then
                if v1.minRank then
                    if player:GetRankInGroup(v1.groupId) >= v1.minRank then
                        return true
                    end
                elseif player:IsInGroup(v1.groupId) then
                    return true
                end
            end
        end
    end

    return false
end

return CmdrPermission
