local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HumanoidUnloadConsts = require(ReplicatedStorage.HumanoidUnload.HumanoidUnloadConsts)
local HumanoidUnloadUtils = {}

function HumanoidUnloadUtils.getMaxDistToLoad()
    return ReplicatedStorage:GetAttribute(HumanoidUnloadConsts.MAX_DIST_TO_LOAD_ATTR_NAME)
        or HumanoidUnloadConsts.MAX_DIST_TO_LOAD
end

function HumanoidUnloadUtils.setMaxDistToLoad(maxDistToLoad)
    ReplicatedStorage:SetAttribute(HumanoidUnloadConsts.MAX_DIST_TO_LOAD_ATTR_NAME, maxDistToLoad)
end

return HumanoidUnloadUtils
