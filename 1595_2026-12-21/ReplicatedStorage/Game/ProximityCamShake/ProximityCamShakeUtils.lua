local ProximityCamShakeConsts = require(script.Parent.ProximityCamShakeConsts)
local ProximityCamShakeUtils = {}

function ProximityCamShakeUtils.setEnabled(proximityCamShake, enabled)
    assert(enabled ~= nil)
    proximityCamShake:SetAttribute(ProximityCamShakeConsts.ENABLED_ATTR_NAME, enabled)
end

function ProximityCamShakeUtils.setRadius(proximityCamShake, radius)
    assert(radius ~= nil)
    proximityCamShake:SetAttribute(ProximityCamShakeConsts.RADIUS_ATTR_NAME, radius)
end

function ProximityCamShakeUtils.setMagnitude(proximityCamShake, magnitude)
    assert(magnitude ~= nil)
    proximityCamShake:SetAttribute(ProximityCamShakeConsts.MAGNITUDE_ATTR_NAME, magnitude)
end

return ProximityCamShakeUtils
