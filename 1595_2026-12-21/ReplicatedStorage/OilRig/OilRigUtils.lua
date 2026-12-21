local CollectionService = game:GetService("CollectionService")
game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local OilRigConsts = require(ReplicatedStorage.OilRig.OilRigConsts)
require(ReplicatedStorage.Std.Region.RegionUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local OilRigUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")
end

function OilRigUtils.setLastClosedTime(obj, lastClosedTime: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")
    obj:SetAttribute(OilRigConsts.LAST_CLOSED_TIME_ATTR_NAME, lastClosedTime)

    return true
end

function OilRigUtils.getLastClosedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:GetAttribute(OilRigConsts.LAST_CLOSED_TIME_ATTR_NAME)
end

function OilRigUtils.setLastStartedTime(obj, lastStartedTime: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")
    obj:SetAttribute(OilRigConsts.LAST_STARTED_TIME_ATTR_NAME, lastStartedTime)

    return true
end

function OilRigUtils.getLastStartedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:GetAttribute(OilRigConsts.LAST_STARTED_TIME_ATTR_NAME)
end

function OilRigUtils.getProgressionState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:GetAttribute(OilRigConsts.PROGRESSION_STATE_ATTR_NAME)
end

function OilRigUtils.setProgressionState(obj, progressionState)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")
    obj:SetAttribute(OilRigConsts.PROGRESSION_STATE_ATTR_NAME, progressionState)

    return true
end

function OilRigUtils.getProgressionStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:GetAttributeChangedSignal(OilRigConsts.PROGRESSION_STATE_ATTR_NAME)
end

function OilRigUtils.getNPCSpawnLocations(obj, name: string, p1: string)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    local Children = obj:FindFirstChild(OilRigConsts.NPC_SPAWNS_FOLDER_NAME):FindFirstChild(name):GetChildren()

    return TableUtils.filter(Children, function(p2)
        return p2.Name == p1
    end)
end

function OilRigUtils.getFloor2GuardInRoomSpawnLocations(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return (TableUtils.filter(
        obj:FindFirstChild("NPCSpawns"):FindFirstChild("Floor2"):GetDescendants(),
        function(instance)
            return instance:IsA("BasePart")
        end
    ))
end

function OilRigUtils.getIsPlayerInRobbery(obj, player)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    local child = obj:FindFirstChild(OilRigConsts.PLAYERS_IN_ROBBERY_FOLDER_NAME):FindFirstChild(player.UserId)

    return child and child.Value == true
end

function OilRigUtils.getTNTModel(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    local clone = ReplicatedStorage.OilRig.Res.TNT:Clone()

    CollectionService:AddTag(clone, OilRigConsts.TNT_MODEL_TAG_NAME)

    return clone
end

function OilRigUtils.updateTNTTimers(obj, text: string)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    for _, v1 in (TableUtils.filter(CollectionService:GetTagged(OilRigConsts.TNT_MODEL_TAG_NAME), function(p3)
        return p3:IsDescendantOf(obj)
    end)) do
        local TextLabel = v1:FindFirstChild("Timer"):FindFirstChild("SurfaceGui"):FindFirstChild("TextLabel")

        TextLabel.TextScaled = true
        TextLabel.Text = text
    end
end

function OilRigUtils.getExteriorCountdown(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    if obj:FindFirstChild("ExteriorCountdown")
        and obj.ExteriorCountdown:FindFirstChild("SurfaceGui")
        and obj.ExteriorCountdown.SurfaceGui:FindFirstChild("TextLabel") then
        return obj.ExteriorCountdown.SurfaceGui, obj.ExteriorCountdown.SurfaceGui.TextLabel
    end
end

function OilRigUtils.getActiveRobberyRegionPart(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:FindFirstChild("ActiveRobberyRegion")
end

function OilRigUtils.getTNTPlacementParts(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, OilRigConsts.TAG_NAME), "Obj does not have oil rig robbery tag")

    return obj:FindFirstChild("TNTPlantLocations"):GetChildren()
end

return OilRigUtils
