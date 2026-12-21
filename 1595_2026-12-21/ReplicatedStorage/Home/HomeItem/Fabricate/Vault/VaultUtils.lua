local VaultConsts = require(script.Parent.VaultConsts)

local function validateObj(obj)
    assert(obj ~= nil)
    assert(obj:IsA("Instance"))
end

local VaultUtils = {}

function VaultUtils.getArmingTeamId(vault)
    assert(vault ~= nil)
    assert(vault:IsA("Instance"))

    return vault:GetAttribute(VaultConsts.ARMING_TEAM_ID_ATTR_NAME)
end

function VaultUtils.setArmingTeamId(vault, armingTeamId)
    assert(vault ~= nil)
    assert(vault:IsA("Instance"))
    vault:SetAttribute(VaultConsts.ARMING_TEAM_ID_ATTR_NAME, armingTeamId)
end

return VaultUtils
