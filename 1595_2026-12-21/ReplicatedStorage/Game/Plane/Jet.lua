local CurrentCamera = workspace.CurrentCamera
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseUserControlledPlane = require(ReplicatedStorage.Game.Plane.BaseUserControlledPlane)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local Audio = require(ReplicatedStorage.Std.Audio)
local PartUtils = require(ReplicatedStorage.Std.PartUtils)
local String = require(ReplicatedStorage.Std.String)
local Interval = require(ReplicatedStorage.Std.Interval)
require(ReplicatedStorage.Game.Missile)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local Raycast = require(ReplicatedStorage.Std.Raycast)
require(ReplicatedStorage.Module.Time)
local UserInputService = game:GetService("UserInputService")
local RunUtils = require(ReplicatedStorage.App.RunUtils)
local SeekingMissileBinder = require(ReplicatedStorage.SeekingMissile.SeekingMissileBinder)
local NetObjPoolBinder = require(ReplicatedStorage.NetObjPool.NetObjPoolBinder)
local JetConsts = require(ReplicatedStorage.Game.Plane.JetConsts)
local Event, em
local random = Random.new()

local function RandomVector(p1)
    return (Vector3.new(
        p1 * (random:NextNumber() * 2 - 1),
        p1 * (random:NextNumber() * 2 - 1),
        p1 * (random:NextNumber() * 2 - 1)
    ))
end

local Jet = {}

Jet.__ClassName = "Jet"
Jet.__index = Jet

function Jet:Init()
    local Event2 = self.Event
    local em2 = self.em

    Event = Event2
    em = em2
end

function Jet.new(meta)
    local self = setmetatable({}, Jet)

    self.Meta = meta
    self.Model = meta.Model

    local t1 = {
        SUSPENSION_HEIGHT_FRONT = 6.5,
        SUSPENSION_HEIGHT_BACK = 5.5,
        HEIGHT_MAX = 2100,
        MAX_THRUST = 1400
    }

    self.Plane = BaseUserControlledPlane.new(meta, t1)
    self.Maid = self.Plane.Maid
    self:SetupSeats()
    self.Seats = self.Plane.Seats

    function self.Plane.OnTakeoff()
        Audio.ObjectLocal(self.Plane.PlaneGui, 3378079535)
    end

    self.MotorAileronRight = meta.MotorAileronRight
    self.MotorAileronLeft = meta.MotorAileronLeft
    self.MotorAileronTailLeft = meta.MotorAileronTailLeft
    self.MotorAileronTailRight = meta.MotorAileronTailRight
    self.Plane.WheelsConf = meta.WheelsConf
    self.MissilesConf = meta.MissilesConf
    self.MissilesConf.Idx = 1
    self.MissilesConf.LastFire = 0
    self.MissilesConf.Count = 0

    return self
end

function Jet:SetupSeats()
    table.insert(self.Plane.Seats, {
        Occupied = false,
        Part = assert(self.Model.Passenger)
    })
end

local function ClampUnitVectorCone(cframe, localVector, p4)
    localVector = cframe:VectorToObjectSpace(localVector)

    local angle = math.acos(localVector.Z)
    local angle2 = math.atan2(localVector.Y, localVector.X)
    local clampedAngle = math.clamp(angle, 3.141592653589793 - p4, 3.141592653589793 + p4)

    return cframe:VectorToWorldSpace((Vector3.new(
        math.sin(clampedAngle) * math.cos(angle2),
        math.sin(clampedAngle) * math.sin(angle2),
        (math.cos(clampedAngle))
    )))
end

local function CanLaunchMissile(meta, _)
    local now = os.clock()
    local MissilesConf = meta.MissilesConf

    if now - MissilesConf.LastFire < 2 or MissilesConf.Count <= 0 then
        return false
    end

    return true
end

