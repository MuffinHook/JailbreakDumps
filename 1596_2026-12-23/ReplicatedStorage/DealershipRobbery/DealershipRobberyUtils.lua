local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local RegionUtils = require(ReplicatedStorage.Std.Region.RegionUtils)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local DealershipRobberyUtils = {}

local function validateObj(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
end

function DealershipRobberyUtils.setLastClosedTime(obj, lastClosedTime: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME, lastClosedTime)

    return true
end

function DealershipRobberyUtils.getLastClosedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.LAST_CLOSED_TIME_ATTR_NAME)
end

function DealershipRobberyUtils.setLastStartedTime(obj, lastStartedTime: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.LAST_STARTED_TIME_ATTR_NAME, lastStartedTime)

    return true
end

function DealershipRobberyUtils.getLastStartedTime(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.LAST_STARTED_TIME_ATTR_NAME)
end

function DealershipRobberyUtils.getForceCloseTime(obj)
    local lastStartedTime = DealershipRobberyUtils.getLastStartedTime(obj)

    return if lastStartedTime then lastStartedTime + DealershipRobberyConsts.TIMEOUT_PERIOD else nil
end

function DealershipRobberyUtils.getProgressionState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.PROGRESSION_STATE_ATTR_NAME)
end

function DealershipRobberyUtils.setProgressionState(obj, progressionState: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.PROGRESSION_STATE_ATTR_NAME, progressionState)

    return true
end

function DealershipRobberyUtils.getProgressionStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttributeChangedSignal(DealershipRobberyConsts.PROGRESSION_STATE_ATTR_NAME)
end

function DealershipRobberyUtils.getIsPlayerInRobbery(obj, player)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    local playersInRobberyFolder = obj:FindFirstChild(DealershipRobberyConsts.PLAYERS_IN_ROBBERY_FOLDER_NAME)

    if not playersInRobberyFolder then
        return false
    end

    local child = playersInRobberyFolder:FindFirstChild((tostring(player.UserId)))

    return child ~= nil and child.Value == true
end

function DealershipRobberyUtils.getActiveRobberyRegionsModel(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.ACTIVE_ROBBERY_REGIONS_NAME)
end

function DealershipRobberyUtils.getActiveRobberyRegionParts(obj)
    local activeRobberyRegionsModel = DealershipRobberyUtils.getActiveRobberyRegionsModel(obj)

    if not activeRobberyRegionsModel then
        return {}
    end

    local activeRobberyRegionParts = {}

    for _, descendant in activeRobberyRegionsModel:GetDescendants() do
        if descendant:IsA("BasePart") then
            table.insert(activeRobberyRegionParts, descendant)
        end
    end

    return activeRobberyRegionParts
end

function DealershipRobberyUtils.getOutsideTeleportPart(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.OUTSIDE_TELEPORT_NAME)
end

function DealershipRobberyUtils.getSecurityGate(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.SECURITY_GATE_NAME)
end

function DealershipRobberyUtils.getOfficeDoors(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.OFFICE_DOORS_NAME)
end

function DealershipRobberyUtils.getKeyCabinets(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.KEY_CABINETS_NAME)
end

function DealershipRobberyUtils.getCabinetDrawers(parent)
    local cabinetDrawers = {}

    for _, child in parent:GetChildren() do
        if child:IsA("Model") and child.Name == DealershipRobberyConsts.DRAWER_NAME then
            table.insert(cabinetDrawers, child)
        end
    end

    return cabinetDrawers
end

function DealershipRobberyUtils.getDrawerFromDescendant(p1, p2)
    local current = p2

    while current and current.Parent and current.Parent.Parent ~= p1 do
        current = current.Parent
    end

    if current and current:IsA("Model") and current.Name == DealershipRobberyConsts.DRAWER_NAME then
        return current
    end

    return nil
end

function DealershipRobberyUtils.getCabinetKeyWeight(dealershipRobbery)
    return (math.max(dealershipRobbery:GetAttribute(DealershipRobberyConsts.KEY_WEIGHT_ATTR_NAME) or 0, 0.1))
end

function DealershipRobberyUtils.isDrawerActive(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.DRAWER_ACTIVE_ATTR_NAME) == true
end

function DealershipRobberyUtils.isPointInActiveRobberyRegion(obj, p3: vector)
    for _, activeRobberyRegionPart in DealershipRobberyUtils.getActiveRobberyRegionParts(obj) do
        if RegionUtils.isPointInPart(activeRobberyRegionPart, p3) then
            return true
        end
    end

    return false
