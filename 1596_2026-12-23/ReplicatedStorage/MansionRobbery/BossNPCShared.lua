local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local BossNPCConsts = require(ReplicatedStorage.MansionRobbery.BossNPCConsts)
local BossNPCUtils = require(ReplicatedStorage.MansionRobbery.BossNPCUtils)
local NPCUtils = require(ReplicatedStorage.NPC.NPCUtils)
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local NPCShared = require(ReplicatedStorage.NPC.NPCShared)
local MansionRobberyUtils = require(ReplicatedStorage.MansionRobbery.MansionRobberyUtils)
local t1 = {
    [BossNPCConsts.ATTACK_STATE.ExtendoWhack] = true,
    [BossNPCConsts.ATTACK_STATE.LaserSweep] = true,
    [BossNPCConsts.ATTACK_STATE.AuraBlast] = true,
    [BossNPCConsts.ATTACK_STATE.CallInGuards] = true
}
local BossNPCShared = {}

function BossNPCShared.setup(p1)
    local obj = p1.obj
    local movementState

    local function handleMovement()
        movementState = BossNPCUtils.getMovementState(obj)
    end

    movementState = BossNPCUtils.getMovementState(obj)
    p1.maid:GiveTask(BossNPCUtils.getMovementStateChangedSignal(obj):Connect(handleMovement))

    local function stopMoving()
        NPCShared.pathfindTo(p1, nil)
        p1.maid.reachedConnection = nil

        local humanoid = p1.humanoid
        local RootPart = humanoid.RootPart

        if RootPart and ((humanoid.WalkToPoint - RootPart.Position) * Vector3.new(1, 0, 1)).Magnitude > 1 then
            humanoid:MoveTo(RootPart.Position)
        end

        NPCShared.move(humanoid, Vector3.new(0, 0, 0))
    end

    local attackState

    p1.maid.lastAttackMaidShared = nil

    local function handleAttackState()
        attackState = BossNPCUtils.getAttackState(obj)

        if not p1:IsLocallyOwned() then
            return
        end

        local maid = Maid.new()

        p1.maid.lastAttackMaidShared = maid

        local v1 = true

        maid:GiveTask(function()
            v1 = false
        end)

        if t1[attackState] then
            stopMoving()
            maid:GiveTask(RunService.Heartbeat:Connect(stopMoving))
        end

        if attackState == BossNPCConsts.ATTACK_STATE.ExtendoWhack then
            NPCUtils.setLookAt(obj, NPCUtils.getTarget(obj))
            maid:GiveTask(function()
                NPCUtils.setLookAt(obj, nil)
            end)
            maid:GiveTask(task.delay(BossNPCConsts.EXTENDO_WHACK_DURATION, function()
                if v1 then
                    task.defer(BossNPCUtils.setAttackState, obj, BossNPCConsts.ATTACK_STATE.None)
                end
            end))
        elseif attackState == BossNPCConsts.ATTACK_STATE.LaserSweep then
            NPCUtils.setLookAt(obj, NPCUtils.getTarget(obj))
            maid:GiveTask(task.delay(BossNPCConsts.LASER_SWEEP_WARM_UP_DURATION, function()
                local primaryParts = {}

                for _, player in Players:GetPlayers() do
                    if player.Character and player.Character.PrimaryPart then
                        local objParent = p1.obj.Parent

                        if MansionRobberyUtils.getIsPlayerInRobbery(objParent, player) then
                            table.insert(primaryParts, player.Character.PrimaryPart)
                        end
                    end
                end

                local CFrame = obj.PrimaryPart.CFrame

                local function resort()
                    local v2 = GeomUtils.generate2DPointClockwiseComparisonFunction()

                    table.sort(primaryParts, function(a, b)
                        local localPoint = CFrame:PointToObjectSpace(a.Position)
                        local localPoint2 = CFrame:PointToObjectSpace(b.Position)
                        local vector2 = Vector2.new(localPoint.X, -localPoint.Z)
                        local v3 = Vector2.new(localPoint2.X, -localPoint2.Z)

                        return v2(vector2, v3)
                    end)
                end

                while #primaryParts > 0 and v1 do
                    local v4 = GeomUtils.generate2DPointClockwiseComparisonFunction()

                    table.sort(primaryParts, function(a, b)
                        local localPoint = CFrame:PointToObjectSpace(a.Position)
                        local localPoint2 = CFrame:PointToObjectSpace(b.Position)
                        local vector2 = Vector2.new(localPoint.X, -localPoint.Z)
                        local v3 = Vector2.new(localPoint2.X, -localPoint2.Z)

                        return v4(vector2, v3)
                    end)

                    local primaryPart = table.remove(primaryParts, 1)

                    NPCUtils.setTarget(obj, primaryPart)
                    NPCUtils.setLookAt(obj, NPCUtils.getTarget(obj))
                    task.wait(BossNPCConsts.LASER_SWEEP_TIME_BTWN_TARAGETS)
                end

                if v1 then
                    task.defer(BossNPCUtils.setAttackState, obj, BossNPCConsts.ATTACK_STATE.None)
                end
            end))
            maid:GiveTask(function()
                NPCUtils.setLookAt(obj, nil)
            end)
        elseif attackState == BossNPCConsts.ATTACK_STATE.AuraBlast then
            local startTime = os.clock()
            local Health = p1.humanoid.Health
            local connection

            connection = RunService.Heartbeat:Connect(function()
                local alpha = (os.clock() - startTime) / BossNPCConsts.AURA_BLAST_DURATION

                if alpha >= 1 then
                    connection:Disconnect()
                    task.defer(BossNPCUtils.setAttackState, obj, BossNPCConsts.ATTACK_STATE.None)
                else
                    local health = math.min(
                        Health + alpha * BossNPCConsts.AURA_BLAST_PERCENT_HEALTH_TO_RECOVER / 100 * p1.humanoid.MaxHealth,
                        p1.humanoid.MaxHealth
                    )

                    p1.humanoid.Health = health
                end
            end)
            Audio.ObjectLocal(p1.obj.PrimaryPart, 11793816932, {
                Volume = 1,
                RollOffMinDistance = 128
            })
        end
    end

    handleAttackState()
    p1.maid:GiveTask(BossNPCUtils.getAttackStateChangedSignal(obj):Connect(handleAttackState))

    local function goToTargetPos(position)
        if attackState ~= BossNPCConsts.ATTACK_STATE.None and attackState ~= BossNPCConsts.ATTACK_STATE.LockedNone then
            NPCShared.move(p1.humanoid, Vector3.new(0, 0, 0))
        elseif movementState == BossNPCConsts.MOVEMENT_STATE.StrafeTarget then
            local homePosition = NPCUtils.getHomePosition(obj)
            local v5 = position - (position - homePosition).Unit * 20 - homePosition

            if v5.Magnitude > 80 then
                v5 = v5.Unit * 80
            end

            NPCShared.goTo(p1, homePosition + v5)
        elseif movementState == BossNPCConsts.MOVEMENT_STATE.GoToTarget then
            NPCShared.goTo(p1, position)
        end
    end

    p1.customUpdateTarget = function(_, maid)
        if NPCUtils.getTargetType(obj) ~= NPCConsts.DEST_TYPE.OBJ then
            return false
        end

        local target = NPCUtils.getTarget(obj)

        if not target then
            return false
        end

        maid:GiveTask(RunService.Heartbeat:Connect(function()
            goToTargetPos(target.Position)
        end))

        return true
    end
end

return BossNPCShared
