local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local DealerGlassShatter = require(ReplicatedStorage.DealershipRobbery.DealerGlassShatter)
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipRobberyUtils = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyUtils)
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local DestructibleConsts = require(ReplicatedStorage.Game.Destructible.DestructibleConsts)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local CircleAction = UI.CircleAction
local GLASS_STATE = DealershipRobberyConsts.GLASS_STATE
local LocalPlayer = Players.LocalPlayer
local DealerGlassClient = {}

DealerGlassClient.__index = DealerGlassClient

function DealerGlassClient.new(obj)
    local self = setmetatable({}, DealerGlassClient)

    self.obj = obj
    self._maid = Maid.new()
    self._maid:GiveTask(RxInstanceUtils.observeOneChildNamed(obj, DealershipRobberyConsts.GLASS_NAME, function(glass, maid)
        self:_setupGlass(glass, maid)
    end))

    return self
end

function DealerGlassClient._isLocalCriminal(self)
    return PlayerUtils.getTeamId(LocalPlayer) == Settings.EnumTeam.Criminal
end

function DealerGlassClient:_setupGlass(glass, maid)
    local frame, size = DealershipRobberyUtils.getGlassFrame(self.obj, glass)
    local glassHoleCenter = DealershipRobberyUtils.getGlassHoleCenter(glass, frame)

    self._glass = glass
    self._frame = frame
    self._size = size
    self._holeCenter = glassHoleCenter
    self._predictingCrash = false
    self:_updateLook(glass)
    self:_setupCutPrompt(glass, maid)
    self:_setupStateVisuals(glass, maid)
    self:_setupCrashDetection(glass, maid)
end

function DealerGlassClient:_updateLook(part)
    local Transparency = part.Transparency

    if Transparency >= 1 then
        Transparency = if self._look then self._look.Transparency else 0.6
    end

    if part.Transparency < 1 then
        self._solidCanCollide = part.CanCollide
    elseif self._solidCanCollide == nil then
        self._solidCanCollide = true
    end

    self._look = {
        Color = part.Color,
        Material = part.Material,
        MaterialVariant = part.MaterialVariant,
        Transparency = Transparency,
        Reflectance = part.Reflectance
    }
end

function DealerGlassClient._setupCutPrompt(self: table, validRoot, maid)
    local Prompt = validRoot:FindFirstChild("Prompt")

    if not Prompt then
        warn("[DealershipRobbery] DealerGlass is missing its Prompt attachment")

        return
    end

    local function action(_, p6)
        if p6 then
            local glassCutRemote = self.obj:FindFirstChild(DealershipRobberyConsts.GLASS_CUT_REMOTE_NAME)

            if glassCutRemote then
                glassCutRemote:FireServer()
            end

            return true
        end
    end

    local function preUpdateFun(p7)
        p7.Enabled = RobberyUtils.getStatus(self.obj) == RobberyConsts.ENUM_STATUS.OPENED
            and DealershipRobberyUtils.getGlassState(self.obj) == GLASS_STATE.Intact
            and self:_isLocalCriminal()
    end

    local t1 = {
        Name = "Cut Glass",
        NoRay = true,
        Timed = false,
        PreUpdatePeriod = 0.25,
        Attachment = Prompt,
        ValidRoot = validRoot,
        Dist = DealershipRobberyConsts.GLASS_CUT_PROMPT_DIST,
        Callback = action,
        PreUpdateFun = preUpdateFun
    }

    CircleAction.Add(t1, validRoot)
    maid:GiveTask(function()
        CircleAction.Remove(validRoot)
    end)
end

