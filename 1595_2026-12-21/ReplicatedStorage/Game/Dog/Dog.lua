local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local Spring = require(ReplicatedStorage.Std.Spring)
local DogConsts = require(ReplicatedStorage.Game.Dog.DogConsts)
local Promise = require(ReplicatedStorage.Std.Promise)
local Interval = require(ReplicatedStorage.Std.Interval)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local DogSystem = require(script.Parent.DogSystem)
local Dog = {}

Dog.__index = Dog

function Dog.new(obj)
    local self = {}

    setmetatable(self, Dog)
    self._maid = Maid.new()
    self._obj = obj
    self._mapAnimTrack = {}
    self._damageRemote = obj:WaitForChild(DogConsts.DAMAGE_REMOTE_NAME)
    self._breedIdValue = obj:WaitForChild(DogConsts.BREED_ID_VALUE_NAME)
    self._animController = obj:WaitForChild("AnimationController")

    while not obj.PrimaryPart do
        task.wait(0.01)
    end

    self._bodyVelocity = obj.PrimaryPart:WaitForChild(DogConsts.BODY_VELOCITY_NAME)
    self._bodyGyro = obj.PrimaryPart:WaitForChild(DogConsts.BODY_GYRO_NAME)
    self:SetSpeed(0)
    self:SetDirection((Vector3.new()))
    self:SetAnimSpeed(0)
    self._stateId = nil
    self._attackStateId = DogConsts.ATTACK_STATE.TO
    self._animStateId = nil
    self._animTrack = nil
    self._goalPos = nil
    self._targetSpeedSpring = Spring.new(0, 0, 1, 1)
    self._lastUpdate = os.clock()
    self._lastJump = os.clock()
    self._lastAttack = os.clock()
    self._lastAttackSend = os.clock()
    self._lastAnimTransition = os.clock()
    self._lastDiscoverOpp = os.clock()
    self._lastDiscoverDog = os.clock()
    self._lastStuckAt = os.clock()
    self._ownerIdValue = obj:WaitForChild(DogConsts.OWNER_ID_VALUE_NAME)
    self._maid:GiveTask(self._ownerIdValue.Changed:Connect(function()
        self:_updateOwner()
    end))
    self:_updateOwner()
    self._targetIdValue = obj:WaitForChild(DogConsts.TARGET_ID_VALUE_NAME)
    self._maid:GiveTask(self._targetIdValue.Changed:Connect(function()
        self:_updateTarget()
    end))
    self:_updateTarget()
    self._maid:GiveTask(RunService.Heartbeat:Connect(function()
        self:_updateAnimSpeed()
    end))
    self._barkRemote = obj:WaitForChild(DogConsts.BARK_REMOTE_NAME)
    self._maid:GiveTask(self._barkRemote.OnClientEvent:Connect(function()
        self:_bark()
    end))
    self._animRemote = obj:WaitForChild(DogConsts.ANIM_REMOTE_NAME)
    self._maid:GiveTask(self._animRemote.OnClientEvent:Connect(function(p1)
        self:_playAnim(p1)
    end))
    self._isMountedValue = obj:WaitForChild(DogConsts.IS_MOUNTED_NAME)
    self._maid:GiveTask(self._isMountedValue.Changed:Connect(function(value)
        if value then
            self:SetAnimation(DogConsts.ANIM_STATE.REST)
        else
            self._obj:SetPrimaryPartCFrame(self._obj.PrimaryPart.CFrame * CFrame.new(0, 10, 0))
        end

        self:_setEnabled(not value)
    end))
    self._giveUpRemote = obj:WaitForChild(DogConsts.GIVE_UP_REMOTE_NAME)
    self._lastGiveUpSend = os.clock()
    self:_updateBreed(self._breedIdValue.Value)
    self._maid:GiveTask(self._breedIdValue.Changed:Connect(function(value)
        self:_updateBreed(value)
    end))
    self:SetState(DogConsts.STATE.FOLLOW)
    self:SetAnimation(DogConsts.ANIM_STATE.IDLE)

    local Collider = self._obj:FindFirstChild("Collider")

    if not Collider then
        error("Dog is missing `Collider` part.")
    end

    self._collider = Collider
    self:_setEnabled(true)

    return self