end

function DealershipRobberyUtils.getAlarmOn(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.ALARM_ON_ATTR_NAME) == true
end

function DealershipRobberyUtils.setAlarmOn(obj, alarmOn: boolean)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.ALARM_ON_ATTR_NAME, alarmOn)

    return true
end

function DealershipRobberyUtils.getAlarmOnChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttributeChangedSignal(DealershipRobberyConsts.ALARM_ON_ATTR_NAME)
end

function DealershipRobberyUtils.getGaugePuzzleSolved(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.GAUGE_SOLVED_ATTR_NAME) == true
end

function DealershipRobberyUtils.setGaugePuzzleSolved(obj, gaugePuzzleSolved: boolean)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.GAUGE_SOLVED_ATTR_NAME, if gaugePuzzleSolved then true else nil)

    return true
end

function DealershipRobberyUtils.getGaugeBars(p4)
    local gaugeBars = {}

    for _, child in p4.Bars:GetChildren() do
        if child:IsA("Model") and tonumber(child.Name) then
            table.insert(gaugeBars, child)
        end
    end

    table.sort(gaugeBars, function(a, b)
        return tonumber(a.Name) < tonumber(b.Name)
    end)

    return gaugeBars
end

function DealershipRobberyUtils.getGaugeCurrentBar(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_CURRENT_BAR_ATTR_NAME)
end

function DealershipRobberyUtils.setGaugeCurrentBar(dealershipRobbery, gaugeCurrentBar: number?)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GAUGE_CURRENT_BAR_ATTR_NAME, gaugeCurrentBar)
end

function DealershipRobberyUtils.getGaugeTrackBottom(part)
    return part.CFrame * CFrame.new(0, -part.Size.Y / 2, 0), part.Size.Y
end

function DealershipRobberyUtils.getGaugeTrackPct(part, position: vector)
    local v1, v2 = DealershipRobberyUtils.getGaugeTrackBottom(part)

    return (position - v1.Position):Dot(v1.UpVector) / v2
end

function DealershipRobberyUtils.getGaugeLockRange(lock, part)
    local v3, v5 = DealershipRobberyUtils.getGaugeTrackBottom(lock)
    local UpVector = v3.UpVector
    local CFrame = part.CFrame
    local Size = part.Size
    local v4 = (math.abs((CFrame.RightVector:Dot(UpVector))) * Size.X + math.abs((CFrame.UpVector:Dot(UpVector))) * Size.Y + math.abs((CFrame.LookVector:Dot(UpVector))) * Size.Z) / 2
    local gaugeTrackPct = DealershipRobberyUtils.getGaugeTrackPct(lock, part.Position)

    return gaugeTrackPct - v4 / v5, gaugeTrackPct + v4 / v5
end

function DealershipRobberyUtils.isGaugeFillInLock(lock, part, p5: number)
    local v6, v7 = DealershipRobberyUtils.getGaugeLockRange(lock, part)
    local GAUGE_RELEASE_TOLERANCE = DealershipRobberyConsts.GAUGE_RELEASE_TOLERANCE

    return p5 <= 1 and v6 - GAUGE_RELEASE_TOLERANCE <= p5 and p5 <= v7 + GAUGE_RELEASE_TOLERANCE
end

function DealershipRobberyUtils.getGaugeHacker(dealershipRobbery)
    local gaugeHackerId = dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_HACKER_ID_ATTR_NAME)

    if gaugeHackerId then
        return (Players:GetPlayerByUserId(gaugeHackerId))
    end

    return nil
end

function DealershipRobberyUtils.setGaugeHacker(dealershipRobbery, player)
    dealershipRobbery:SetAttribute(
        DealershipRobberyConsts.GAUGE_HACKER_ID_ATTR_NAME,
        if player then player.UserId else nil
    )
end

function DealershipRobberyUtils.getGaugeHoldStartedAt(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_HOLD_STARTED_AT_ATTR_NAME)
end

function DealershipRobberyUtils.setGaugeHoldStartedAt(dealershipRobbery, gaugeHoldStartedAt: number?)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GAUGE_HOLD_STARTED_AT_ATTR_NAME, gaugeHoldStartedAt)
end

