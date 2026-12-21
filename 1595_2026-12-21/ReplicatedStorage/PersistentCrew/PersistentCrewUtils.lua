local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PersistentCrewConsts = require(ReplicatedStorage.PersistentCrew.PersistentCrewConsts)
local PersistentCrewUtils = {}

function PersistentCrewUtils.setPlayerViewingClanId(persistentCrew, playerViewingClanId)
    persistentCrew:SetAttribute(PersistentCrewConsts.VIEWING_CLAN_ID_ATTR_NAME, playerViewingClanId)
end

function PersistentCrewUtils.getPlayerViewingClanId(persistentCrew)
    return persistentCrew:GetAttribute(PersistentCrewConsts.VIEWING_CLAN_ID_ATTR_NAME)
end

function PersistentCrewUtils.getPlayerViewingClanIdChangedSignal(persistentCrew)
    return persistentCrew:GetAttributeChangedSignal(PersistentCrewConsts.VIEWING_CLAN_ID_ATTR_NAME)
end

function PersistentCrewUtils.setHasPlayerReceivedPersistentCrewAccess(persistentCrew, hasReceivedPersistentCrewAccess)
    assert(typeof(hasReceivedPersistentCrewAccess) == "boolean", "hasReceivedPersistentCrewAccess must be a boolean")
    persistentCrew:SetAttribute(
        PersistentCrewConsts.HAS_RECEIVED_PERSISTENT_CREW_ACCESS_ATTR_NAME,
        hasReceivedPersistentCrewAccess
    )
end

function PersistentCrewUtils.getHasPlayerReceivedPersistentCrewAccess(persistentCrew)
    return persistentCrew:GetAttribute(PersistentCrewConsts.HAS_RECEIVED_PERSISTENT_CREW_ACCESS_ATTR_NAME)
end

return PersistentCrewUtils
