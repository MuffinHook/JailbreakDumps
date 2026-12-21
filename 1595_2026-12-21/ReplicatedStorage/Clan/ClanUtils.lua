local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ClanConsts = require(ReplicatedStorage.Clan.ClanConsts)
local ClanUtils = {}

function ClanUtils.getFlagColorFromClanInfo(clanInfo)
    if clanInfo.FlagColorStr ~= nil then
        return (Color3.fromHex(clanInfo.FlagColorStr))
    end

    return nil
end

function ClanUtils.setFlagColorInClanInfo(clanInfo, p1: Color3)
    clanInfo.FlagColorStr = p1:ToHex()
end

function ClanUtils.getMemberInfoMapFromClanInfo(clanInfo)
    return clanInfo.MemberInfoMap
end

function ClanUtils.setMemberInfoInClanInfo(clanInfo, playerUserId, memberInfo)
    assert(typeof(playerUserId) == "number", "playerUserId must be a number")

    if memberInfo then
        clanInfo.MemberInfoMap[tostring(playerUserId)] = memberInfo
    else
        clanInfo.MemberInfoMap[tostring(playerUserId)] = nil
    end
end

function ClanUtils.getClanNameFromClanInfo(clanInfo)
    return clanInfo.Name
end

function ClanUtils.getOwnerUserIdFromClanInfo(clanInfo)
    return (tonumber(clanInfo.OwnerUserId))
end

function ClanUtils.setOwnerUserIdInClanInfo(clanInfo, ownerUserId: number?)
    assert(typeof(ownerUserId) == "number" or ownerUserId == nil, "ownerUserId must be a number or nil")
    clanInfo.OwnerUserId = ownerUserId
end

function ClanUtils.setAdminStatusInClanInfo(clanInfo, playerUserId: number, adminId)
    assert(typeof(playerUserId) == "number", "playerUserId must be a number")
    clanInfo.AdminIdMap[tostring(playerUserId)] = adminId
end

function ClanUtils.getAdminIdMapFromClanInfo(clanInfo)
    return clanInfo.AdminIdMap
end

function ClanUtils.getNameFromClanInfo(clanInfo)
    return clanInfo.Name
end

function ClanUtils.setNameInClanInfo(p2, name)
    p2.Name = name
end

function ClanUtils.getIsPlayerAdminFromClanInfo(clanInfo, playerUserId)
    assert(clanInfo ~= nil, "clanInfo must not be nil")
    assert(typeof(playerUserId) == "number", "playerUserId must be a number")

    return ClanUtils.getAdminIdMapFromClanInfo(clanInfo)[tostring(playerUserId)] == true
end

function ClanUtils.getJoinRequestUserIdMapFromClanInfo(clanInfo)
    return clanInfo.JoinRequestUserIdMap
end

function ClanUtils._createMembersOnlineFolder()
    local Folder = Instance.new("Folder")

    Folder.Name = ClanConsts.MEMBERS_ONLINE_OBJECT_NAME
    Folder.Parent = ReplicatedStorage

    return Folder
end

function ClanUtils._createMembersOnlineChangedVal(parent, clanId: string)
    assert(typeof(clanId) == "string", "clanId must be a string")

    local NumberValue = Instance.new("NumberValue")

    NumberValue.Name = clanId
    NumberValue.Value = 0
    NumberValue.Parent = parent

    return NumberValue
end

function ClanUtils.getNumMembersOnlineChangedSignal(clanId: string)
    return ClanUtils.getMembersOnlineChangedSignal(clanId)
end

function ClanUtils.getNumMembersOnline(clanId: string)
    assert(typeof(clanId) == "string", "clanId must be a string")

    local membersOnline = ClanUtils.getMembersOnline(clanId)

    if not membersOnline then
        return 0
    end

    local total = 0

    for _, _ in membersOnline do
        total += 1
    end

    return total
end

function ClanUtils.getMembersOnlineChangedSignal(clanId: string)
    assert(typeof(clanId) == "string", "clanId must be a string")

    local membersOnlineObject = ReplicatedStorage:FindFirstChild(ClanConsts.MEMBERS_ONLINE_OBJECT_NAME)

    if not membersOnlineObject then
        return
    end

    local child = membersOnlineObject:FindFirstChild(clanId)

    if not child then
        return
    end

    return child.Changed
end

function ClanUtils.getMembersOnline(clanId: string)
    assert(typeof(clanId) == "string", "clanId must be a string")

    local membersOnlineObject = ReplicatedStorage:FindFirstChild(ClanConsts.MEMBERS_ONLINE_OBJECT_NAME)

    if not membersOnlineObject then
        return
    end

    local child = membersOnlineObject:FindFirstChild(clanId)

    if not child then
        return
    end

    local seen = {}

    for _, child in child:GetChildren() do
        seen[child.Name] = true
    end

    return seen
end

function ClanUtils.setMembersOnlineMap(clanId: string, p3)
    assert(typeof(clanId) == "string", "clanId must be a string")

    local membersOnlineFolder = ReplicatedStorage:FindFirstChild(ClanConsts.MEMBERS_ONLINE_OBJECT_NAME)
        or ClanUtils._createMembersOnlineFolder()
    local membersOnlineChangedVal = membersOnlineFolder:FindFirstChild(clanId)
        or ClanUtils._createMembersOnlineChangedVal(membersOnlineFolder, clanId)

    p3 = p3 or {}

    for _, child in membersOnlineChangedVal:GetChildren() do
        assert(typeof(child.Name) == "string", "child.Name must be a string")

        if not p3[child.Name] then
            child:Destroy()
        end
    end

    for key, _ in p3 do
        assert(typeof(key) == "string", "membersOnlineMap keys must be strings")
    end

    for name, _ in p3 do
        if not membersOnlineChangedVal:FindFirstChild(name) then
            local BoolValue = Instance.new("BoolValue")

            BoolValue.Name = name
            BoolValue.Value = true
            BoolValue.Parent = membersOnlineChangedVal
        end
    end

    membersOnlineChangedVal.Value += 1
end

function ClanUtils.getCurrentClanIdChangedSignal(clan)
    return clan:GetAttributeChangedSignal(ClanConsts.CURRENT_CLAN_ID_ATTR_NAME)
end

function ClanUtils.setCurrentClanId(clan, clanId: string?)
    assert(typeof(clanId) == "string" or clanId == nil, "clanId must be a string")
    clan:SetAttribute(ClanConsts.CURRENT_CLAN_ID_ATTR_NAME, clanId)
end

function ClanUtils.getCurrentClanId(clan)
    return clan:GetAttribute(ClanConsts.CURRENT_CLAN_ID_ATTR_NAME)
end

function ClanUtils.setIsPlayerAdminCached(clan, value: boolean?)
    assert(typeof(value) == "boolean" or value == nil, "value must be a boolean or nil")
    clan:SetAttribute(ClanConsts.IS_PLAYER_CLAN_ADMIN_CACHED_ATTR_NAME, value)
end

function ClanUtils.getIsPlayerAdminCached(clan)
    return clan:GetAttribute(ClanConsts.IS_PLAYER_CLAN_ADMIN_CACHED_ATTR_NAME)
end

function ClanUtils.getIsPlayerAdminCachedChangedSignal(clan)
    return clan:GetAttributeChangedSignal(ClanConsts.IS_PLAYER_CLAN_ADMIN_CACHED_ATTR_NAME)
end

function ClanUtils.getEmptyMemberInfo()
    return {
        JoinTime = workspace:GetServerTimeNow()
    }
end

return ClanUtils
