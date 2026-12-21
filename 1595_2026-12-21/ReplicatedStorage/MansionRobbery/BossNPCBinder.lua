local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Audio = require(ReplicatedStorage.Std.Audio)
local TweenService = game:GetService("TweenService")
local NPC = require(ReplicatedStorage.NPC.NPC)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local BossNPCConsts = require(ReplicatedStorage.MansionRobbery.BossNPCConsts)
local BossNPCUtils = require(ReplicatedStorage.MansionRobbery.BossNPCUtils)
local Falling = require(ReplicatedStorage.Game.Falling)
local BossNPCShared = require(ReplicatedStorage.MansionRobbery.BossNPCShared)
local Maid = require(ReplicatedStorage.Std.Maid)
local RunService = game:GetService("RunService")
local mansionRobberyStore = require(ReplicatedStorage.MansionRobbery.mansionRobberyStore)
local MansionRobberyConsts = require(ReplicatedStorage.MansionRobbery.MansionRobberyConsts)
local CollectionService = game:GetService("CollectionService")
local MansionRobberyUtils = require(ReplicatedStorage.MansionRobbery.MansionRobberyUtils)
local NPCUtils = require(ReplicatedStorage.NPC.NPCUtils)
local NPCConsts = require(ReplicatedStorage.NPC.NPCConsts)
local Shake = require(ReplicatedStorage.Module.Shake)

local function shakeCamAt(position: vector, p1)
    local CurrentCamera = workspace.CurrentCamera
    local Value = Enum.RenderPriority.Last.Value
    local shake = Shake.new()

    shake.FadeInTime = 0
    shake.FadeOutTime = 0.125
    shake.Frequency = 0.1
    shake.Amplitude = p1 and p1.Amplitude or 1
    shake.PositionInfluence = Vector3.new(1, 1, 1)
    shake.RotationInfluence = Vector3.new(1, 1, 1)
    shake.Sustain = p1 and p1.Sustain or false

    local function callback(dt: vector, p2: vector)
        local v1 = (CurrentCamera.CFrame.Position - position).Magnitude / 100

        dt = Shake.InverseSquare(dt, v1)
        p2 = Shake.InverseSquare(p2, v1)
        CurrentCamera.CFrame *= CFrame.new(dt) * CFrame.Angles(p2.X, p2.Y, p2.Z)
    end

    shake:Start()
    shake:BindToRenderStep(Shake.NextRenderName(), Value, callback)

    return function()
        shake:StopSustain()
    end
end

local BossNPCBinder = {}

BossNPCBinder.__index = BossNPCBinder
setmetatable(BossNPCBinder, NPC)

function BossNPCBinder.new(p3, p4)
    local self = NPC.new(p3, p4)

    setmetatable(self, BossNPCBinder)
    self:_setupArmBoneData()

    local function getTargetPosition()
        local Position = Vector3.new(0, 0, 0)

        if NPCUtils.getTargetType(p3) == NPCConsts.DEST_TYPE.OBJ then
            local target = NPCUtils.getTarget(p3)

            if target then
                Position = target.Position
            end
        end

        local Position2 = self.obj:GetPivot().Position
        local v2 = Position - Position2
        local raycastParams = RaycastParams.new()

        raycastParams.FilterDescendantsInstances = { self.obj }

        local hit = Raycast.collidable(Position2, v2.Unit, v2.Magnitude, raycastParams)

        if hit then
            Position = hit.Position
        end

        return Position
    end

    self.maid.lastAttackMaidClient = nil

    local function handleAttackState()
        if self.maid.lastAttackMaidClient then
            self.maid.lastAttackMaidClient = nil
        end

        local objParent = self.obj.Parent

        assert(CollectionService:HasTag(objParent, MansionRobberyConsts.TAG_NAME), "Invalid mansionModel")

        if not MansionRobberyUtils.getIsPlayerInRobbery(objParent, Players.LocalPlayer) then
            return
        end

        local attackState = BossNPCUtils.getAttackState(p3)

        if attackState == BossNPCConsts.ATTACK_STATE.ExtendoWhack then
            self.maid.lastAttackMaidClient = self:PlayArmGrab(getTargetPosition)
        elseif attackState == BossNPCConsts.ATTACK_STATE.LaserSweep then
            self.maid.lastAttackMaidClient = self:PlayLaserSweepVisual(getTargetPosition)
        elseif attackState == BossNPCConsts.ATTACK_STATE.AuraBlast then
            self:PlayAuraBlast()
        elseif attackState == BossNPCConsts.ATTACK_STATE.MansionLasers then
            self.maid.lastAttackMaidClient = self:PlayMansionLasers()
        elseif attackState == BossNPCConsts.ATTACK_STATE.MansionCameras then
            self.maid.lastAttackMaidClient = self:PlayMansionCameras()
        elseif attackState == BossNPCConsts.ATTACK_STATE.CallInGuards then
            self.maid.lastAttackMaidClient = self:PlayCallInGuards()
        end
    end

    handleAttackState()
    self.maid:GiveTask(BossNPCUtils.getAttackStateChangedSignal(p3):Connect(handleAttackState))
    BossNPCShared.setup(self)

    return self