function DealerGlassClient:_setupStateVisuals(glass, maid)
    local glassState = DealershipRobberyUtils.getGlassState(self.obj)

    local function handleState()
        local glassState2 = DealershipRobberyUtils.getGlassState(self.obj)
        local v1 = glassState

        glassState = glassState2

        if glassState2 == GLASS_STATE.Cutting then
            self:_runLaser(maid)
        elseif glassState2 == GLASS_STATE.Cut then
            maid.laser = nil

            if v1 == GLASS_STATE.Cutting then
                self:_playCrack()
            end
        elseif glassState2 == GLASS_STATE.Shattered then
            maid.laser = nil

            if self._predictingCrash then
                self._predictingCrash = false
                maid.crashPrediction = nil
            elseif v1 ~= GLASS_STATE.Shattered then
                local v2 = self.obj:GetAttribute(DealershipRobberyConsts.GLASS_SHATTER_ORIGIN_ATTR_NAME)
                    or glass.Position
                local v3 = self.obj:GetAttribute(DealershipRobberyConsts.GLASS_SHATTER_VELOCITY_ATTR_NAME)
                    or Vector3.new(0, 0, 0)

                self:_shatter(v2, v3, v1 == GLASS_STATE.Cut)
            end
        else
            maid.laser = nil
            self:_updateLook(glass)
        end
    end

    maid:GiveTask(DealershipRobberyUtils.getGlassStateChangedSignal(self.obj):Connect(handleState))

    if glassState == GLASS_STATE.Cutting then
        self:_runLaser(maid)
    end
end

function DealerGlassClient:_shatter(p10: vector, p11: vector, p12: boolean)
    DealerGlassShatter.shatter(self._look, self._frame, self._size, p10, p11, {
        holeCenter = if p12 then self._holeCenter else nil,
        holeRadius = DealershipRobberyConsts.GLASS_HOLE_DIAMETER / 2
    })
end

function DealerGlassClient:_runLaser(p14)
    local maid = Maid.new()

    p14.laser = maid

    local _frame = self._frame
    local _size = self._size
    local _holeCenter = self._holeCenter
    local v4 = self.obj:GetAttribute(DealershipRobberyConsts.GLASS_CUT_STARTED_AT_ATTR_NAME)
        or workspace:GetServerTimeNow()
    local GLASS_CUT_DURATION = DealershipRobberyConsts.GLASS_CUT_DURATION
    local v5 = DealershipRobberyConsts.GLASS_HOLE_DIAMETER / 2
    local v6 = _frame.ZVector * (_size.Z / 2 + 0.05)
    local Part = Instance.new("Part")

    Part.Name = "DealerGlassLaser"
    Part.Shape = Enum.PartType.Ball
    Part.Size = Vector3.new(0.35, 0.35, 0.35)
    Part.Color = Color3.fromRGB(255, 40, 40)
    Part.Material = Enum.Material.Neon
    Part.Anchored = true
    Part.CanCollide = false
    Part.CanQuery = false
    Part.CanTouch = false
    Part.CastShadow = false

    local Attachment = Instance.new("Attachment")

    Attachment.Position = Vector3.new(0, 0.08, 0)
    Attachment.Parent = Part

    local Attachment2 = Instance.new("Attachment")

    Attachment2.Position = Vector3.new(0, -0.08, 0)
    Attachment2.Parent = Part

    local Trail = Instance.new("Trail")

    Trail.Attachment0 = Attachment
    Trail.Attachment1 = Attachment2
    Trail.Color = ColorSequence.new(Color3.fromRGB(255, 120, 60))
    Trail.LightEmission = 1
    Trail.FaceCamera = true
    Trail.Lifetime = GLASS_CUT_DURATION + DealershipRobberyConsts.GLASS_CRACK_PAUSE
    Trail.MinLength = 0
    Trail.Transparency = NumberSequence.new(0, 0.3)
    Trail.Parent = Part

    local PointLight = Instance.new("PointLight")

    PointLight.Color = Part.Color
    PointLight.Range = 6
    PointLight.Brightness = 3
    PointLight.Parent = Part

    local function positionAt(p15: number)
        local v9 = 1.5184364492350666 + p15 * 6.335545184739416

        return _holeCenter + _frame.XVector * math.cos(v9) * v5 + _frame.YVector * math.sin(v9) * v5 + v6
    end

    local function getAlpha()
        return (workspace:GetServerTimeNow() - v4) / GLASS_CUT_DURATION
    end

    if (workspace:GetServerTimeNow() - v4) / GLASS_CUT_DURATION >= 1 then
        Part:Destroy()

        return
    end

    local v7 = 1.5184364492350666 + math.max((workspace:GetServerTimeNow() - v4) / GLASS_CUT_DURATION, 0) * 6.335545184739416

    Part.Position = _holeCenter + _frame.XVector * math.cos(v7) * v5 + _frame.YVector * math.sin(v7) * v5 + v6
    Part.Parent = workspace
    maid:GiveTask(Part)

    local sound = Audio.ObjectLocal(Part, DealershipRobberyConsts.GLASS_CUT_SOUND, {
        Volume = 0.5,
        EmitterSize = 5,
        Looped = true
    })

    if sound then
        maid:GiveTask(sound)
    end

    local v8 = false

    maid:GiveTask(RunService.RenderStepped:Connect(function()
        local alpha = (workspace:GetServerTimeNow() - v4) / GLASS_CUT_DURATION

        if alpha >= 1 then
            if v8 then
                return
            end

            v8 = true
            Part.Position = _holeCenter + _frame.XVector * 3.061616997868383e-16 * v5 + _frame.YVector * 1 * v5 + v6
            Part.Transparency = 1
            PointLight.Enabled = false

            if sound then
                sound:Stop()
            end
        else
            local v10 = 1.5184364492350666 + math.max(alpha, 0) * 6.335545184739416

            Part.Position = _holeCenter + _frame.XVector * math.cos(v10) * v5 + _frame.YVector * math.sin(v10) * v5 + v6
        end
    end))