function DealershipRobberyUtils.getGaugeFillTime(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_FILL_TIME_ATTR_NAME)
end

function DealershipRobberyUtils.setGaugeFillTime(dealershipRobbery, gaugeFillTime: number?)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GAUGE_FILL_TIME_ATTR_NAME, gaugeFillTime)
end

function DealershipRobberyUtils.getGaugeLockedFill(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_LOCKED_FILL_ATTR_NAME)
end

function DealershipRobberyUtils.setGaugeLockedFill(dealershipRobbery, gaugeLockedFill: number?)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GAUGE_LOCKED_FILL_ATTR_NAME, gaugeLockedFill)
end

function DealershipRobberyUtils.getGaugeMissedAt(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GAUGE_MISSED_AT_ATTR_NAME)
end

function DealershipRobberyUtils.setGaugeMissedAt(dealershipRobbery, gaugeMissedAt: number?)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GAUGE_MISSED_AT_ATTR_NAME, gaugeMissedAt)
end

function DealershipRobberyUtils.isGaugeBarCoolingDown(instance)
    local gaugeMissed = DealershipRobberyUtils.getGaugeMissedAt(instance)

    return gaugeMissed ~= nil
        and workspace:GetServerTimeNow() - gaugeMissed < DealershipRobberyConsts.GAUGE_MISS_COOLDOWN
end

function DealershipRobberyUtils.getGlass(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:FindFirstChild(DealershipRobberyConsts.GLASS_NAME)
end

function DealershipRobberyUtils.getGlassState(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.GLASS_STATE_ATTR_NAME)
end

function DealershipRobberyUtils.setGlassState(obj, glassState: number)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.GLASS_STATE_ATTR_NAME, glassState)

    return true
end

function DealershipRobberyUtils.getGlassStateChangedSignal(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttributeChangedSignal(DealershipRobberyConsts.GLASS_STATE_ATTR_NAME)
end

function DealershipRobberyUtils.isGlassBroken(obj)
    local glassState = DealershipRobberyUtils.getGlassState(obj)

    return glassState == DealershipRobberyConsts.GLASS_STATE.Cut
        or glassState == DealershipRobberyConsts.GLASS_STATE.Shattered
end

function DealershipRobberyUtils.getGlassFrame(obj, part)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    local _CFrame = part.CFrame
    local Size = part.Size
    local t1 = {
        {
            dir = _CFrame.RightVector,
            len = Size.X
        },
        {
            dir = _CFrame.UpVector,
            len = Size.Y
        },
        {
            dir = -_CFrame.LookVector,
            len = Size.Z
        }
    }

    table.sort(t1, function(a, b)
        return a.len < b.len
    end)

    local v8 = t1[1]
    local v9 = t1[2]
    local v10 = t1[3]

    if math.abs(v10.dir.Y) > math.abs(v9.dir.Y) then
        v10, v9 = v9, v10
    end

    local v11 = if v9.dir.Y < 0 then -v9.dir else v9.dir
    local dir = v8.dir
    local outsideTeleport = obj:FindFirstChild(DealershipRobberyConsts.OUTSIDE_TELEPORT_NAME)
    local Hole = part:FindFirstChild("Hole")
    local Position = if outsideTeleport then outsideTeleport.Position elseif Hole then Hole.WorldPosition else nil

    if Position and (Position - _CFrame.Position):Dot(dir) < 0 then
        dir = -dir
    end

    local cross = v11:Cross(dir)

    return CFrame.fromMatrix(_CFrame.Position, cross, v11, dir), (Vector3.new(v10.len, v9.len, v8.len))
end

function DealershipRobberyUtils.getGlassHoleCenter(instance, p6: CFrame)
    local Hole = instance:FindFirstChild("Hole")
    local v12 = if Hole then Hole.WorldPosition else p6.Position

    return v12 - p6.ZVector * (v12 - p6.Position):Dot(p6.ZVector)
end

function DealershipRobberyUtils.getGlassContactPoint(cframe: CFrame, p7: vector, point: vector)
    local localPoint = cframe:PointToObjectSpace(point)
    local v13 = p7 / 2

    return cframe:PointToWorldSpace((Vector3.new(
        math.clamp(localPoint.X, -v13.X, v13.X),
        math.clamp(localPoint.Y, -v13.Y, v13.Y),
        0
    )))
end

function DealershipRobberyUtils.getDestination()
    return workspace:FindFirstChild("Dealership_Destination")
end

function DealershipRobberyUtils.getStartCutscene()
    local destination = DealershipRobberyUtils.getDestination()

    return destination and destination:FindFirstChild("StartCutscene")
end

function DealershipRobberyUtils.getEndCutscene()
    local destination = DealershipRobberyUtils.getDestination()

    return destination and destination:FindFirstChild("EndCutscene")
end

function DealershipRobberyUtils.getDestinationWaypoint(p8)
    return p8.DestinationRegion.Position
end

function DealershipRobberyUtils.getDealershipWaypoint(p9)
    return p9.DealershipRegion.Position
end

function DealershipRobberyUtils.getGetawayOwnerId(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GETAWAY_OWNER_ID_ATTR_NAME)
end

function DealershipRobberyUtils.getGetawayExpiresAt(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GETAWAY_EXPIRES_AT_ATTR_NAME)
end

function DealershipRobberyUtils.getGetawayDisabled(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.GETAWAY_DISABLED_ATTR_NAME) == true
end

function DealershipRobberyUtils.getRunId(obj)
    local lastStartedTime = DealershipRobberyUtils.getLastStartedTime(obj)

    if lastStartedTime then
        return (tostring(lastStartedTime))
    end

    return nil
end

function DealershipRobberyUtils.setGetawayStartedRun(dealershipRobbery, getawayStartedRun: string)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.GETAWAY_STARTED_RUN_ATTR_NAME, getawayStartedRun)
end