end

function BossNPCBinder._setupArmBoneData(self)
    local t1 = {
        "Shoulder.R.001",
        "Shoulder.R.002",
        "Shoulder.R.003",
        "Shoulder.R.004",
        "Arm.R.001",
        "Arm.R.002",
        "Arm.R.003",
        "Arm.R.004"
    }
    local allArmBoneData = {}

    for _, name in t1 do
        local child = self.obj.PrimaryPart:FindFirstChild(name, true)

        assert(child ~= nil, "missing arm bone")
        assert(child:IsA("Bone"), "bone is not a bone")

        local t2 = {
            bone = child,
            cf = child.CFrame
        }

        table.insert(allArmBoneData, t2)
    end

    self.allArmBoneData = allArmBoneData
    self.armBoneLungeTransforms = {
        CFrame.new(),
        CFrame.new(-0.53, 0.86, -0.07) * CFrame.Angles(0, -0.0002, 0.4672),
        CFrame.new(-0.57, 1.69, -0.13) * CFrame.Angles(0.0011, 0.0001, 0.1352),
        CFrame.new(-0.49, 2.11, -0.19) * CFrame.Angles(0.0008, 0.0001, 0.1112),
        CFrame.new(-0.02, 1.97, 0.02) * CFrame.Angles(0.0004, 0, -0.0002),
        CFrame.new(-0.01, 1.42, 0.02) * CFrame.Angles(0.0006, 0.0002, -0.0003),
        CFrame.new(0.07, 1.58, 0.49) * CFrame.Angles(0.2438, 0.1018, -0.0016),
        CFrame.new(0.06, 2.17, -0.15) * CFrame.Angles(0.0011, 0.0002, 0.1974)
    }
end

function BossNPCBinder._resetArmBones(self)
    for _, value in self.allArmBoneData do
        value.bone.CFrame = value.cf
    end
end