end

function Dog._setEnabled(self, enabled)
    self._enabled = enabled
end

function Dog._setForcesEnabled(self, p4)
    if p4 then
        self._bodyVelocity.MaxForce = DogConsts.BODY_VELOCITY_MAX_FORCE
        self._bodyGyro.MaxTorque = DogConsts.BODY_GYRO_MAX_TORQUE
    else
        self._bodyVelocity.MaxForce = Vector3.new()
        self._bodyGyro.MaxTorque = Vector3.new()
    end
end

function Dog._updateBreed(self, value)
    assert(value ~= nil)
    self:_loadAnimations(value)
end

function Dog._loadAnimations(self, value)
    assert(value ~= nil)
    assert(self._mapAnimTrack[DogConsts.ANIM_STATE.WALK] == nil)

    for key, animInst in pairs(DogSystem.getAnimInsts(value)) do
        self._mapAnimTrack[key] = self._animController:LoadAnimation(animInst)
    end
end

function Dog._getAnimTrack(self, p8)
    local animTrack = self._mapAnimTrack[p8]

    if not animTrack then
        return
    end

    return animTrack
end

function Dog._updateOwner(self)
    local Owner = self:GetOwner()

    if Owner then
        local maid = Maid.new()

        self._maid.ownerMaid = maid

        if Owner == LocalPlayer then
            maid:GiveTask(RunService.Heartbeat:Connect(function()
                self:_updateLocalOwner()
            end))
            maid:GiveTask(self._obj.Mouth.Touched:Connect(function(...)
                self:_onMouthTouched(...)
            end))
            maid:GiveTask(Interval.every(1):Connect(function()
                local rootPart = PlayerUtils.getRootPart(Owner)

                if not rootPart then
                    return
                end

                local now = os.clock()

                if self._stateId ~= DogConsts.STATE.ATTACK then
                    local PrimaryPart = self._obj.PrimaryPart

                    if (rootPart.Position - PrimaryPart.Position).Magnitude > DogConsts.TELEPORT_AFTER_DIST
                        or now - self._lastStuckAt > DogConsts.TELEPORT_AFTER_STUCK_FOR then
                        self._obj:SetPrimaryPartCFrame(rootPart.CFrame * CFrame.new(0, 10, 5))
                    end
                end
            end))
            self._maid:GiveTask(VehicleUtils.OnVehicleEntered:Connect(function(p10, p11)
                if p11 or not p10.Model:FindFirstChild("DogSit") then
                    return
                end

                self:_setEnabled(false)
                self:_setForcesEnabled(false)
            end))
            self._maid:GiveTask(VehicleUtils.OnVehicleExited:Connect(function(p12, p13)
                if p13 or not p12.Model:FindFirstChild("DogSit") then
                    return
                end

                self:_setEnabled(true)
                self:_setForcesEnabled(true)
            end))
            self:_setEnabled(true)
            self:_setForcesEnabled(true)
            maid:GiveTask(function()
                self:_setEnabled(false)
                self:_setForcesEnabled(false)
            end)
        end
    else
        self._maid.ownerMaid = nil
    end
end

function Dog._updateTarget(self)
    if self:GetTarget() then
        self:SetState(DogConsts.STATE.ATTACK)
    else
        self:SetState(DogConsts.STATE.FOLLOW)
    end
end

function Dog._onMouthTouched(self, p16)
    local now = os.clock()
    local Target = self:GetTarget()

    if Target and p16:IsDescendantOf(Target.Character) and now - self._lastAttack < 2 and now - self._lastAttackSend > 1 then
        self._lastAttackSend = now
        self._damageRemote:FireServer()
    end
end

function Dog.GetBreedId(self)
    return self._breedIdValue.Value
