local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DealershipGetawayCutscene = require(ReplicatedStorage.DealershipRobbery.DealershipGetawayCutscene)
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local DealershipTaskRules = require(ReplicatedStorage.DealershipRobbery.DealershipTaskRules)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local Interval = require(ReplicatedStorage.Std.Interval)
local TaskConsts = require(ReplicatedStorage.Task.TaskConsts)
local TaskService = require(ReplicatedStorage.Task.TaskService)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local LocalPlayer = Players.LocalPlayer

local function isLiveGetawayCar(car)
    return car:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME) and not DealershipRobberyUtils.getGetawayDisabled(car)
end

local function getState()
    local teamId = PlayerUtils.getTeamId(LocalPlayer)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()
    local Model = if LocalVehiclePacket and not LocalVehiclePacket.Passenger then LocalVehiclePacket.Model else nil
    local drivingGetawayCar = if Model then Model:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
        and not DealershipRobberyUtils.getGetawayDisabled(Model)
        and DealershipRobberyUtils.getGetawayExpiresAt(Model) ~= nil else false
    local v1

    for _, v4 in CollectionService:GetTagged(DealershipRobberyConsts.GETAWAY_TAG_NAME) do
        if DealershipRobberyUtils.getGetawayOwnerId(v4) == LocalPlayer.UserId
            and v4:HasTag(DealershipRobberyConsts.GETAWAY_TAG_NAME)
            and not DealershipRobberyUtils.getGetawayDisabled(v4) then
            v1 = v4
            break
        end
    end

    local v2 = CollectionService:GetTagged(DealershipRobberyConsts.TAG_NAME)[1]
    local inStartedRobbery = v2 ~= nil
        and RobberyUtils.getStatus(v2) == RobberyConsts.ENUM_STATUS.STARTED
        and DealershipRobberyUtils.getIsPlayerInRobbery(v2, LocalPlayer)
    local v3 = v2 and DealershipRobberyUtils.getForceCloseTime(v2)

    return {
        isCriminal = teamId == Settings.EnumTeam.Criminal,
        isPolice = teamId == Settings.EnumTeam.Police,
        inCutscene = DealershipGetawayCutscene.isActive(),
        drivingGetawayCar = drivingGetawayCar,
        ownsGetawayCar = v1 ~= nil,
        ownGetawayRunning = v1 ~= nil and DealershipRobberyUtils.getGetawayExpiresAt(v1) ~= nil,
        inStartedRobbery = inStartedRobbery,
        startedGetawayThisRun = v2 ~= nil and DealershipRobberyUtils.hasStartedGetawayThisRun(v2, LocalPlayer),
        hasKeys = InventoryItemSystem.playerHasItem(LocalPlayer, DealershipRobberyConsts.KEY_ITEM_NAME) == true,
        puzzleSolved = v2 ~= nil and DealershipRobberyUtils.getGaugePuzzleSolved(v2),
        closesIn = v3 and v3 - workspace:GetServerTimeNow()
    }
end

local DealershipTasks = {}

function DealershipTasks.init()
    Interval.every(0.1):Connect(function()
        local state = getState()
        local taskKey = DealershipTaskRules.getTaskKey(state)

        if taskKey then
            TaskService.set("DealershipRobbery", {
                id = taskKey,
                text = DealershipTaskRules.getTaskText(taskKey, state.closesIn),
                priority = TaskConsts.PRIORITY.ROBBERY,
                flash = taskKey == "GatesClosing"
            })
        else
            TaskService.clear("DealershipRobbery")
        end
    end)
end

return DealershipTasks