end

function DealerGlassClient:_playCrack()
    local _frame = self._frame
    local _size = self._size
    local v11 = DealershipRobberyConsts.GLASS_HOLE_DIAMETER * 0.98
    local Part = Instance.new("Part")

    Part.Name = "DealerGlassDisc"
    Part.Shape = Enum.PartType.Cylinder
    Part.Size = Vector3.new(_size.Z, v11, v11)
    Part.CFrame = CFrame.fromMatrix(self._holeCenter, _frame.ZVector, _frame.YVector)

    local _look = self._look

    Part.Color = _look.Color
    Part.Material = _look.Material
    Part.MaterialVariant = _look.MaterialVariant
    Part.Transparency = _look.Transparency
    Part.CanTouch = false
    Part.CanQuery = false
    Part.CastShadow = false
    Part.CollisionGroup = DestructibleConsts.DESTRUCTIBLE_COLLISION_GROUP_NAME
    Part.Anchored = false
    Part.Parent = workspace
    Part.AssemblyLinearVelocity = -_frame.ZVector * 20
    Part.AssemblyAngularVelocity = _frame.XVector * 4
    Debris:AddItem(Part, 10)
    Audio.WorldPositionLocal(self._holeCenter, DealershipRobberyConsts.GLASS_CRACK_SOUND, {
        Volume = 0.6
    })
end

local function getReachAlong(part, p17: vector)
    local CFrame = part.CFrame
    local v12 = part.Size / 2

    return math.abs((CFrame.RightVector:Dot(p17))) * v12.X + math.abs((CFrame.UpVector:Dot(p17))) * v12.Y + math.abs((CFrame.LookVector:Dot(p17))) * v12.Z
end