function BossNPCBinder._armGrabTarget(self: table, goal: vector, alpha: number, armBoneLungeTransforms: table)
    local allArmBoneData = self.allArmBoneData
    local TransformedWorldCFrame = allArmBoneData[1].bone.TransformedWorldCFrame
    local TransformedWorldCFramePosition = TransformedWorldCFrame.Position

    for i = 2, #allArmBoneData do
        local v3 = allArmBoneData[i]
        local localPoint = TransformedWorldCFrame:PointToObjectSpace(TransformedWorldCFramePosition:Lerp(goal, (i - 1) / (#allArmBoneData - 1)))
        local v4 = if armBoneLungeTransforms then armBoneLungeTransforms[i] else v3.bone.Transform
        local v5 = v3.cf * v4:Inverse() + localPoint

        v3.bone.CFrame = v3.cf:Lerp(v5, alpha)
        TransformedWorldCFrame *= v5 * v4
    end
end

function BossNPCBinder._armAnimateFromTo(p8: table, callback: (...any) -> ...any, start: number, goal: number, duration: number, p9)
    local startTime = os.clock()
    local v6, connection

    connection = RunService.Heartbeat:Connect(function()
        v6 = (os.clock() - startTime) / duration

        if v6 >= 1 then
            v6 = 1
            connection:Disconnect()
            connection = nil
        end

        local Value = TweenService:GetValue(v6, Enum.EasingStyle.Quart, p9)
        local alpha = start * (1 - Value) + goal * Value

        p8:_armGrabTarget(callback(), alpha, p8.armBoneLungeTransforms)
    end)

    return function()
        if connection then
            connection:Disconnect()
        end

        return v6
    end
end

function BossNPCBinder.DisplayAttackIndicator(self, p11)
    local maid = Maid.new()

    p11.targetingMaid = maid

    local target = NPCUtils.getTarget(self.obj)

    if not target then
        return
    end

    local Player = Players:GetPlayerFromCharacter(target.parent)

    if not Player then
        return
    end

    local clone = ReplicatedStorage.Resource:FindFirstChild("BossAttackIndicator"):Clone()

    clone.Anchored = true
    clone.CanCollide = false
    clone.CanTouch = false
    clone.CanQuery = false
    clone.Parent = workspace
    maid:GiveTask(clone)

    local startTime = os.clock()

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        if not Player then
            maid:Destroy()

            return
        end

        local Character = Player.Character

        if not Character or not Character:FindFirstChild("UpperTorso") then
            maid:Destroy()

            return
        end

        local v7 = Character.PrimaryPart.Position - Vector3.new(
            0,
            Character.Humanoid.HipHeight + Character.PrimaryPart.Size.Y / 2,
            0
        )
        local v8 = 6.283185307179586 * (os.clock() % 2) / 2

        clone.CFrame = CFrame.new(v7) * CFrame.Angles(0, v8, 0)

        local transparency = math.min(0.9, 1 - (math.cos((os.clock() - startTime) * 6) + 1) * 2 / 3)

        clone.Decal.Transparency = transparency
    end))
end

function BossNPCBinder.PlayArmGrab(self: table, getTargetPosition: (...any) -> ...any)
    local maid = Maid.new()
    local text
    local target = NPCUtils.getTarget(self.obj)

    if target then
        local Player = Players:GetPlayerFromCharacter(target.Parent)

        if Player then
            self:DisplayAttackIndicator(maid)

            local t3 = { "VP: %s, you're mine!", "VP: %s, you're going nowhere!", "VP: Not so fast %s!" }

            text = t3[math.random(#t3)]:format(Player.DisplayName)
        end
    end

    if not text then
        text = "VP: You're mine!"
    end

    mansionRobberyStore:dispatch({
        type = "setDialogueText",
        text = text
    })
    task.delay(3, function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = ""
        })
    end)

    local track = self.humanoid:WaitForChild("Animator"):LoadAnimation(self.obj:WaitForChild("ActionAnimationsFolder"):WaitForChild("LungeAnimation"))

    track:Play()
    maid:GiveTask(function()
        track:Stop()
        track:Destroy()
    end)

    local EXTENDO_WHACK_WARM_UP_DURATION = BossNPCConsts.EXTENDO_WHACK_WARM_UP_DURATION

    track:AdjustSpeed(0.2)
    maid:GiveTask(task.delay(EXTENDO_WHACK_WARM_UP_DURATION, function()
        track:AdjustSpeed(1)

        local duration = track.Length - 0.25

        maid.killAnimateTo = self:_armAnimateFromTo(getTargetPosition, 0, 1, duration, Enum.EasingDirection.In)
        Audio.ObjectLocal(self.obj.PrimaryPart, 11793693522, {
            Volume = 1,
            RollOffMinDistance = 64
        })
    end))

    local v9 = false

    maid:GiveTask(track.Stopped:Connect(function()
        if v9 then
            return
        end

        v9 = true

        local Position = getTargetPosition()

        if (Players.LocalPlayer.Character.PrimaryPart.Position - Position).Magnitude <= 3 then
            Falling.StartRagdolling(2)
            shakeCamAt(Position)
            Audio.ObjectLocal(Players.LocalPlayer.Character.PrimaryPart, 11793755625, {
                Volume = 1
            })
            self.obj:FindFirstChild(BossNPCConsts.DAMAGE_SELF_REMOTE_NAME):FireServer(40)
        else
            Audio.ObjectLocal(self.obj.PrimaryPart, 11793693028, {
                Volume = 0.3
            })
        end

        self:_armAnimateFromTo(getTargetPosition, 1, 0, 0.2, Enum.EasingDirection.Out)
        task.delay(0.2, function()
            maid:DoCleaning()
            Audio.ObjectLocal(self.obj.PrimaryPart, 11793694003, {
                Volume = 0.5,
                RollOffMinDistance = 64
            })
        end)
    end))
    maid:GiveTask(function()
        self:_resetArmBones()
    end)

    return maid
end

function BossNPCBinder.PlayLaserSweepVisual(self: table, getTargetPosition: (...any) -> ...any)
    local t4 = {
        "VP: Block this you filthy casual!",
        "VP: I'll turn you to dust with this unstoppable weapon!",
        "VP: You'll never defeat me with that puny arsenal, my laser will decimate you all!",
        "VP: You'll never be able to dodge my laser's deadly beam!"
    }

    mansionRobberyStore:dispatch({
        type = "setDialogueText",
        text = t4[math.random(#t4)]
    })
    task.delay(3, function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = ""
        })
    end)

    local maid = Maid.new()
    local track = self.humanoid:WaitForChild("Animator"):LoadAnimation(self.obj:WaitForChild("ActionAnimationsFolder"):WaitForChild("AimAnimation"))

    track:Play()
    maid:GiveTask(function()
        track:Stop()
        track:Destroy()
    end)

    local v10 = false

    maid:GiveTask(track.Stopped:Connect(function()
        if v10 then
            return
        end

        v10 = true
        track:Play()
        track:AdjustSpeed(0)
        track.TimePosition = track.Length - 0.001
    end))
    Audio.ObjectLocal(self.obj.PrimaryPart, 11831682028, {
        Volume = 0.3,
        RollOffMinDistance = 64
    })
    maid:GiveTask(task.delay(BossNPCConsts.LASER_SWEEP_WARM_UP_DURATION, function()
        local Part = Instance.new("Part")

        Part.CanCollide = false
        Part.CanQuery = false
        Part.CanTouch = false
        Part.Anchored = true
        Part.Material = Enum.Material.Neon
        Part.Color = Color3.new(1, 0.1, 0.1)
        Part.Size = Vector3.new(0.2, 0.2, 1)
        Part.Parent = workspace
        maid:GiveTask(Part)
        Audio.ObjectLocal(Part, 11793588989, {
            Volume = 1
        })
        maid:GiveTask((Audio.ObjectLocal(Part, 11793547887, {
            Looped = true,
            Volume = 0.5
        })))

        local v11 = self.obj.PrimaryPart.CFrame * Vector3.new(0, -10, -10)
        local seen = {}

        maid:GiveTask(function()
            table.clear(seen)
        end)
        maid:GiveTask(RunService.Heartbeat:Connect(function()
            local v12 = getTargetPosition()

            v12 += (v12 - self.obj.PrimaryPart.Position).Unit * 3
            v11 += (v12 - v11) * 0.1

            local TransformedWorldCFramePosition = self.allArmBoneData[#self.allArmBoneData].bone.TransformedWorldCFrame.Position
            local v13 = v11 - TransformedWorldCFramePosition
            local raycastParams = RaycastParams.new()

            raycastParams.FilterDescendantsInstances = { self.obj }

            local hit = Raycast.collidable(TransformedWorldCFramePosition, v13.Unit, v13.Magnitude, raycastParams)
            local Position2 = if hit then hit.Position else TransformedWorldCFramePosition + v13
            local distance = (Position2 - TransformedWorldCFramePosition).Magnitude

            Part.Size = Vector3.new(0.2, 0.2, distance)
            Part.CFrame = CFrame.lookAt(Vector3.new(), Position2 - TransformedWorldCFramePosition) * CFrame.new(0, 0, -distance * 0.5) + TransformedWorldCFramePosition

            if (Players.LocalPlayer.Character.PrimaryPart.Position - Position2).Magnitude <= 3
                and not seen[Players.LocalPlayer] then
                self.obj:FindFirstChild(BossNPCConsts.DAMAGE_SELF_REMOTE_NAME):FireServer(40)
                Audio.ObjectLocal(Players.LocalPlayer.Character.PrimaryPart, 11793588652, {
                    Volume = 1
                })
                seen[Players.LocalPlayer] = true
            end
        end))
    end))

    return maid
end

function BossNPCBinder.PlayMansionLasers(self)
    local maid = Maid.new()
    local track = self.humanoid:WaitForChild("Animator"):LoadAnimation(self.obj:WaitForChild("ActionAnimationsFolder"):WaitForChild("WaveRightAnimation"))

    maid:GiveTask(task.delay(BossNPCConsts.WALK_TO_DEST_DURATION, function()
        Audio.ObjectLocal(self.obj.PrimaryPart, 11793818720, {
            Volume = 0.5
        })
        track:Play()
        maid:GiveTask(function()
            track:Stop()
            track:Destroy()
        end)
    end))

    return maid
end

function BossNPCBinder.PlayMansionCameras(self)
    local maid = Maid.new()
    local track = self.humanoid:WaitForChild("Animator"):LoadAnimation(self.obj:WaitForChild("ActionAnimationsFolder"):WaitForChild("WaveLeftAnimation"))

    maid:GiveTask(task.delay(BossNPCConsts.WALK_TO_DEST_DURATION, function()
        Audio.ObjectLocal(self.obj.PrimaryPart, 11793818720, {
            Volume = 0.5
        })
        track:Play()
        maid:GiveTask(function()
            track:Stop()
            track:Destroy()
        end)
    end))

    return maid
end

function BossNPCBinder.PlayCallInGuards(self)
    local maid = Maid.new()
    local track = self.humanoid:WaitForChild("Animator"):LoadAnimation(self.obj:WaitForChild("ActionAnimationsFolder"):WaitForChild("WaveLeftAnimation"))

    track:Play()
    Audio.ObjectLocal(self.obj.PrimaryPart, 11793818440, {
        Volume = 0.5
    })
    maid:GiveTask(function()
        track:Stop()
        track:Destroy()
    end)

    return maid
end

function BossNPCBinder.PlayAuraBlast(self)
    mansionRobberyStore:dispatch({
        type = "setDialogueText",
        text = "VP: Alright this has been going on too long. Enough is ENOUGH!"
    })
    task.delay(4, function()
        mansionRobberyStore:dispatch({
            type = "setDialogueText",
            text = ""
        })
    end)

    local maid = Maid.new()

    self.maid.auraMaid = maid

    local Part = Instance.new("Part")

    Part.Shape = Enum.PartType.Ball
    Part.Position = self.obj.PrimaryPart.Position
    Part.Name = "AuraPart"
    Part.Color = Color3.fromRGB(85, 0, 170)
    Part.Material = Enum.Material.Neon
    Part.Transparency = 0.3
    Part.CanCollide = false
    Part.Anchored = true
    Part.Size = Vector3.new(0, 0, 0)
    Part.Parent = self.obj
    maid:GiveTask(Part)

    local ServerTimeNow = workspace:GetServerTimeNow()
    local v14 = false

    local function isPlayerInAura()
        local Character = Players.LocalPlayer.Character

        if not Character then
            return
        end

        return (Character.PrimaryPart.Position - Part.Position).Magnitude <= Part.Size.X / 2
    end

    maid:GiveTask((shakeCamAt(self.obj.PrimaryPart.Position, {
        Sustain = true,
        Amplitude = 0.1
    })))
    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local alpha = (workspace:GetServerTimeNow() - ServerTimeNow) / BossNPCConsts.AURA_BLAST_DURATION

        if alpha > 1 then
            maid:Destroy()
        else
            local v15 = alpha * BossNPCConsts.AURA_BLAST_MAX_SIZE

            Part.Size = Vector3.new(v15, v15, v15)

            if not v14 then
                local Character = Players.LocalPlayer.Character

                if if not Character then nil else (Character.PrimaryPart.Position - Part.Position).Magnitude <= Part.Size.X / 2 then
                    Falling.StartRagdolling(2)
                    v14 = true
                end
            end
        end
    end))

    return maid
end

return ManifestBinder.new(BossNPCConsts.TAG_NAME, {
    humanoid = "Humanoid"
}, BossNPCBinder)
