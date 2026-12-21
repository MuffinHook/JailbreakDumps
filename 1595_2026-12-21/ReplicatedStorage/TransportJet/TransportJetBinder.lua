local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Interval = require(ReplicatedStorage.Std.Interval)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local BezierPath = require(ReplicatedStorage.Game.BezierPath)
local GraphUtils = require(ReplicatedStorage.Game.Cart.GraphUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local TransportJetConsts = require(ReplicatedStorage.TransportJet.TransportJetConsts)
local vector = Vector3.new()
local TransportJetBinder = {}

TransportJetBinder.__index = TransportJetBinder
setmetatable(TransportJetBinder, BaseObject)

function TransportJetBinder.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, TransportJetBinder)

    local clone = ReplicatedStorage.TransportJet.Res.TransportJet:Clone()

    clone.Parent = workspace
    self.visualModel = clone
    self.maid:GiveTask(clone)
    self.jetEngineSound = Audio.ObjectLocal(self.visualModel.PrimaryPart, 9553468279, {
        Looped = true,
        RollOffMinDistance = 32,
        RollOffMaxDistance = 512,
        Volume = 0,
        DoNotPlay = true
    })
    self.maid:GiveTask(self.jetEngineSound)
    self.jetWindSound = Audio.ObjectLocal(self.visualModel.PrimaryPart, 9553467792, {
        Looped = true,
        RollOffMinDistance = 64,
        RollOffMaxDistance = 512,
        Volume = 0,
        DoNotPlay = true
    })
    self.maid:GiveTask(self.jetWindSound)

    local v1 = false

    local function action(_, p2)
        if p2 then
            local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)
            local Position = rootPart.Position

            if v1 then
                return
            end

            v1 = true

            local confirmation = Confirmation.new(("Fly across the map for $%s?"):format(TransportJetConsts.LAUNCH_COST_CASH))

            confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
                instance:FindFirstChild(TransportJetConsts.REQUEST_LAUNCH_REMOTE_NAME):FireServer()
            end))
            confirmation.Maid:GiveTask(function()
                v1 = false
            end)
            confirmation.Maid:GiveTask(Interval.every(1):Connect(function()
                if (Position - rootPart.Position).Magnitude > 16 then
                    confirmation:Destroy()
                end
            end))

            return true
        end
    end

    local RequestLaunch = clone:FindFirstChild("RequestLaunch")
    local t1 = {
        Name = "Launch",
        Timed = false,
        Dist = 7,
        PreUpdatePeriod = 0.5,
        Part = RequestLaunch,
        ValidRoot = clone,
        PreUpdateFun = function(p3)
            p3.Enabled = self:GetDoorOpen() and self:GetTimeTilLand() <= 0
        end,
        Callback = action
    }

    self.maid:GiveTask(CircleAction.Add(t1, RequestLaunch))

    local Door = clone:FindFirstChild("Door")
    local innerModel = DoorUtils.getInnerModel(Door)
    local PrimaryPart = innerModel and innerModel.PrimaryPart or Door.PrimaryPart
    local t2 = {
        Name = "Open Door",
        Timed = true,
        Duration = 1,
        NoRay = true,
        Dist = 10,
        PreUpdatePeriod = 0.5,
        Part = PrimaryPart,
        ValidRoot = clone,
        PreUpdateFun = function(p4)
            p4.Enabled = self:_isLocalStanding() and not self:GetDoorOpen() and self:GetTimeTilLand() > 0
        end,
        Callback = function(_, p6)
            if p6 then
                instance:FindFirstChild(TransportJetConsts.REQUEST_DOOR_REMOTE_NAME):FireServer()

                return true
            end
        end
    }

    self.maid:GiveTask(CircleAction.Add(t2, PrimaryPart))

    local function updateDoorOpen()
        self:SetDoorOpen((self:GetDoorOpen()))
    end

    local DoorOpen = self:GetDoorOpen()

    self:SetDoorOpen(DoorOpen)
    self.maid:GiveTask(instance:GetAttributeChangedSignal(TransportJetConsts.DOOR_OPEN_ATTR_NAME):Connect(updateDoorOpen))
    self.maid:GiveTask(instance:GetAttributeChangedSignal(TransportJetConsts.LAUNCHED_AT_ATTR_NAME):Connect(updateDoorOpen))
    self.maid:GiveTask(Interval.every(0.5):Connect(function()
        if self:_isLocalStanding() then
            self.shouldMovePlayer = true
        else
            self.shouldMovePlayer = false
        end
    end))
    self.lastCF = nil
    self.realRoll = 0
    self.maid:GiveTask(RxInstanceUtils.observeAttribute(instance, TransportJetConsts.LAUNCHED_AT_ATTR_NAME, function()
        self:_update()
    end))
    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(instance, TransportJetConsts.PATH_POINTS_OBJ_NAME, function(p7, maid)
        if p7 then
            maid:GiveTask(p7.Changed:Connect(function()
                self:_update()
            end))
        end

        self:_update()
    end))

    return self