function DealerGlassClient:_setupCrashDetection(glass, maid)
    local _frame = self._frame
    local _size = self._size
    local v13 = -_frame.ZVector

    self._crashArmed = false
    maid:GiveTask(function()
        self:_disarmCrash()
    end)
    maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        if self._predictingCrash then
            return
        end

        local part, model = self:_getCrashCandidate()

        if not part then
            self:_disarmCrash()

            return
        end

        local dot = part.AssemblyLinearVelocity:Dot(v13)

        if dot < DealershipRobberyConsts.CRASH_MIN_SPEED * (if self._crashArmed then DealershipRobberyConsts.CRASH_DISARM_SPEED_SCALE else 1) then
            self:_disarmCrash()

            return
        end

        local localPoint = _frame:PointToObjectSpace(part.Position)
        local reachAlong = getReachAlong(part, _frame.ZVector)
        local v14 = math.abs(localPoint.X) <= _size.X / 2 + getReachAlong(part, _frame.XVector)
            and math.abs(localPoint.Y) <= _size.Y / 2 + getReachAlong(part, _frame.YVector)
        local v15 = localPoint.Z + reachAlong < -_size.Z / 2
        local v16 = localPoint.Z - reachAlong - _size.Z / 2
        local v17 = dot * DealershipRobberyConsts.CRASH_ARM_TIME + DealershipRobberyConsts.CRASH_ARM_MARGIN

        if not v14 or v15 or v17 < v16 then
            self:_disarmCrash()
        else
            self:_armCrash()

            if v16 <= dot * dt * 0.5 then
                self:_predictCrash(glass, maid, part, model)
            end
        end
    end))
end

function DealerGlassClient:_getCrashCandidate()
    local status = RobberyUtils.getStatus(self.obj)

    if status ~= RobberyConsts.ENUM_STATUS.OPENED and status ~= RobberyConsts.ENUM_STATUS.STARTED then
        return nil
    end

    local glassState = DealershipRobberyUtils.getGlassState(self.obj)

    if glassState == nil or glassState == GLASS_STATE.Shattered then
        return nil
    end

    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if not LocalVehiclePacket
        or LocalVehiclePacket.Passenger
        or not DealershipRobberyConsts.CRASH_VEHICLE_TYPES[LocalVehiclePacket.Type] then
        return nil
    end

    local Model = LocalVehiclePacket.Model
    local v18 = Model and (Model:FindFirstChild("BoundingBox") or Model.PrimaryPart)

    if not v18
        or (v18.Position - self._frame.Position).Magnitude > DealershipRobberyConsts.CRASH_DETECT_RANGE
        or not self:_isLocalCriminal() then
        return nil
    end

    return v18, Model
end

function DealerGlassClient:_getHoleUnion()
    return self.obj:FindFirstChild(DealershipRobberyConsts.GLASS_HOLE_UNION_NAME)
end

function DealerGlassClient:_armCrash()
    self._crashArmed = true
    self._glass.CanCollide = false

    local holeUnion = self:_getHoleUnion()

    if holeUnion then
        holeUnion.CanCollide = false
    end
end

function DealerGlassClient:_disarmCrash()
    if not self._crashArmed then
        return
    end

    self._crashArmed = false
    self:_restoreLocalGlass()
end

function DealerGlassClient:_restoreLocalGlass()
    local glassState = DealershipRobberyUtils.getGlassState(self.obj)

    if glassState == GLASS_STATE.Shattered then
        return
    end

    local v19 = glassState == GLASS_STATE.Intact or glassState == GLASS_STATE.Cutting

    self._glass.CanCollide = v19 and self._solidCanCollide
    self._glass.Transparency = if v19 then self._look.Transparency else 1

    local holeUnion = self:_getHoleUnion()

    if holeUnion then
        holeUnion.CanCollide = self._solidCanCollide
        holeUnion.Transparency = self._look.Transparency
    end
end

