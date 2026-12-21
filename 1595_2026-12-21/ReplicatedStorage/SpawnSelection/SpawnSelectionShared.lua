local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local SpawnSelectionConsts = require(ReplicatedStorage.SpawnSelection.SpawnSelectionConsts)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local SpawnSelectionShared = {}

local function encodeSpawnName(str)
    return str:gsub("[^%w]", "")
end

function SpawnSelectionShared.getPlayerLastSpawnedAt(instance, p1)
    local attribute = p1.name:gsub("[^%w]", "")
    local spawnTimeHolderObj = instance:FindFirstChild(SpawnSelectionConsts.SPAWN_TIME_HOLDER_OBJ_NAME)

    if not spawnTimeHolderObj then
        return 0
    end

    return spawnTimeHolderObj:GetAttribute(attribute) or 0
end

function SpawnSelectionShared.recordPlayerSpawnedAt(parent, p2)
    local attribute = p2.name:gsub("[^%w]", "")
    local spawnTimeHolderObj = parent:FindFirstChild(SpawnSelectionConsts.SPAWN_TIME_HOLDER_OBJ_NAME)

    if not spawnTimeHolderObj then
        spawnTimeHolderObj = Instance.new("BoolValue")
        spawnTimeHolderObj.Name = SpawnSelectionConsts.SPAWN_TIME_HOLDER_OBJ_NAME
        spawnTimeHolderObj.Parent = parent
    end

    spawnTimeHolderObj:SetAttribute(attribute, (workspace:GetServerTimeNow()))

    return true
end

function SpawnSelectionShared.canPlayerSpawnAt(instance, p3)
    local teamId = PlayerUtils.getTeamId(instance)

    if p3.exclusiveTeamId and not SpawnSelectionShared.isTeamIdSame(teamId, p3.exclusiveTeamId) then
        return false
    end

    if p3.exclusiveBoss and not GamepassSystem.doesPlayerOwnCached(instance, GamepassUtils.EnumGamepass.BOSS) then
        return false, {
            gamepassRequired = GamepassUtils.EnumGamepass.BOSS
        }
    end

    if p3.exclusiveSWAT and not GamepassSystem.doesPlayerOwnCached(instance, GamepassUtils.EnumGamepass.SWAT) then
        return false, {
            gamepassRequired = GamepassUtils.EnumGamepass.SWAT
        }
    end

    if p3.exclusiveVIP and not GamepassSystem.doesPlayerOwnCached(instance, GamepassUtils.EnumGamepass.VIP) then
        return false, {
            gamepassRequired = GamepassUtils.EnumGamepass.VIP
        }
    end

    local LastDeathPosition = instance:GetAttribute("LastDeathPosition")

    if LastDeathPosition and typeof(LastDeathPosition) == "Vector3" then
        local Magnitude = ((LastDeathPosition - p3.position) * Vector3.new(1, 0, 1)).Magnitude

        if Magnitude < 900 then
            return false, {
                distance = Magnitude
            }
        end
    end

    local ServerTimeNow = workspace:GetServerTimeNow()
    local timeLeft = SpawnSelectionConsts.SPAWN_COOLDOWN_TIME - (ServerTimeNow - SpawnSelectionShared.getPlayerLastSpawnedAt(instance, p3))

    if timeLeft > 0 then
        return false, {
            timeLeft = timeLeft
        }
    end

    return true
end

function SpawnSelectionShared.isTeamIdSame(teamId, exclusiveTeamId)
    if exclusiveTeamId == Settings.EnumTeam.Police and teamId ~= Settings.EnumTeam.Police then
        return false
    end

    if exclusiveTeamId ~= Settings.EnumTeam.Prisoner and exclusiveTeamId ~= Settings.EnumTeam.Criminal then
        return true
    end

    if teamId ~= Settings.EnumTeam.Prisoner and teamId ~= Settings.EnumTeam.Criminal then
        return false
    end

    return true
end

function SpawnSelectionShared.getSpawnDataFromSpawnPart(spawnPart)
    local spawnExclusiveTeamName = spawnPart:GetAttribute(SpawnSelectionConsts.SPAWN_EXCLUSIVE_TEAM_NAME_ATTR_NAME)
    local exclusiveTeamId = if spawnExclusiveTeamName then Settings.EnumTeam[spawnExclusiveTeamName] else nil

    return {
        name = spawnPart.Name,
        position = spawnPart.Position,
        exclusiveTeamId = exclusiveTeamId,
        exclusiveBoss = spawnPart:GetAttribute(SpawnSelectionConsts.SPAWN_EXCLUSIVE_BOSS_ATTR_NAME) == true,
        exclusiveSWAT = spawnPart:GetAttribute(SpawnSelectionConsts.SPAWN_EXCLUSIVE_SWAT_ATTR_NAME) == true,
        exclusiveVIP = spawnPart:GetAttribute(SpawnSelectionConsts.SPAWN_EXCLUSIVE_VIP_ATTR_NAME) == true,
        useParachute = spawnPart:GetAttribute(SpawnSelectionConsts.SPAWN_USE_PARACHUTE_ATTR_NAME) == true
    }
end

function SpawnSelectionShared.getSpawnPartFromName(name)
    for _, v1 in CollectionService:GetTagged(SpawnSelectionConsts.SPAWN_TAG_NAME) do
        if v1.Name == name then
            return v1
        end
    end
end

function SpawnSelectionShared.getAllSpawnData()
    local allSpawnData = {}

    for _, spawnPart in CollectionService:GetTagged(SpawnSelectionConsts.SPAWN_TAG_NAME) do
        table.insert(allSpawnData, SpawnSelectionShared.getSpawnDataFromSpawnPart(spawnPart))
    end

    return allSpawnData
end

return SpawnSelectionShared
