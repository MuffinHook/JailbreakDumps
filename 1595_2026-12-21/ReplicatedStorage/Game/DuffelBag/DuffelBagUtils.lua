local Players = game:GetService("Players")
local DuffelBagBinder = require(script.Parent.DuffelBagBinder)
local DuffelBagUtils = {}

function DuffelBagUtils.getBag(p1)
    assert(p1)
    assert(p1.Parent == Players)

    for _, value in ipairs(DuffelBagBinder:GetAll()) do
        if value:GetOwner() == p1 then
            return value
        end
    end
end

return DuffelBagUtils
