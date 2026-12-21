local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MansionRobberyConsts = require(ReplicatedStorage.MansionRobbery.MansionRobberyConsts)
local CollectionService = game:GetService("CollectionService")
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local Players = game:GetService("Players")
local MansionRobberyUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")
end

function MansionRobberyUtils.setNumPlayersInElevator(obj, numPlayersInElevator)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")
    obj:SetAttribute(MansionRobberyConsts.NUM_PLAYERS_IN_ELEVATOR_ATTR_NAME, numPlayersInElevator)

    return true
end

function MansionRobberyUtils.getNumPlayersInElevator(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:GetAttribute(MansionRobberyConsts.NUM_PLAYERS_IN_ELEVATOR_ATTR_NAME)
end

function MansionRobberyUtils.getNumPlayersInElevatorChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:GetAttributeChangedSignal(MansionRobberyConsts.NUM_PLAYERS_IN_ELEVATOR_ATTR_NAME)
end

function MansionRobberyUtils.getIsElevatorMoving(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return MansionRobberyUtils.getEntranceElevatorModel(obj):GetAttribute(MansionRobberyConsts.IS_ELEVATOR_MOVING_ATTR_NAME)
end

function MansionRobberyUtils.getIsElevatorMovingChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return MansionRobberyUtils.getEntranceElevatorModel(obj):GetAttributeChangedSignal(MansionRobberyConsts.IS_ELEVATOR_MOVING_ATTR_NAME)
end

function MansionRobberyUtils.setIsElevatorMoving(obj, isElevatorMoving)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")
    MansionRobberyUtils.getEntranceElevatorModel(obj):SetAttribute(
        MansionRobberyConsts.IS_ELEVATOR_MOVING_ATTR_NAME,
        isElevatorMoving
    )
end

function MansionRobberyUtils.getEntranceElevatorModel(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:FindFirstChild("Lobby"):FindFirstChild(MansionRobberyConsts.ENTRANCE_ELEVATOR_NAME)
end

function MansionRobberyUtils.getEntranceElevatorFloorCFrame(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return MansionRobberyUtils.getEntranceElevatorModel(obj):FindFirstChild("Floor", true).CFrame
end

function MansionRobberyUtils.getArrivalElevatorModel(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:FindFirstChild(MansionRobberyConsts.ARRIVAL_ELEVATOR_NAME)
end

function MansionRobberyUtils.getArrivalElevatorFloorCFrame(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return MansionRobberyUtils.getArrivalElevatorModel(obj):FindFirstChild("Floor", true).CFrame
end

function MansionRobberyUtils.isPlayerInElevator(obj, player)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    if not player then
        warn("Invalid player passed")
    else
        local Character = player.Character

        if Character then
            local rootPart = CharacterUtils.getRootPart(Character)

            return RegionUtils.isPointInPart(
                MansionRobberyUtils.getEntranceElevatorModel(obj).PrimaryPart,
                rootPart.Position
            )
        end
    end

    return false
end

function MansionRobberyUtils.getShieldsFolder(obj)
    return obj:FindFirstChild(MansionRobberyConsts.SHIELD_MODELS_FOLDER_NAME)
end

function MansionRobberyUtils.getShields(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    local shieldsFolder = MansionRobberyUtils.getShieldsFolder(obj)

    if not shieldsFolder then
        warn("No shield models folder")

        return {}
    end

    return shieldsFolder:GetChildren()
end

function MansionRobberyUtils.getProgressionState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:GetAttribute(MansionRobberyConsts.PROGRESSION_STATE_ATTR_NAME)
end

function MansionRobberyUtils.setProgressionState(obj, progressionState)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")
    obj:SetAttribute(MansionRobberyConsts.PROGRESSION_STATE_ATTR_NAME, progressionState)

    return true
end

function MansionRobberyUtils.getProgressionStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:GetAttributeChangedSignal(MansionRobberyConsts.PROGRESSION_STATE_ATTR_NAME)
end

function MansionRobberyUtils.getExitTeleportationPoints(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:FindFirstChild("Lobby"):FindFirstChild(MansionRobberyConsts.EXIT_TELEPORTS_FOLDER_NAME):GetChildren()
end

function MansionRobberyUtils.getRandomExitTeleportationCFrame(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    local exitTeleportationPoints = MansionRobberyUtils.getExitTeleportationPoints(obj)

    return exitTeleportationPoints[math.random(#exitTeleportationPoints)].CFrame * CFrame.new(0, 5, 0)
end

function MansionRobberyUtils.getIsPlayerInRobbery(obj, player)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    local child = obj:FindFirstChild(MansionRobberyConsts.IN_ROBBERY_FOLDER_NAME):FindFirstChild(player.UserId)

    return child and child.Value == true
end

function MansionRobberyUtils.setLastClosedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")
    obj:SetAttribute(MansionRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME, workspace:GetServerTimeNow())

    return true
end

function MansionRobberyUtils.getLastClosedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:GetAttribute(MansionRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME)
end

function MansionRobberyUtils.getBossRoomPlayerSpawns(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:FindFirstChild(MansionRobberyConsts.BOSS_ROOM_PLAYER_SPAWNS_FOLDER_NAME):GetChildren()
end

function MansionRobberyUtils.getRandomBossRoomPlayerSpawn(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    local bossRoomPlayerSpawns = MansionRobberyUtils.getBossRoomPlayerSpawns(obj)

    return bossRoomPlayerSpawns[math.random(#bossRoomPlayerSpawns)]
end

function MansionRobberyUtils.getPlayersInRobbery(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return TableUtils.filter(Players:GetPlayers(), function(player)
        return MansionRobberyUtils.getIsPlayerInRobbery(obj, player)
    end)
end

function MansionRobberyUtils.setShieldLastDownTime(mansionRobbery, shieldLastDownTime)
    mansionRobbery:SetAttribute(MansionRobberyConsts.SHIELD_LAST_DOWN_TIME_ATTR_NAME, shieldLastDownTime)

    return true
end

function MansionRobberyUtils.getShieldLastDownTime(mansionRobbery)
    return mansionRobbery:GetAttribute(MansionRobberyConsts.SHIELD_LAST_DOWN_TIME_ATTR_NAME) or 0
end

function MansionRobberyUtils.getFinalExitDoor(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, MansionRobberyConsts.TAG_NAME), "Obj does not have mansion robbery tag")

    return obj:FindFirstChild("ExitDoor")
end

return MansionRobberyUtils