end

function Dog._playAnim(self, p19)
    local animTrack = self:_getAnimTrack(p19)

    if animTrack then
        animTrack:Play(0.25)
    end
end

function Dog._playAnimNetwork(self, p21)
    self:_playAnim(p21)
    self._animRemote:FireServer(p21)
end

function Dog.SetAnimation(self, animStateId)
    assert(animStateId ~= self._animStateId)

    if self._animTrack ~= nil then
        local _animTrack = self._animTrack

        self._animTrack = nil
        _animTrack:Stop(0.25)
    end

    self._animStateId = animStateId
    self._animTrack = self:_getAnimTrack(animStateId)

    if self._animTrack then
        self._animTrack:Play(0.25)
    end

    if animStateId == DogConsts.ANIM_STATE.PET then
        local Owner = self:GetOwner()

        if PlayerUtils.getHumanoid(Owner) then
            local petTrack = DogSystem.getPetTrack()

            if petTrack then
                if Owner == LocalPlayer then
                    petTrack:Play(0.25)

                    local connection

                    connection = petTrack.Stopped:Connect(function()
                        connection:Disconnect()
                        self:SetAnimation(DogConsts.ANIM_STATE.IDLE_PLAY)
                    end)
                else
                    Promise.delay(petTrack.Length):andThen(function()
                        self:SetAnimation(DogConsts.ANIM_STATE.IDLE_PLAY)
                    end)
                end
            end
        end
    elseif animStateId == DogConsts.ANIM_STATE.IDLE_PLAY then
        Promise.delay(1):andThen(function()
            self:SetAnimation(DogConsts.ANIM_STATE.IDLE)
            self:_updateTarget()
        end)
    end

    local BreedId = self:GetBreedId()
    local v1 = DogConsts.ANIM_SPS[BreedId][self._animStateId]

    if v1 and self._animTrack then
        self._animTrack:AdjustSpeed(self._speed / v1)
    end

    self._lastAnimTransition = os.clock()
end

function Dog._bark(self)
    if self._animStateId == DogConsts.ANIM_STATE.REST then
        self:SetAnimation(DogConsts.ANIM_STATE.IDLE)
    end

    self:_playAnim(DogConsts.ANIM_STATE.BARK)

    local BreedId = self:GetBreedId()
    local v2 = DogConsts.BARK_SOUND_ID[BreedId]

    Audio.ObjectLocal(self._obj.PrimaryPart, v2, {
        Volume = 0.3,
        Pitch = 1 + 0.1 * math.random()
    })
end

function Dog.Bark(self)
    self._barkRemote:FireServer()
    self:_bark()
end

function Dog.SetState(self, stateId)
    assert(stateId ~= nil)

    if stateId == DogConsts.STATE.ATTACK then
        self._attackStateId = DogConsts.ATTACK_STATE.TO
        self._goToPosition = nil
    end

    self._stateId = stateId
end

function Dog.DistanceTo(self, p27)
    return ((p27 - self._obj.PrimaryPart.Position) * Vector3.new(1, 0, 1)).Magnitude
end

function Dog._getGoalRootPart(self)
    local v3 = if self._stateId == DogConsts.STATE.ATTACK then self:GetTarget() elseif self._stateId == DogConsts.STATE.FOLLOW then self:GetOwner() else nil

    if not v3 then
        return
    end

    return PlayerUtils.getRootPart(v3)
end