local function GetTargetPart(meta)
    local Model = meta.Model
    local PrimaryPartPosition = Model.PrimaryPart.Position
    local LookVector = Model.PrimaryPart.CFrame.LookVector
    local Tagged = CollectionService:GetTagged(JetConsts.SEEKING_LOCK_TAG_NAME)
    local n1 = 0.9238795325112867
    local targetPart

    for _, v1 in Tagged do
        if not v1:IsDescendantOf(Model) then
            local v2 = v1.Position - PrimaryPartPosition

            if v2.Magnitude < 768 then
                local dot = v2.Unit:Dot(LookVector)

                if n1 <= dot then
                    n1 = dot
                    targetPart = v1
                end
            end
        end
    end

    return targetPart
end

local function attemptSetSightColor(meta, imageColor3)
    local PlaneGui = meta.Plane.PlaneGui
    local now = os.clock()

    if not meta.lastSightsColorChange then
        meta.lastSightsColorChange = 0
    end

    if now - meta.lastSightsColorChange < 0.1 or PlaneGui.Sights.ImageColor3 == imageColor3 then
        return
    end

    meta.lastSightsColorChange = now
    PlaneGui.Sights.ImageColor3 = imageColor3
end

local function AttemptLaunchLocalMissile(meta, player)
    local v3 = os.clock()
    local MissilesConf = meta.MissilesConf

    if v3 - MissilesConf.LastFire < 2 or MissilesConf.Count <= 0 then
        return
    end

    local v4 = os.clock()
    local MissilesConf2 = meta.MissilesConf

    MissilesConf2.LastFire = os.clock()

    local Idx = MissilesConf2.Idx
    local part = MissilesConf2.Parts[Idx]
    local Position
    local targetPart = if meta.targetPart and v4 - meta.targetPartFoundAt >= JetConsts.SEEKING_LOCK_MIN_DURATION then meta.targetPart else nil

    if not targetPart then
        local raycastParams = RaycastParams.new()

        raycastParams.FilterDescendantsInstances = { meta.Model, LocalPlayer.Character }

        local hit = Raycast.collidable(part.Position, part.CFrame.LookVector, 999, raycastParams)

        if hit then
            Position = hit.Position
        end
    end

    if not targetPart and not Position then
        Position = part.Position + part.CFrame.LookVector * 4096
    end

    MissilesConf2.Idx = Idx % MissilesConf2.NumParts + 1
    task.delay(2, PartUtils.setPropertyWithRollback(part, "Transparency", 1))

    local obj = NetObjPoolBinder:Get(meta.Model:FindFirstChild("JetDriverMissilePool")):Get().obj

    obj.Anchored = false
    obj.CFrame = part.CFrame
    obj.Velocity = part.Velocity
    SeekingMissileBinder:Promise(obj):andThen(function(p6)
        table.insert(p6.ignoreList, meta.Model)

        if targetPart then
            p6:SetTargetPart(targetPart)
        else
            p6:SetTargetPos(Position)
        end
    end)
    MissilesConf2.Count -= 1
    player.CameraSpring:Accelerate(Vector3.new(
        10 * (random:NextNumber() * 2 - 1),
        10 * (random:NextNumber() * 2 - 1),
        10 * (random:NextNumber() * 2 - 1)
    ) + Vector3.new(0, 0, -50))

    local imageColor3 = Color3.new(0, 1, 0)
    local PlaneGui = meta.Plane.PlaneGui
    local lastSightsColorChange = os.clock()

    if not meta.lastSightsColorChange then
        meta.lastSightsColorChange = 0
    end

    if not (lastSightsColorChange - meta.lastSightsColorChange < 0.1) and PlaneGui.Sights.ImageColor3 ~= imageColor3 then
        meta.lastSightsColorChange = lastSightsColorChange
        PlaneGui.Sights.ImageColor3 = imageColor3
    end

    -- decoded: "lxh3gk2p"
    Event:FireServer("l" .. ("bkg3hxj4pc"):sub(2, 6):reverse():reverse():reverse() .. "" .. "2p", obj)
end

