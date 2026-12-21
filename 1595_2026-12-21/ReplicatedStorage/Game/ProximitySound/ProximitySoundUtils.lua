local ProximitySoundConsts = require(script.Parent.ProximitySoundConsts)
local ProximitySoundUtils = {}

function ProximitySoundUtils.setEnabled(proximitySound, enabled)
    assert(proximitySound ~= nil)
    assert(enabled ~= nil)
    proximitySound:SetAttribute(ProximitySoundConsts.ENABLED_ATTR_NAME, enabled)
end

function ProximitySoundUtils.setRadius(proximitySound, radius)
    assert(proximitySound ~= nil)
    assert(radius ~= nil)
    proximitySound:SetAttribute(ProximitySoundConsts.RADIUS_ATTR_NAME, radius)
end

function ProximitySoundUtils.setId(proximitySound, id)
    assert(proximitySound ~= nil)
    assert(typeof(id) == "number")
    proximitySound:SetAttribute(ProximitySoundConsts.ID_ATTR_NAME, id)
end

return ProximitySoundUtils