function Dog._getGoalPos(self)
    local goalRootPart = self:_getGoalRootPart()

    if not goalRootPart then
        return
    end

    if self._stateId == DogConsts.STATE.ATTACK then
        if self._attackStateId == DogConsts.ATTACK_STATE.TO then
            return goalRootPart.Position + goalRootPart.Velocity * DogConsts.ATTACK_LEAD_TIME
        end

        if self._attackStateId == DogConsts.ATTACK_STATE.AWAY then
            return self._goToPosition
        end
    else
        if self._stateId == DogConsts.STATE.FOLLOW then
            local _lastRootPartPos = self._lastRootPartPos
            local Position = goalRootPart.Position

            if _lastRootPartPos and (Position - _lastRootPartPos).Magnitude > 0.1
                or not self._goalPos
                or not _lastRootPartPos then
                self._lastRootPartPos = Position

                local v4 = goalRootPart.CFrame * Vector3.new(-4, 0, 1)
                local v5 = goalRootPart.CFrame * Vector3.new(4, 0, 1)

                if self:DistanceTo(v4) < self:DistanceTo(v5) then
                    return v4
                end

                return v5
            end

            return self._goalPos
        end

        if self._stateId ~= DogConsts.STATE.REST and self._stateId ~= DogConsts.STATE.PET then
            error("Invalid state")
        end
    end
end

function Dog._getTargetSpeed(self, goalPos, dt)
    local targetSpeed = 0

    if self._goalPos then
        local target = (goalPos - self._goalPos).Magnitude / dt

        targetSpeed = self._targetSpeedSpring:SetTarget(target)

        if targetSpeed < target then
            self._targetSpeedSpring.Freq = 3

            return targetSpeed
        end

        self._targetSpeedSpring.Freq = 10
    end

    return targetSpeed
end

function Dog._getGoalSpeed(self, magnitude)
    local BreedId = self:GetBreedId()
    local v6 = DogConsts.TOP_SPEED[BreedId]

    if self._stateId == DogConsts.STATE.ATTACK then
        return v6 * 0.8
    end

    if self._stateId == DogConsts.STATE.FOLLOW then
        local n1 = 0

        if magnitude >= 1 then
            local v7 = magnitude / 5
            local v8 = self._targetSpeed + v7
            local v9 = (magnitude - 6) / 122
            local v10 = (1 - v9) * 10 + v9 * v6

            n1 = math.max(v8, v10)
        end

        if n1 <= 4 then
            n1 = 0
        end

        return (math.clamp(n1, 0, v6))
    end
end

function Dog.Jump(self)
    if not self._enabled then
        return
    end

    self._lastJump = os.clock()
    self._obj.PrimaryPart.Velocity = Vector3.new(0, 30, 0)
end

function Dog._getNearestDog(self, p34)
    local Owner = self:GetOwner()
    local rootPart = PlayerUtils.getRootPart(Owner)

    if not rootPart then
        return
    end

    local v11 = p34 or (1/0)
    local nearestDog

    for _, v12 in ipairs(DogSystem.getAll()) do
        if v12 ~= self and v12:GetOwner().TeamValue.Value ~= Owner.TeamValue.Value then
            local distance = (v12._obj.PrimaryPart.Position - rootPart.Position).Magnitude

            if distance < v11 then
                v11 = distance
                nearestDog = v12
            end
        end
    end

    return nearestDog
end

function Dog._getNearestOpp(self, p36)
    local Owner = self:GetOwner()
    local rootPart = PlayerUtils.getRootPart(Owner)

    if not rootPart then
        return
    end

    local v13 = p36 or (1/0)
    local nearestOpp

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= Owner and player.TeamValue.Value ~= Owner.TeamValue.Value then
            local rootPart2 = PlayerUtils.getRootPart(player)

            if rootPart2 then
                local distance = (rootPart2.Position - rootPart.Position).Magnitude

                if distance < v13 then
                    v13 = distance
                    nearestOpp = player
                end
            end
        end
    end

    return nearestOpp
end