function DealerGlassClient:_predictCrash(glass, maid, part, model)
    self._predictingCrash = true
    self._crashArmed = false

    local _ = { glass, self:_getHoleUnion() }

    for _, v21 in {} do
        v21.Transparency = 1
        v21.CanCollide = false
    end

    maid.laser = nil

    local v20 = self:_wreckLocalVehicle(model)

    self:_shatter(
        DealershipRobberyUtils.getGlassContactPoint(self._frame, self._size, part.Position),
        part.AssemblyLinearVelocity * DealershipRobberyConsts.GLASS_SHATTER_VELOCITY_SCALE,
        DealershipRobberyUtils.getGlassState(self.obj) == GLASS_STATE.Cut
    )

    local glassCrashRemote = self.obj:FindFirstChild(DealershipRobberyConsts.GLASS_CRASH_REMOTE_NAME)

    if glassCrashRemote then
        glassCrashRemote:FireServer()
    end

    maid.crashPrediction = task.delay(DealershipRobberyConsts.CRASH_PREDICTION_TIMEOUT, function()
        self._predictingCrash = false

        if DealershipRobberyUtils.getGlassState(self.obj) == GLASS_STATE.Shattered then
            return
        end

        v20()
        self:_restoreLocalGlass()

        if DealershipRobberyUtils.getGlassState(self.obj) == GLASS_STATE.Cutting then
            self:_runLaser(maid)
        end
    end)

    local CurrentCamera = workspace.CurrentCamera
    local CFrame = CurrentCamera.CFrame
    local camShaker = CamShaker.new(Enum.RenderPriority.Camera.Value + 2, function(p25)
        CFrame = CurrentCamera.CFrame
        CurrentCamera.CFrame *= p25
    end)
    local connection = RunService.Heartbeat:Connect(function()
        CurrentCamera.CFrame = CFrame
    end)

    camShaker:Start()
    camShaker:Shake(CamShaker.Presets.Explosion)
    Promise.delay(2):andThenCall(function()
        camShaker:Stop()
        connection:Disconnect()
    end)
end

function DealerGlassClient._wreckLocalVehicle(self: table, model)
    local LocalVehiclePacket = VehicleUtils.GetLocalVehiclePacket()

    if LocalVehiclePacket and LocalVehiclePacket.Model == model and LocalVehiclePacket.Type == "Heli" then
        if LocalVehiclePacket.IsFalling or not LocalVehiclePacket.Velocity then
            return function()
            end
        end

        local ServerTimeNow = workspace:GetServerTimeNow()

        LocalVehiclePacket.FellAt = ServerTimeNow
        LocalVehiclePacket.IsFalling = true
        LocalVehiclePacket.Velocity.MaxForce = Vector3.new(100000000, 0, 100000000)

        return function()
            if LocalVehiclePacket.FellAt == ServerTimeNow then
                LocalVehiclePacket.IsFalling = nil
                LocalVehiclePacket.FellAt = nil
                LocalVehiclePacket.Velocity.MaxForce = Vector3.new(100000000, 100000000, 100000000)
            end
        end
    end

    if not (LocalVehiclePacket and LocalVehiclePacket.Model == model
        and DealershipRobberyConsts.CRASH_PLANE_MAKES[LocalVehiclePacket.Make]) then
        local VehicleTiresLastPop = model:GetAttribute("VehicleTiresLastPop")
        local ServerTimeNow2 = workspace:GetServerTimeNow()

        model:SetAttribute("VehicleTiresLastPop", ServerTimeNow2)

        return function()
            if model.Parent and model:GetAttribute("VehicleTiresLastPop") == ServerTimeNow2 then
                model:SetAttribute("VehicleTiresLastPop", VehicleTiresLastPop)
            end
        end
    end

    local tireHealth = VehicleUtils.getTireHealth(model)

    if tireHealth == nil or tireHealth <= 0 then
        return function()
        end
    end

    VehicleUtils.setTireHealth(model, 0)

    return function()
        if model.Parent and VehicleUtils.getTireHealth(model) == 0 then
            VehicleUtils.setTireHealth(model, tireHealth)
        end
    end
end

function DealerGlassClient:Destroy()
    self._maid:Destroy()
end

return DealerGlassClient