end

function TransportJetBinder._isLocalStanding(self)
    local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)
    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
    raycastParams.FilterDescendantsInstances = self.visualModel:FindFirstChild("TransportFloors"):GetChildren()

    if not rootPart then
        return false
    end

    return workspace:Raycast(rootPart.Position, Vector3.new(0, -20, 0), raycastParams) ~= nil
end

function TransportJetBinder._update(self)
    local maid = Maid.new()

    self.maid.runningMaid = maid

    local launchedAt = self.obj:GetAttribute(TransportJetConsts.LAUNCHED_AT_ATTR_NAME)
    local pathPointsObj = self.obj:FindFirstChild(TransportJetConsts.PATH_POINTS_OBJ_NAME)

    if not pathPointsObj then
        return
    end

    local Value = pathPointsObj.Value

    if not Value then
        return
    end

    local nodeOffsetStart = Value:GetAttribute(TransportJetConsts.NODE_OFFSET_START_ATTR_NAME) or 0
    local nodeOffsetEnd = Value:GetAttribute(TransportJetConsts.NODE_OFFSET_END_ATTR_NAME) or 0
    local bezierPath = BezierPath.new()
    local positions = {}

    for i = 1, #Value:GetChildren() do
        local child = Value:FindFirstChild(i)

        assert(child ~= nil, "missing point")
        table.insert(positions, child.Position)
    end

    assert(#positions > 0, "no points for transport jet")
    bezierPath:SetPoints(positions)
    bezierPath:SetNodeOffset(nodeOffsetStart, nodeOffsetEnd + 1)

    local v2 = bezierPath:ApproximateLength(10000)
    local t3 = {}
    local RUNWAY_LENGTH = TransportJetConsts.RUNWAY_LENGTH
    local TOP_SPEED = TransportJetConsts.TOP_SPEED

    table.insert(t3, {
        timeUntil = 10000000000,
        speedStart = 0,
        speedEnd = TOP_SPEED
    })
    assert(GraphUtils.constrainLastTimeToReachTarget(t3, RUNWAY_LENGTH), "cannot constrain last time to reach target")
    table.insert(t3, {
        timeUntil = 10000000000,
        speedStart = TOP_SPEED,
        speedEnd = TOP_SPEED
    })
    assert(
        GraphUtils.constrainLastTimeToReachTarget(t3, v2 - RUNWAY_LENGTH),
        "cannot constrain last time to reach target"
    )
    table.insert(t3, {
        timeUntil = 10000000000,
        speedEnd = 0,
        speedStart = TOP_SPEED
    })
    assert(GraphUtils.constrainLastTimeToReachTarget(t3, v2), "cannot constrain last time to reach target")
    GraphUtils.cap(t3)

    local timeUntil = t3[#t3 - 1].timeUntil
    local Door = self.visualModel:FindFirstChild("Door")
    local duration = DoorUtils.getDuration(Door)

    self.flightDuration = timeUntil
    self.doorDuration = duration

    local WorldPosition
    local lastTime = os.clock()

    local function setFlightElapsed(flightElapsed)
        local now = os.clock()
        local WorldPosition3, WorldPosition2 = bezierPath:GetWorldPositionAt((GraphUtils.calculateDist(t3, flightElapsed)))
        local v6 = timeUntil - flightElapsed

        if WorldPosition then
            local v8 = (WorldPosition3 - WorldPosition).Magnitude / (now - lastTime)

            self.jetEngineSound.Volume = math.clamp(v8 / 100, 0, 1) * 0.8
            self.jetEngineSound.PlaybackSpeed = math.clamp(v8 / 100, 0, 1) * 0.2 + 0.8
            self.jetWindSound.Volume = math.clamp(v8 / 25, 0, 1) * 1
        end

        lastTime = now
        WorldPosition = WorldPosition3

        local v7 = math.acos((self.visualModel.PrimaryPart.CFrame.LookVector:Dot(WorldPosition2.Unit))) * 10
        local realRoll = self:StepRoll(if v6 < 1 then 0 else v7, if v6 < 1 then 0.03 else 0.01)
        local lastCF = CFrame.lookAt(vector, WorldPosition2) * CFrame.Angles(0, 0, realRoll) + WorldPosition3

        if self.shouldMovePlayer then
            local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

            if rootPart and self.lastCF then
                local v9 = lastCF * self.lastCF:Inverse()

                rootPart.CFrame = v9 * rootPart.CFrame

                local cframe = CurrentCamera.CFrame:ToObjectSpace(CurrentCamera.Focus)

                CurrentCamera.CFrame = CurrentCamera.CFrame * cframe * (v9 - v9.p) * cframe:Inverse()
            end
        end

        self.lastCF = lastCF
        self.visualModel:PivotTo(lastCF)
    end

    local v3 = false
    local v4 = true

    maid:GiveTask((task.delay(duration + timeUntil * 0.5, function()
        Audio.ObjectLocal(self.visualModel.PrimaryPart, 9553470967)
    end)))
    self.jetEngineSound.Volume = 0
    self.jetEngineSound:Play()
    self.jetWindSound.Volume = 0
    self.jetWindSound:Play()
    maid:GiveTask(function()
        self.jetEngineSound:Stop()
        self.jetWindSound:Stop()
    end)

    local v5 = os.clock() + (launchedAt - workspace:GetServerTimeNow())

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local elapsed = os.clock() - v5
        local flightElapsed = elapsed < duration and 0
            or (if duration + timeUntil < elapsed then timeUntil else elapsed - duration)
        local v10 = duration < elapsed and elapsed < duration + timeUntil

        if v10 ~= v3 then
            v3 = v10

            for _, child in ipairs(self.visualModel:FindFirstChild("Turbines"):GetChildren()) do
                child:SetAttribute("SpinnerEnabled", v3)
                DoorUtils.getInnerModel(child):FindFirstChild("Turbine"):FindFirstChildWhichIsA("Attachment"):FindFirstChildWhichIsA("ParticleEmitter").Enabled = v3
            end
        end

        local v11 = duration + 2 < elapsed and elapsed < duration + timeUntil - 2

        if v11 ~= v4 then
            v4 = v11
            DoorUtils.setOpen(self.visualModel:FindFirstChild("FrontLandingGear"), v4)
            DoorUtils.setOpen(self.visualModel:FindFirstChild("RearLandingGear"), v4)
        end

        setFlightElapsed(flightElapsed)

        if duration * 2 + timeUntil < elapsed then
            self:_stopRunning()
        end
    end))