local function MountLocalPlayer(self, _, localPlayer)
    if not localPlayer.Driver then
        return
    end

    local function HeartbeatAilerons(_)
        local Joystickx = self.Plane.Joystickx
        local Joysticky = self.Plane.Joysticky
        local InputYaw = self.Plane.InputYaw
        local v7 = (Joystickx * Joystickx + Joysticky * Joysticky) ^ 0.5
        local v8 = v7 > 1 and Joystickx / v7 or Joystickx
        local v9 = v7 > 1 and Joysticky / v7 or Joysticky

        self.MotorAileronRight.C0 = CFrame.new(0, 0, 1.5) * CFrame.Angles(0.3 * (v9 + v8), 0, 0)
        self.MotorAileronLeft.C0 = CFrame.new(0, 0, 1.5) * CFrame.Angles(0.3 * (v9 - v8), 0, 0)
        self.MotorAileronTailRight.C0 = CFrame.new(0, 0, 1.5) * CFrame.Angles(0, -0.5 * v8 + 0.3 * InputYaw, 0)
        self.MotorAileronTailLeft.C0 = CFrame.new(0, 0, 1.5) * CFrame.Angles(0, -0.5 * v8 + 0.3 * InputYaw, 0)
    end

    local function Heartbeat(dt)
        HeartbeatAilerons(dt)
    end

    localPlayer.Maid:GiveTask(RunService.Heartbeat:Connect(Heartbeat))

    local PlaneGui = self.Plane.PlaneGui

    PlaneGui.Sights.Size = UDim2.new(0.08, 0, 0.08, 0)
    localPlayer.Maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
        local TargetPart = if self.Plane.IsFlying then GetTargetPart(self) else nil

        if TargetPart ~= self.targetPart then
            self.targetPart = TargetPart

            if TargetPart ~= nil then
                self.targetPartFoundAt = os.clock()
            end
        end
    end))

    local v5 = true
    local n2 = 0
    local v6 = false

    localPlayer.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = os.clock()
        local targetPart = self.targetPart
        local Position = if targetPart then targetPart.Position else nil

        if Position then
            local screenPoint = CurrentCamera:WorldToScreenPoint(Position)

            PlaneGui.Sights.Position = UDim2.new(0, screenPoint.X, 0, screenPoint.Y)

            local elapsed = now - self.targetPartFoundAt
            local SEEKING_LOCK_MIN_DURATION = JetConsts.SEEKING_LOCK_MIN_DURATION
            local v10 = math.cos(28.274333882308138 * math.sqrt(1 - math.min(elapsed / SEEKING_LOCK_MIN_DURATION, 1))) * 0.5 + 0.5

            PlaneGui.Sights.ImageTransparency = 1 - v10

            local v11 = n2 < v10

            if v11 ~= v5 then
                v5 = v11

                if v11 then
                    Audio.ObjectLocal(PlaneGui, 6602021732, {
                        Volume = 0.05,
                        Pitch = 1
                    })
                end
            end

            n2 = v10

            if SEEKING_LOCK_MIN_DURATION <= elapsed then
                if not v6 then
                    Audio.ObjectLocal(PlaneGui, 6602021732, {
                        Volume = 0.1,
                        Pitch = 1.2
                    })
                end

                v6 = true

                local imageColor3 = Color3.new(1, 0, 0)
                local PlaneGui2 = self.Plane.PlaneGui
                local lastSightsColorChange = os.clock()

                if not self.lastSightsColorChange then
                    self.lastSightsColorChange = 0
                end

                if not (lastSightsColorChange - self.lastSightsColorChange < 0.1)
                    and PlaneGui2.Sights.ImageColor3 ~= imageColor3 then
                    self.lastSightsColorChange = lastSightsColorChange
                    PlaneGui2.Sights.ImageColor3 = imageColor3
                end
            else
                v6 = false

                local imageColor3 = Color3.new(1, 1, 1)
                local PlaneGui2 = self.Plane.PlaneGui
                local lastSightsColorChange = os.clock()

                if not self.lastSightsColorChange then
                    self.lastSightsColorChange = 0
                end

                if not (lastSightsColorChange - self.lastSightsColorChange < 0.1)
                    and PlaneGui2.Sights.ImageColor3 ~= imageColor3 then
                    self.lastSightsColorChange = lastSightsColorChange
                    PlaneGui2.Sights.ImageColor3 = imageColor3
                end
            end
        end

        PlaneGui.Sights.Visible = Position ~= nil
    end))

    local opened = false

    local function OpenMissileBuy()
        local Count = self.MissilesConf.Count
        local v12 = math.max(0, JetConsts.MISSILE_COUNT_MAX - Count)

        if v12 == 0 or opened then
            return
        end

        opened = true
        self.Plane:SetControlsEnabled(false)

        local v13 = v12 * JetConsts.MISSILE_COST_PER
        local confirmation = Confirmation.new(("Buy %d heat seeking missiles for $%s?"):format(v12, String.comma(v13)))

        confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
            -- decoded: "tdifgtif"
            Event:FireServer("t" .. ("nzdh2s1"):sub(3, 3):reverse():reverse():reverse() .. "" .. "" .. ("z1itgfir"):sub(3, 7):reverse() .. "" .. "f")
        end))
        confirmation.Maid:GiveTask(function()
            opened = false
            self.Plane:SetControlsEnabled(true)
        end)
    end

    PlaneGui.Missiles.Visible = true
    localPlayer.Maid:GiveTask(ActionButtonService.add({
        name = "specialAction",
        priority = 500,
        image = "rbxassetid://4939737424",
        keyCodes = { Enum.KeyCode.G },
        onPressed = function()
            OpenMissileBuy()
        end
    }))

    local function attemptLaunchLocalMissile()
        if RunUtils.isTradeWorld() then
            return false
        end

        if self.MissilesConf.Count <= 0 then
            OpenMissileBuy()

            return false
        end

        AttemptLaunchLocalMissile(self, localPlayer)
    end

    local function InputBegan(input, gameProcessed)
        if gameProcessed then
            return false
        end

        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            if RunUtils.isTradeWorld() then
                return
            end

            if self.MissilesConf.Count <= 0 then
                OpenMissileBuy()
            else
                AttemptLaunchLocalMissile(self, localPlayer)
            end
        end
    end

    localPlayer.Maid:GiveTask(UserInputService.InputBegan:Connect(InputBegan))
    localPlayer.Maid:GiveTask(ActionButtonService.add({
        name = "missile",
        priority = 500,
        noSink = true,
        image = "rbxassetid://4939736393",
        keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonX },
        onPressed = function()
            if RunUtils.isTradeWorld() then
                return
            end

            if self.MissilesConf.Count <= 0 then
                OpenMissileBuy()
            else
                AttemptLaunchLocalMissile(self, localPlayer)
            end
        end
    }))
