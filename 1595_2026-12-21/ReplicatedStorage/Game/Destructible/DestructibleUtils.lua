local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local DestructibleUtils = {}

function DestructibleUtils.getMaxDistToLoad()
    return ReplicatedStorage:GetAttribute(DestructibleConsts.MAX_DIST_TO_LOAD_ATTR_NAME)
        or DestructibleConsts.MAX_DIST_TO_LOAD
end

function DestructibleUtils.setMaxDistToLoad(maxDistToLoad)
    ReplicatedStorage:SetAttribute(DestructibleConsts.MAX_DIST_TO_LOAD_ATTR_NAME, maxDistToLoad)
end

return DestructibleUtils