function Dog._updateAnimSpeed(self)
    if not self._enabled then
        return
    end

    local Owner = self:GetOwner()
    local rootPart = PlayerUtils.getRootPart(Owner)

    if not rootPart then
        return
    end

    local PrimaryPart = self._obj.PrimaryPart

    if self._stateId == DogConsts.STATE.REST or self._stateId == DogConsts.STATE.PET then
        local Position = rootPart.Position
        local v14 = PrimaryPart.Position - Position
        local Magnitude = v14.Magnitude
        local dot = v14.Unit:Dot(rootPart.CFrame.LookVector)

        if Magnitude > 8 then
            self:_updateTarget()
        elseif Magnitude < 4 and dot > 0.75 and self._stateId ~= DogConsts.STATE.PET then
            self:SetAnimation(DogConsts.ANIM_STATE.PET)
            self:SetState(DogConsts.STATE.PET)
        end
    end

    if self._stateId == DogConsts.STATE.FOLLOW or self._stateId == DogConsts.STATE.ATTACK then
        local speed = PrimaryPart.Velocity.Magnitude

        if speed < 1 then
            speed = 0
        end

        if math.abs(speed - self._animSpeed) > 1 or self._animSpeed ~= 0 and speed == 0 then
            self:SetAnimSpeed(speed)
        end
    end

    local now = os.clock()

    if self._stateId == DogConsts.STATE.FOLLOW
        and self._animStateId == DogConsts.ANIM_STATE.IDLE
        and now - self._lastAnimTransition > 6 then
        self:SetState(DogConsts.STATE.REST)
        self:SetAnimation(DogConsts.ANIM_STATE.REST)
    end
end