function DealershipRobberyUtils.hasStartedGetawayThisRun(obj, instance)
    local runId = DealershipRobberyUtils.getRunId(obj)

    return runId ~= nil and instance:GetAttribute(DealershipRobberyConsts.GETAWAY_STARTED_RUN_ATTR_NAME) == runId
end

function DealershipRobberyUtils.getGetawayMake(obj)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")

    return obj:GetAttribute(DealershipRobberyConsts.GETAWAY_MAKE_ATTR_NAME)
end

function DealershipRobberyUtils.setGetawayMake(obj, getawayMake: string)
    assert(typeof(obj) == "Instance", "Invalid obj passed")
    assert(CollectionService:HasTag(obj, DealershipRobberyConsts.TAG_NAME), "Obj does not have dealership robbery tag")
    obj:SetAttribute(DealershipRobberyConsts.GETAWAY_MAKE_ATTR_NAME, getawayMake)
end

function DealershipRobberyUtils.getRandomGetawayMake()
    local t2 = {}

    for key, value in DealershipRobberyConsts.GETAWAY_VEHICLES do
        t2[key] = value.weight
    end

    return DealershipRobberyConsts.GETAWAY_VEHICLES[TableUtils.weightedRandom(t2)].make
end

function DealershipRobberyUtils.getBarricadeGroup(dealershipRobbery)
    return dealershipRobbery:GetAttribute(DealershipRobberyConsts.BARRICADE_GROUP_ATTR_NAME)
end

function DealershipRobberyUtils.setBarricadeGroup(dealershipRobbery, barricadeGroup: string)
    dealershipRobbery:SetAttribute(DealershipRobberyConsts.BARRICADE_GROUP_ATTR_NAME, barricadeGroup)
end

function DealershipRobberyUtils.getRandomBarricadeGroup()
    local BARRICADE_GROUPS = DealershipRobberyConsts.BARRICADE_GROUPS

    return BARRICADE_GROUPS[math.random(#BARRICADE_GROUPS)]
end

function DealershipRobberyUtils.runWithTimeout(p10: (...any) -> ...any, p11: number)
    local v14 = false
    local v15 = false
    local v16
    local v17 = task.spawn(function()
        v15, v16 = pcall(p10)
        v14 = true
    end)
    local v18 = os.clock() + p11

    while not v14 and os.clock() < v18 do
        task.wait()
    end

    if not v14 then
        task.cancel(v17)

        return false, "timed out after " .. p11 .. " seconds"
    end

    return v15, v16
end

function DealershipRobberyUtils.cleanUpSafely(...)
    local _ = { ... }

    for _, v19 in {} do
        for _ = 1, 100 do
            local DoCleaning = v19.DoCleaning
            local ok, result = pcall(DoCleaning, v19)

            if ok then
                break
            end

            warn("[DealershipRobbery] cleanup error: " .. tostring(result))
        end
    end
end

return DealershipRobberyUtils