end

local function MountThirdPlayer(self, _, thirdPlayer)
    local sound = Audio.ObjectLocal(self.Model.PrimaryPart, 9553468279, {
        Looped = true,
        Volume = 0,
        Pitch = 1,
        RollOffMinDistance = 86,
        RollOffMaxDistance = 896
    })

    thirdPlayer.Maid:GiveTask(sound)
    thirdPlayer.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local dot = self.Model.PrimaryPart.Velocity:Dot(self.Model.PrimaryPart.CFrame.LookVector)
        local v14 = math.clamp(dot / 300, 0, 1)
        local v15 = math.clamp(dot / 300, 0, 1)

        sound.Volume = v14 * 0.4
        sound.PlaybackSpeed = v15 * 0.35 + 0.65
    end))
end

function Jet:MountPlayer(player, p13)
    self.Plane:MountPlayer(player, p13)

    if player == LocalPlayer then
        MountLocalPlayer(self, player, p13)
    else
        MountThirdPlayer(self, player, p13)
    end
end

local function UnmountLocalPlayer(meta, p14)
    local PlaneGui = meta.Plane.PlaneGui

    if p14.Driver then
        PlaneGui.Missiles.Visible = false
    end
end

function Jet:UnmountSeat(seat)
    if seat.Player == LocalPlayer then
        local PlaneGui = self.Plane.PlaneGui

        if seat.Driver then
            PlaneGui.Missiles.Visible = false
        end
    end

    return self.Plane:UnmountSeat(seat)
end

function Jet:UpdateMissileUI(count, p17)
    assert(count)
    self.MissilesConf.Count = count
    self.Plane.PlaneGui:FindFirstChild("Missiles").Body.Current.Count.Text = ("%d/%d"):format(count, p17)
end

function Jet:Destroy()
    self.Plane:Destroy()
end

return Jet