function Dog._discoverDog(self)
    local lastDiscoverDog = os.clock()
    local PrimaryPart = self._obj.PrimaryPart

    self._lastDiscoverDog = lastDiscoverDog

    local nearestDog = self:_getNearestDog(DogConsts.CONFUSION_OPP_RADIUS)

    if nearestDog then
        self:SetDirection(((nearestDog._obj.PrimaryPart.Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)
        self:Bark()
        self:_playAnimNetwork(DogConsts.ANIM_STATE.POINT)

        return true
    end
end

function Dog._discoverOpp(self)
    local lastDiscoverOpp = os.clock()
    local PrimaryPart = self._obj.PrimaryPart

    self._lastDiscoverOpp = lastDiscoverOpp

    local nearestOpp = self:_getNearestOpp(DogConsts.BARK_OPP_RADIUS)

    if nearestOpp then
        self:_barkAt(((PlayerUtils.getRootPart(nearestOpp).Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)

        return true
    end
end

function Dog._barkAt(self, direction)
    assert(math.abs(direction.Magnitude - 1) < 0.001)
    self:SetDirection(direction)
    self:Bark()
    self:_playAnimNetwork(DogConsts.ANIM_STATE.POINT)
end

function Dog._updateLocalOwner(self)
    if not self._enabled then
        return
    end

    local now = os.clock()
    local dt = now - self._lastUpdate

    self._lastUpdate = now

    if self._stateId ~= DogConsts.STATE.FOLLOW and self._stateId ~= DogConsts.STATE.ATTACK then
        self._lastStuckAt = now

        if (self._animStateId == DogConsts.ANIM_STATE.IDLE or self._animStateId == DogConsts.ANIM_STATE.REST)
            and now - self._lastAnimTransition > 1.5 then
            local PrimaryPart = self._obj.PrimaryPart
            local nearestDog = self:_getNearestDog(DogConsts.BARK_CONFUSION_RADIUS)

            if nearestDog then
                if now - self._lastDiscoverDog > 1 then
                    self._lastDiscoverDog = now
                    self:_barkAt(((nearestDog._obj.PrimaryPart.Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)
                end
            else
                local nearestOpp = self:_getNearestOpp(DogConsts.BARK_OPP_RADIUS)

                if nearestOpp and now - self._lastDiscoverOpp > 10 then
                    self._lastDiscoverOpp = now
                    self:_barkAt(((PlayerUtils.getRootPart(nearestOpp).Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)
                end
            end
        end

        if self._stateId == DogConsts.STATE.ATTACK
            and now - self._lastStuckAt > DogConsts.GIVE_UP_AFTER_STUCK_FOR
            and now - self._lastGiveUpSend > 1 then
            self._lastGiveUpSend = now
            self._giveUpRemote:FireServer()
        end

        return
    end

    local goalPos = self:_getGoalPos()

    if not goalPos then
        return
    end

    self._targetSpeed = self:_getTargetSpeed(goalPos, dt)
    self._goalPos = goalPos

    local PrimaryPart2 = self._obj.PrimaryPart
    local v15 = (goalPos - PrimaryPart2.Position) * Vector3.new(1, 0, 1)
    local Magnitude = v15.Magnitude
    local goalSpeed = self:_getGoalSpeed(Magnitude)

    self:SetSpeed(goalSpeed)

    if goalSpeed > 0 then
        self:SetDirection(v15.Unit)
    end

    local v16 = if self:GetBreedId() == DogConsts.ENUM_BREED.GERMAN then -1 else 1

    self._bodyGyro.CFrame = CFrame.new(Vector3.new(), self._direction * v16) + PrimaryPart2.Position
    self._bodyVelocity.Velocity = PrimaryPart2.CFrame.LookVector * v16 * self._speed

    if math.abs((PrimaryPart2.Velocity:Dot(PrimaryPart2.CFrame.LookVector))) > goalSpeed * 0.5 or goalSpeed < 5 then
        self._lastStuckAt = now
    end

    if now - self._lastStuckAt > 0.1 and now - self._lastJump > 0.5 then
        self:Jump()
    end

    if self._stateId == DogConsts.STATE.ATTACK then
        if self._attackStateId == DogConsts.ATTACK_STATE.TO then
            local ATTACK_LEAD_TIME = DogConsts.ATTACK_LEAD_TIME

            if Magnitude <= goalSpeed * ATTACK_LEAD_TIME and not self._goToPosition then
                local x = math.random() * 8 + 16

                if math.random() > 0.5 then
                    x = -x
                end

                local z = math.random() * 8 + 16

                if math.random() > 0.5 then
                    z = -z
                end

                local v17 = goalPos + Vector3.new(x, 0, z)
                local PrimaryPart_2Position = PrimaryPart2.Position
                local goalRootPart = self:_getGoalRootPart()
                local _, position = RayCast.RayIgnoreNonCollideWithIgnoreList(PrimaryPart_2Position, (v17 - PrimaryPart_2Position).Unit, (v17 - PrimaryPart_2Position).Magnitude, {
                    self._obj,
                    goalRootPart.Parent
                })

                self._goToPosition = position
                self._lastAttack = os.clock()
                self:Jump()
                self:Bark()
                Promise.delay(ATTACK_LEAD_TIME):andThen(function()
                    self._attackStateId = DogConsts.ATTACK_STATE.AWAY
                end)
            end
        elseif self._attackStateId == DogConsts.ATTACK_STATE.AWAY and Magnitude <= 10 then
            self._goToPosition = nil
            self._attackStateId = DogConsts.ATTACK_STATE.TO
        end

        if DogConsts.GIVE_UP_AFTER_DIST < Magnitude and now - self._lastGiveUpSend > 1 then
            self._lastGiveUpSend = now
            self._giveUpRemote:FireServer()
        end
    end

    if self._animStateId ~= DogConsts.ANIM_STATE.IDLE then
        if self._animStateId == DogConsts.ANIM_STATE.REST then
            _lastAnimTransition = self._lastAnimTransition
            v18 = now - _lastAnimTransition
            v19 = 1.5

            if v19 < v18 then
                _obj = self._obj
                PrimaryPart = _obj.PrimaryPart
                v20 = DogConsts
                BARK_CONFUSION_RADIUS = v20.BARK_CONFUSION_RADIUS
                nearestDog = self:_getNearestDog(BARK_CONFUSION_RADIUS)

                if nearestDog then
                    _lastDiscoverDog = self._lastDiscoverDog
                    v21 = now - _lastDiscoverDog
                    v22 = 1

                    if v22 < v21 then
                        self._lastDiscoverDog = now
                        _obj2 = nearestDog._obj
                        PrimaryPart3 = _obj2.PrimaryPart
                        Position = PrimaryPart3.Position
                        Position2 = PrimaryPart.Position
                        v23 = Position - Position2
                        v24 = Vector3.new(1, 0, 1)
                        v25 = v23 * v24
                        Unit = v25.Unit
                        self:_barkAt(Unit)
                    end
                else
                    v26 = DogConsts
                    BARK_OPP_RADIUS = v26.BARK_OPP_RADIUS
                    nearestOpp = self:_getNearestOpp(BARK_OPP_RADIUS)

                    if nearestOpp then
                        _lastDiscoverOpp = self._lastDiscoverOpp
                        v27 = now - _lastDiscoverOpp
                        v28 = 10

                        if v28 < v27 then
                            self._lastDiscoverOpp = now
                            v29 = PlayerUtils
                            getRootPart = v29.getRootPart
                            v30 = nearestOpp
                            rootPart = getRootPart(v30)
                            Position3 = rootPart.Position
                            Position4 = PrimaryPart.Position
                            v31 = Position3 - Position4
                            v32 = Vector3.new(1, 0, 1)
                            v33 = v31 * v32
                            Unit2 = v33.Unit
                            self:_barkAt(Unit2)
                        end
                    end
                end
            end
        end
    elseif now - self._lastAnimTransition > 1.5 then
        local PrimaryPart = self._obj.PrimaryPart
        local nearestDog = self:_getNearestDog(DogConsts.BARK_CONFUSION_RADIUS)

        if nearestDog then
            if now - self._lastDiscoverDog > 1 then
                self._lastDiscoverDog = now
                self:_barkAt(((nearestDog._obj.PrimaryPart.Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)
            end
        else
            local nearestOpp = self:_getNearestOpp(DogConsts.BARK_OPP_RADIUS)

            if nearestOpp and now - self._lastDiscoverOpp > 10 then
                self._lastDiscoverOpp = now
                self:_barkAt(((PlayerUtils.getRootPart(nearestOpp).Position - PrimaryPart.Position) * Vector3.new(1, 0, 1)).Unit)
            end
        end
    end

    if self._stateId == DogConsts.STATE.ATTACK
        and now - self._lastStuckAt > DogConsts.GIVE_UP_AFTER_STUCK_FOR
        and now - self._lastGiveUpSend > 1 then
        self._lastGiveUpSend = now
        self._giveUpRemote:FireServer()
    end
end

function Dog.SetDirection(self, direction)
    self._direction = direction
end

function Dog.SetSpeed(self, speed)
    if speed < 0 then
        speed = 0
    end

    self._speed = speed
end

function Dog.SetAnimSpeed(self, animSpeed)
    self._animSpeed = animSpeed

    if animSpeed > 21 then
        if self._animStateId ~= DogConsts.ANIM_STATE.SPRINT then
            self:SetAnimation(DogConsts.ANIM_STATE.SPRINT)
        end
    elseif animSpeed > 0.01 then
        if self._animStateId ~= DogConsts.ANIM_STATE.WALK then
            self:SetAnimation(DogConsts.ANIM_STATE.WALK)
        end
    elseif self._animStateId ~= DogConsts.ANIM_STATE.IDLE then
        self:SetAnimation(DogConsts.ANIM_STATE.IDLE)
    end

    if self._animStateId then
        local BreedId = self:GetBreedId()
        local v34 = DogConsts.ANIM_SPS[BreedId][self._animStateId]

        if v34 and self._animTrack then
            if animSpeed <= 0.01 then
                animSpeed = 0.01
            end

            self._animTrack:AdjustSpeed(animSpeed / v34)
        end
    end
end

function Dog.GetOwner(self)
    local _ownerIdValue = self._ownerIdValue

    if not _ownerIdValue then
        return
    end

    local Value = _ownerIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function Dog.GetTarget(self)
    local _targetIdValue = self._targetIdValue

    if not _targetIdValue then
        return
    end

    local Value = _targetIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function Dog.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return Dog