end

function TransportJetBinder._stopRunning(self)
    self.maid.runningMaid = nil
end

function TransportJetBinder.StepRoll(self, p12, p13)
    if p12 ~= p12 then
        p12 = 0
    end

    local realRoll = self.realRoll or 0

    realRoll += (p12 - realRoll) * p13
    self.realRoll = realRoll

    return realRoll
end

function TransportJetBinder.SetDoorOpen(self, doorOpen)
    local Door = self.visualModel:FindFirstChild("Door")

    DoorUtils.setOpen(Door, doorOpen)
    Audio.ObjectLocal(Door.PrimaryPart, 4487204926)
end

function TransportJetBinder.GetDoorOpen(self)
    return self.obj:GetAttribute(TransportJetConsts.DOOR_OPEN_ATTR_NAME) == true
end

function TransportJetBinder.GetTimeTilLand(self)
    local flightDuration = self.flightDuration
    local doorDuration = self.doorDuration

    if not flightDuration or not doorDuration then
        return 0
    end

    local launchedAt = self.obj:GetAttribute(TransportJetConsts.LAUNCHED_AT_ATTR_NAME)

    if not launchedAt then
        return 0
    end

    return flightDuration + doorDuration - (workspace:GetServerTimeNow() - launchedAt)
end

return Binder.new(TransportJetConsts.TAG_NAME, TransportJetBinder)
