local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Time = require(ReplicatedStorage.Module.Time)
local Joint = require(ReplicatedStorage.Std.Joint)
local Timeline = require(ReplicatedStorage.Module.Timeline)
local Audio = require(ReplicatedStorage.Std.Audio)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
game:GetService("SoundService")
local MinimapService = require(ReplicatedStorage.App.MinimapService)
local DuffelBagUtils = require(ReplicatedStorage.Game.DuffelBag.DuffelBagUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local RobberyCargoPlaneShared = require(ReplicatedStorage.Game.Robbery.RobberyCargoPlaneShared)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local Event, em, Team
local _ = {
    alarm_siren_loop_01 = 4487202760,
    background_air_compressor_pump_loop_01 = 9058646197,
    prop_loop = 9058616635,
    hydraulic_strut_air_gas_shock_door_01 = 4487204926,
    collect_item_02 = 4487203151,
    truck_low_engine_rattle_loop = 9058628651,
    metal_sheet_impacts_01 = 4487205142,
    metal_sheet_impacts_02 = 4487205303,
    metal_sheet_impacts_03 = 4487205462,
    lever_sound = 1988476846
}
local t1 = { 4487205142, 4487205303, 4487205462 }

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local function Ease_InOutSine(p2)
    return (math.sin(3.141592653589793 * p2 - 1.5707963267948966) + 1) * 0.5
end

local function HideModel(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("BasePart") then
            child.Transparency = 1
            child.CanCollide = false
        end

        HideModel(child)
    end
end

local function ShowModel(parent)
    for _, child in ipairs(parent:GetChildren()) do
        if child:IsA("BasePart") then
            child.Transparency = 0
            child.CanCollide = true
        end

        ShowModel(child)
    end
end

local function GetHumanoid()
    local Character = LocalPlayer.Character

    if Character == nil then
        return nil
    end

    return Character:FindFirstChild("Humanoid")
end

local function GetHRP()
    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    return if Humanoid ~= nil then Humanoid.RootPart else nil
end

local t2 = {}

t2.__index = t2

function t2.new(model, p3)
    assert(model)
    assert(model.PrimaryPart)
    assert(p3)

    local self = setmetatable({}, t2)

    self.Model = model
    self._leverMotor = Joint.Motor(model.PrimaryPart, p3)
    self.Length = model.PrimaryPart.Size.Z
    self.OnSuccess = Signal.new()
    self.OnFail = Signal.new()

    local function Action(_, p5)
        if p5 then
            self.OnSuccess:Fire()
        end

        return true
    end

    local spec = {
        Name = "Open Door",
        NoRay = true,
        Timed = true,
        Duration = 1,
        Dist = 8,
        Part = model.PrimaryPart,
        Callback = Action
    }

    CircleAction.Add(spec, model.PrimaryPart)
    self.Spec = spec
    self:Reset()

    return self
end

function t2:SetAngle(angle)
    self._leverMotor.C1 = self._leverMotor.C0:Inverse() * CFrame.new(0, 0, self.Length * 0.5) * CFrame.Angles(angle, 0, 0) * CFrame.new(0, 0, -self.Length * 0.5) * self._leverMotor.C0
end

function t2:Reset()
    self:SetAngle(0.7853981633974483)
end

function t2:Pull()
    self:SetAngle(-0.7853981633974483)
end

function t2:Destroy()
    self.OnSuccess:Destroy()
    self.OnSuccess = nil
    self.OnFail:Destroy()
    self.OnFail = nil
    self.Spec.Kill = true
    self.Spec = nil
end

local UnsafePositionReplication = ReplicatedStorage:FindFirstChild("UnsafePositionReplication")
local ChangePositionReplication = ReplicatedStorage:FindFirstChild("ChangePositionReplication")
local lastTime = os.clock()
local cframe = CFrame.new()
local t3 = {}
local replicateCharacterPlanes = {}
local v1
local t4 = {}

t4.__index = t4

function t4.new(bornAt)
    assert(bornAt)

    local self = setmetatable({}, t4)

    self.BornAt = bornAt
    self.IsPlayerInsidePlane = false
    self.IsPlayerOnPlane = false
    self.OnPlayerEnter = Signal.new()
    self.OnPlayerLeave = Signal.new()

    local clone = ReplicatedStorage.Resource.RobberyCargoPlane.Plane:Clone()

    CollectionService:AddTag(clone.CargoPlane, "RobberyMarker")
    Joint.WeldAllTo(clone, clone.PrimaryPart, true)
    Joint.WeldAllTo(clone.ControlPanel, clone.PrimaryPart)
    Joint.WeldAllTo(clone.Crates, clone.PrimaryPart)
    Joint.WeldAllTo(clone.Model, clone.PrimaryPart)
    self._topDoorMotor = Joint.Motor(clone.TopDoor.Part, clone.PrimaryPart)
    clone.TopDoor.Part.Anchored = false
    Joint.WeldAllTo(clone.BottomDoor.Door, clone.BottomDoor.Door.PrimaryPart)
    self._bottomDoorMotor = Joint.Motor(clone.BottomDoor.Door.PrimaryPart, clone.PrimaryPart)
    Joint.WeldAllTo(clone.Lever, clone.Lever.PrimaryPart)
    clone.PrimaryPart.Anchored = true
    clone.Parent = workspace
    self.Model = clone
    self:SetupProps()
    self.SoundEngineFlying = Audio.ObjectLocal(clone.Root, 9058616635, {
        Volume = 0,
        Looped = true,
        EmitterSize = 128,
        RollOffMaxDistance = 1536
    })
    self.SoundEngineIdle = Audio.ObjectLocal(clone.Root, 9058628651, {
        Volume = 0,
        Looped = true,
        EmitterSize = 64,
        RollOffMaxDistance = 1536
    })
    self.SoundEngineBackground = Audio.ObjectLocal(clone.Root, 9058646197, {
        Volume = 0,
        Looped = true,
        EmitterSize = 64
    })
    self.SoundWind = Audio.ObjectLocal(clone.WindNode, 9058653424, {
        Volume = 0,
        Looped = true,
        EmitterSize = 64,
        RollOffMaxDistance = 1536
    })
    self.Lever = t2.new(clone.Lever, clone.PrimaryPart)
    self.Lever.OnSuccess:Connect(function()
        local NowSync = Time.GetNowSync()

        if self.CargoOpenedAt ~= nil and NowSync - self.CargoOpenedAt < self.SeqsCargoDuration then
            return false
        end

        Audio.ObjectLocal(self.Model.PrimaryPart, 700180643, {
            TimePosition = 1,
            MaxPlaybackTime = 0.6
        })
        clone.ControlPanel.Light.Color = Color3.new(0, 1, 0)
        delay(0.1, function()
            clone.ControlPanel.Light.Color = Color3.fromRGB(196, 40, 28)
        end)
        Event:FireServer("dlyifni8")
    end)
    self.Lever.OnFail:Connect(function()
        em.jfndopff({
            Title = "CargoPlane",
            Text = "Keycard required. Search the crates..."
        })
        Audio.ObjectLocal(self.Model.PrimaryPart, 700180643, {
            TimePosition = 0,
            MaxPlaybackTime = 0.6
        })
        clone.ControlPanel.Light.Color = Color3.new(0, 0, 0)
        delay(0.1, function()
            clone.ControlPanel.Light.Color = Color3.fromRGB(196, 40, 28)
        end)
    end)
    self.RealRoll = 0
    self.RealDirection = clone.PrimaryPart.CFrame.LookVector
    self.CargoOpenAmount = 0
    self.ShouldDestroy = false

    local FlightData = RobberyCargoPlaneShared.GetFlightData()
    local PathEnter = FlightData.PathEnter

    PathEnter.ApproxTotalLength = PathEnter:ApproximateLength(1000)
    self.PathEnter = PathEnter

    local PathLeave = FlightData.PathLeave

    PathLeave.ApproxTotalLength = PathLeave:ApproximateLength(1000)
    self.PathLeave = PathLeave

    local t5 = {}

    function t5.SeqEnter(p10)
        self:SeqEnter(p10)
    end

    function t5.SeqCargoOpen(p11)
        self:SeqCargoOpen(p11)
    end

    function t5.SeqLoadCrates(p12)
        self:SeqLoadCrates(p12)
    end

    function t5.SeqCargoClose(p13)
        self:SeqCargoClose(p13)
    end

    function t5.SeqLeave(p14)
        self:SeqLeave(p14)
    end

    function t5.SeqHatchOpen(p15)
        self:SeqHatchOpen(p15)
    end

    function t5.SeqHatchClose(p16)
        self:SeqHatchClose(p16)
    end

    function t5.SeqNone()
    end

    local t6 = {}

    for i = 1, #FlightData.SeqsLayout do
        local v2 = FlightData.SeqsLayout[i]
        local v3 = v2[1]
        local v4 = t5[v3]

        if v4 == nil then
            error("No seq function found for: " .. v3)
        end

        table.insert(t6, { v4, (assert(v2[2])) })
    end

    self.mTimeline = Timeline.new(t6)

    local seqsCargo = { { t5.SeqCargoOpen, 2 }, { t5.SeqNone, 4 }, { t5.SeqCargoClose, 3 } }

    self.SeqsCargo = seqsCargo
    self.Tl_Cargo = nil
    self.CargoOpenedAt = nil

    local n1 = 0

    for _, value in ipairs(seqsCargo) do
        n1 += value[2]
    end

    self.SeqsCargoDuration = n1
    self.HeartbeatConn = RunService.Heartbeat:Connect(function(dt)
        self:Update(dt)
    end)
    self.SoundMusic = nil
    self.OnPlayerEnter:Connect(function()
        if self.SoundMusic then
            self.SoundMusic:Destroy()
        end

        self.SoundMusic = Audio.ObjectLocal(LocalPlayer.PlayerGui, 1837315896, {
            Looped = true,
            Volume = 1,
            GroupName = "RobberyMusic"
        })

        if LocalPlayer.Character then
            for _, basePart in LocalPlayer.Character:QueryDescendants("BasePart") do
                basePart.CollisionGroup = "PlayersInTrain"
            end
        end
    end)
    self.OnPlayerLeave:Connect(function(p17)
        local SoundMusic = self.SoundMusic

        if SoundMusic then
            self.SoundMusic = nil
            Audio.promiseFadeTo(SoundMusic, 0, 1):finally(function()
                SoundMusic:Destroy()
            end):catch(warn)
        end

        local bag = DuffelBagUtils.getBag(LocalPlayer)

        if not self._setWaypoint and bag and bag:GetRobbery() == RobberyConsts.ENUM_ROBBERY.CARGO_PLANE then
            self._setWaypoint = true
            bag._maid:GiveTask(MinimapService.addWaypoint({
                position = Vector3.new(-286.011, 26.016, 1968.307),
                name = "CargoPlaneCollect",
                priority = 1000,
                minDist = 0
            }))
        end

        if (not p17 or p17 and self.IsPlayerInsidePlane) and LocalPlayer.Character then
            for _, basePart in LocalPlayer.Character:QueryDescendants("BasePart") do
                basePart.CollisionGroup = "Players"
            end
        end
    end)
    self:SetupCrates()

    local seqsHatch = { { t5.SeqHatchOpen, 0.5 }, { t5.SeqNone, 2 }, { t5.SeqHatchClose, 0.5 } }

    self.Tl_Hatch = nil
    self.HatchOpenedAt = nil
    self.SeqsHatch = seqsHatch
    self:SetupHatch()

    return self
end

function t4:SetupHatch()
    self.TopDoorModel = self.Model.TopDoor
    self._hatchOffset = self.TopDoorModel.Part.CFrame:ToObjectSpace(self.TopDoorModel.Open.CFrame)
    self.TopDoorModel.Open:Destroy()

    local function Action(_, p20)
        if PlayerUtils.hasKey() == true then
            if p20 then
                Audio.ObjectLocal(self.Model.PrimaryPart, 700180643, {
                    TimePosition = 1,
                    MaxPlaybackTime = 0.6
                })
                -- decoded: "yjwgjbv1"
                Event:FireServer("y" .. ("cwjvm"):sub(2, 3):reverse() .. "" .. "" .. ("kigwcu8"):sub(3, 3):reverse() .. "" .. "" .. ("qajvbjfpxv"):sub(4, 6):reverse():reverse():reverse():reverse():reverse() .. "" .. "1")
            end

            return true
        end

        Audio.ObjectLocal(self.Model.PrimaryPart, 700180643, {
            TimePosition = 0,
            MaxPlaybackTime = 0.6
        })

        return false
    end

    local specHatch = {
        Name = "Open Door",
        NoRay = true,
        Timed = true,
        Duration = 5,
        Dist = 8,
        Part = self.TopDoorModel.Part,
        Callback = Action
    }

    CircleAction.Add(specHatch, self.TopDoorModel.Part)
    self.SpecHatch = specHatch
end

function t4:SeqHatchOpen(alpha)
    local Part = self.TopDoorModel.Part

    if alpha == 0 then
        Audio.ObjectLocal(Part, 1791024087)
        Part.CanCollide = false
    end

    self._topDoorMotor.C1 = self._topDoorMotor.C0:Inverse() * CFrame.new():Lerp(self._hatchOffset, alpha) * self._topDoorMotor.C0
end

function t4:SeqHatchClose(p23)
    local Part = self.TopDoorModel.Part

    if p23 == 0 then
        Audio.ObjectLocal(Part, 1791025004)
    elseif p23 == 1 then
        Part.CanCollide = true
    end

    self._topDoorMotor.C1 = self._topDoorMotor.C0:Inverse() * CFrame.new():Lerp(self._hatchOffset, 1 - p23) * self._topDoorMotor.C0
end

function t4:SetupCrates()
    local Crates = self.Model.Crates
    local crates = {}

    for _, child in next, Crates:GetChildren() do
        local crate = {}

        crate.Name = child.Name
        crate.Model = child
        crate.Model.PrimaryPart = child["1"]
        table.insert(crates, crate)
    end

    self.Crates = crates
    HideModel(Crates)
end

function t4:EnableCrates()
    self.CratesEnabled = true

    local function Action(p26, p27)
        if p27 then
            -- decoded: "s4vnrbk1"
            Event:FireServer(
                "s" .. ("l4yg"):sub(2, 2):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("u5ive6f"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("op5nkfn8"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("qzkbrg"):sub(3, 5):reverse() .. "" .. "1",
                p26.Part.Parent.Name
            )
        end

        return true
    end

    for _, crate in ipairs(self.Crates) do
        local PrimaryPart = crate.Model.PrimaryPart
        local spec = {
            Name = "Inspect Crate",
            NoRay = true,
            Timed = true,
            Duration = 10,
            Dist = 8,
            Part = PrimaryPart,
            Callback = Action
        }

        CircleAction.Add(spec, PrimaryPart)
        crate.Spec = spec
    end
end

function t4:SetupProps()
    local Model = self.Model
    local PrimaryPart = Model.PrimaryPart
    local Props = Model.Props
    local props = {}

    for _, child in next, Props:GetChildren() do
        local prop = {}
        local Prop = child.Prop
        local Disc = child.Disc

        prop.PartProp = Prop
        prop.PartDisc = Disc
        prop.Rotation = math.random()
        Joint.WeldAllTo(child, Prop)
        prop._motor = Joint.Motor(Prop, PrimaryPart)
        table.insert(props, prop)
    end

    self.Props = props
end

function t4:StepProps(p30)
    for _, prop in ipairs(self.Props) do
        local Rotation = prop.Rotation

        prop._motor.C1 = prop._motor.C0:Inverse() * CFrame.Angles(0, 0, Rotation) * prop._motor.C0

        local transparency = (1 - math.clamp(p30, 0, 1)) * 0.30000000000000004 + 0.7

        prop.PartDisc.Transparency = transparency
        prop.Rotation = Rotation + p30
    end
end

function t4:Update(p32)
    debug.profilebegin("CargoPlane Update")

    local NowSync = Time.GetNowSync()
    local v5 = NowSync - self.BornAt
    local isPlayerInsidePlane = false
    local isPlayerOnPlane = false

    debug.profilebegin("PlayerInPlane")

    local Character = LocalPlayer.Character
    local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")

    if Humanoid then
        local RootPart = Humanoid.RootPart

        if RootPart then
            local ignoreList = { workspace.Items }
            local Rain = workspace:FindFirstChild("Rain")

            if Rain ~= nil then
                table.insert(ignoreList, Rain)
            end

            for _, player in ipairs(Players:GetPlayers()) do
                local Character = player.Character

                if Character then
                    table.insert(ignoreList, Character)
                end
            end

            local CFrame = RootPart.CFrame
            local hit = RayCast.RayIgnoreNonCollideWithIgnoreList(CFrame.p, -CFrame.UpVector, 24, ignoreList, true)

            if hit and hit:IsDescendantOf(self.Model) then
                isPlayerOnPlane = true
            end

            if isPlayerOnPlane then
                local hit = RayCast.RayIgnoreNonCollideWithIgnoreList(CFrame.p, CFrame.UpVector, 24, ignoreList, true)

                if hit and hit:IsDescendantOf(self.Model) then
                    isPlayerInsidePlane = true
                end
            end
        end
    end

    debug.profileend()

    if isPlayerInsidePlane == true and self.IsPlayerInsidePlane == false then
        self.IsPlayerInsidePlane = isPlayerInsidePlane
        self.OnPlayerEnter:Fire()
    elseif isPlayerInsidePlane == false and self.IsPlayerInsidePlane == true then
        self.IsPlayerInsidePlane = isPlayerInsidePlane
        self.OnPlayerLeave:Fire()
    end

    if isPlayerOnPlane == true and self.IsPlayerOnPlane == false then
        self.IsPlayerOnPlane = isPlayerOnPlane
    elseif isPlayerOnPlane == false and self.IsPlayerOnPlane == true then
        self.IsPlayerOnPlane = isPlayerOnPlane
        ChangePositionReplication:FireServer(nil, false)
    end

    local Root = self.Model.Root
    local CFrame = Root.CFrame

    debug.profilebegin("Timeline Update")

    if self.mTimeline and self.mTimeline:Update(v5) then
        self.mTimeline = nil
    end

    debug.profileend()

    local CFrame2 = Root.CFrame
    local distance = (CFrame2.p - CFrame.p).Magnitude

    debug.profilebegin("Step Props")
    self:StepProps(distance * 0.2)
    debug.profileend()

    if isPlayerOnPlane then
        local direction = (self.Model.WindNode.Position - CFrame2.p).Unit
        local v6 = CFrame2 * CFrame:Inverse()

        if distance > 0.01 and self.CargoOpenAmount > 0.0001 then
            v6 += direction * 0.3 * p32 * 60
        end

        local Character = LocalPlayer.Character
        local Humanoid = if Character == nil then nil else Character:FindFirstChild("Humanoid")
        local RootPart = if Humanoid == nil then nil else Humanoid.RootPart

        RootPart.CFrame = v6 * RootPart.CFrame

        local cframe2 = CurrentCamera.CFrame:ToObjectSpace(CurrentCamera.Focus)

        CurrentCamera.CFrame = CurrentCamera.CFrame * cframe2 * (v6 - v6.p) * cframe2:Inverse()

        if UnsafePositionReplication and os.clock() - lastTime > 0.2 then
            local v7 = CFrame2:ToObjectSpace(RootPart.CFrame)

            if not cframe or not v7:FuzzyEq(cframe) then
                lastTime = os.clock()
                UnsafePositionReplication:FireServer("Plane", nil, v7)
                cframe = v7
            end
        end

        for _, replicateCharacterPlane in replicateCharacterPlanes do
            local PlaneOffset = replicateCharacterPlane:GetAttribute("PlaneOffset")

            if RootPart.Parent ~= replicateCharacterPlane and replicateCharacterPlane.PrimaryPart and PlaneOffset then
                local t7 = t3[replicateCharacterPlane]

                if not t7 then
                    t7 = {
                        LastOffset = CFrame2:ToObjectSpace(replicateCharacterPlane.PrimaryPart.CFrame)
                    }
                    t3[replicateCharacterPlane] = t7
                end

                local lastOffset = t7.LastOffset:Lerp(PlaneOffset, 1 - math.exp(-5 * p32))

                t7.LastOffset = lastOffset
                replicateCharacterPlane.PrimaryPart.CFrame = CFrame2 * lastOffset
            end
        end
    end

    if self.CargoOpenedAt ~= nil then
        local v8 = NowSync - self.CargoOpenedAt

        if self.Tl_Cargo == nil and v8 < self.SeqsCargoDuration - 0.01 then
            self.Tl_Cargo = Timeline.new(self.SeqsCargo)
            Audio.FadeTo(self.SoundWind, 1, 0.5)
        end

        if self.Tl_Cargo ~= nil and self.Tl_Cargo:Update(v8) == true then
            self.Tl_Cargo = nil
            Audio.FadeTo(self.SoundWind, 0, 0.5)
        end
    end

    if self.Tl_Hatch ~= nil then
        local v9 = NowSync - self.HatchOpenedAt

        if self.Tl_Hatch:Update(v9) == true then
            self.Tl_Hatch = nil
        end
    end

    debug.profileend()

    if self.ShouldDestroy then
        task.defer(self.Destroy, self)
    end
end

function t4:StepRoll(p34, p35)
    if p34 ~= p34 then
        p34 = 0
    end

    local RealRoll = self.RealRoll

    RealRoll += (p34 - RealRoll) * p35
    self.RealRoll = RealRoll

    return RealRoll
end

function t4:StepDirection(worldPosition)
    local RealDirection = self.RealDirection

    if worldPosition.Magnitude <= 0.001 then
        return RealDirection
    end

    RealDirection += (worldPosition - RealDirection) * 0.1
    self.RealDirection = RealDirection

    return RealDirection
end

function t4:SeqEnter(p38)
    if p38 == 0 then
        Audio.FadeTo(self.SoundEngineFlying, 0.75, 0.1)
    elseif p38 == 1 then
        Audio.FadeTo(self.SoundEngineFlying, 0, 1)
        Audio.FadeTo(self.SoundEngineIdle, 0.6, 1)
    end

    p38 = (math.sin(3.141592653589793 * p38 - 1.5707963267948966) + 1) * 0.5

    local Model = self.Model
    local PathEnter = self.PathEnter
    local v10 = PathEnter.ApproxTotalLength * p38
    local WorldPosition, WorldPosition2 = PathEnter:GetWorldPositionAt(v10)
    local RealDirection = self:StepDirection(WorldPosition2)
    local v11 = math.acos((Model.PrimaryPart.CFrame.LookVector:Dot(WorldPosition2.Unit))) * 5
    local RealRoll = self:StepRoll(if p38 > 0.8 then 0 else v11, if p38 > 0.8 then 0.03 else 0.01)

    Model.PrimaryPart.CFrame = CFrame.new(WorldPosition, WorldPosition + RealDirection) * CFrame.Angles(0, 0, RealRoll)
end

function t4:SeqLeave(p40)
    if p40 == 0 then
        Audio.FadeTo(self.SoundEngineIdle, 0, 1)
        Audio.FadeTo(self.SoundEngineFlying, 0.75, 1)
        Audio.FadeTo(self.SoundEngineBackground, 0.6, 1)
    end

    if p40 > 0.2 and not self.CratesEnabled then
        self:EnableCrates()
    end

    p40 = (math.sin(3.141592653589793 * p40 - 1.5707963267948966) + 1) * 0.5

    local Model = self.Model
    local PathLeave = self.PathLeave
    local v12 = PathLeave.ApproxTotalLength * p40
    local WorldPosition, WorldPosition2 = PathLeave:GetWorldPositionAt(v12)

    if WorldPosition2.Magnitude > 0 then
        self.Direction = WorldPosition2
    end

    local RealDirection = self:StepDirection(WorldPosition2)
    local v13 = math.acos((Model.PrimaryPart.CFrame.LookVector:Dot(WorldPosition2.Unit))) * 5
    local RealRoll = self:StepRoll(if p40 < 0.2 then 0 else v13, if p40 < 0.2 then 0.03 else 0.01)

    Model.PrimaryPart.CFrame = CFrame.new(WorldPosition, WorldPosition + RealDirection) * CFrame.Angles(0, 0, RealRoll)

    if p40 == 1 then
        self.ShouldDestroy = true
    end
end

function t4:SeqLoadCrates(p42)
    for i = 1, math.floor(p42 * (#self.Crates - 1)) + 1 do
        local crate = self.Crates[i]

        if not crate.HasLoaded then
            crate.HasLoaded = true
            ShowModel(crate.Model)
        end
    end

    if p42 == 1 then
        ShowModel(self.Model.Crates)
    end
end

function t4:SeqCargoOpen(cargoOpenAmount)
    local Door = self.Model.BottomDoor.Door

    if cargoOpenAmount == 0 then
        Audio.ObjectLocal(Door.PrimaryPart, 4487204926)
        Audio.ObjectLocal(v1.Lever.Model.PrimaryPart, 1988476846)
        self.Lever:Pull()
    end

    local v14 = cargoOpenAmount < 0.5 and 2 * cargoOpenAmount * cargoOpenAmount
        or -1 - 2 * (cargoOpenAmount - 2) * cargoOpenAmount

    self._bottomDoorMotor.C1 = self._bottomDoorMotor.C0:Inverse() * CFrame.Angles(0, 0, -v14 * 3.141592653589793 * 0.15) * self._bottomDoorMotor.C0
    self.CargoOpenAmount = cargoOpenAmount
end

function t4:SeqCargoClose(p45)
    local Door = self.Model.BottomDoor.Door

    if p45 == 0 then
        Audio.ObjectLocal(Door.PrimaryPart, 4487204926)
        Audio.ObjectLocal(v1.Lever.Model.PrimaryPart, 1988476846)
        self.Lever:Reset()
    elseif p45 == 1 then
        self.CargoOpenedAt = nil
    end

    local v15 = 1 - p45
    local v16 = v15 < 0.5 and 2 * v15 * v15 or -1 - 2 * (v15 - 2) * v15

    self._bottomDoorMotor.C1 = self._bottomDoorMotor.C0:Inverse() * CFrame.Angles(0, 0, -v16 * 3.141592653589793 * 0.15) * self._bottomDoorMotor.C0
    self.CargoOpenAmount = 1 - p45
end

function t4:Destroy()
    self.HeartbeatConn:Disconnect()
    self.HeartbeatConn = nil

    if self.Crates ~= nil then
        for i = 1, #self.Crates do
            local crate = self.Crates[i]

            if crate.Spec then
                crate.Spec.Kill = true
            end
        end

        self.Crates = nil
    end

    self.OnPlayerEnter:Destroy()
    self.OnPlayerEnter = nil
    self.OnPlayerLeave:Fire(true)
    self.OnPlayerLeave:Destroy()
    self.OnPlayerLeave = nil
    self.SoundEngineFlying:Destroy()
    self.SoundEngineFlying = nil
    self.SoundEngineIdle:Destroy()
    self.SoundEngineIdle = nil
    self.SoundEngineBackground:Destroy()
    self.SoundEngineBackground = nil
    self.SoundWind:Destroy()
    self.SoundWind = nil
    self.Lever:Destroy()
    self.Lever = nil
    self.SpecHatch.Kill = true
    self.SpecHatch = nil
    self.Model:Destroy()
    self.Model = nil
    v1 = nil
    setmetatable(self, nil)
end

return {
    Init = function(p47)
        local Event2 = p47.Event
        local em2 = p47.em

        Event = Event2
        em = em2
        Team = p47.Team

        local random = Random.new()

        function em.dngvu6v9(p48)
            if not p48 then
                if v1 then
                    v1:Destroy()
                    v1 = nil
                end
            else
                if v1 == nil then
                    v1 = t4.new(p48.BornAt)
                end

                v1.BornAt = p48.BornAt

                if p48.CargoOpenedAt ~= nil and v1.CargoOpenedAt ~= p48.CargoOpenedAt then
                    v1.CargoOpenedAt = p48.CargoOpenedAt
                end

                if p48.CrateNamesTaken ~= nil then
                    local seen = {}

                    for _, value in ipairs(p48.CrateNamesTaken) do
                        seen[value] = true
                    end

                    for i = #v1.Crates, 1, -1 do
                        local crate = v1.Crates[i]

                        if seen[crate.Name] then
                            if crate.Spec then
                                crate.Spec.Kill = true
                            end

                            HideModel(crate.Model)
                            Audio.ObjectLocal(crate.Model:GetChildren()[1], t1[random:NextInteger(1, #t1)], {
                                Volume = 1
                            })
                            table.remove(v1.Crates, i)
                        end
                    end
                end
            end
        end

        function em.yjwgjbv1()
            if v1 == nil then
                error("No running plane to open hatch of.")

                return false
            end

            v1.HatchOpenedAt = Time.GetNowSync()
            v1.Tl_Hatch = Timeline.new(v1.SeqsHatch)
        end

        for _, replicateCharacterPlane in CollectionService:GetTagged("ReplicateCharacterPlane") do
            table.insert(replicateCharacterPlanes, replicateCharacterPlane)
        end

        local t8 = {}

        CollectionService:GetInstanceAddedSignal("ReplicateCharacterPlane"):Connect(function(replicateCharacterPlane)
            table.insert(replicateCharacterPlanes, replicateCharacterPlane)

            if t8[replicateCharacterPlane] then
                task.cancel(t8[replicateCharacterPlane])
                t8[replicateCharacterPlane] = nil
            end
        end)
        CollectionService:GetInstanceRemovedSignal("ReplicateCharacterPlane"):Connect(function(replicateCharacterPlane)
            table.remove(replicateCharacterPlanes, table.find(replicateCharacterPlanes, replicateCharacterPlane))

            if t8[replicateCharacterPlane] then
                task.cancel(t8[replicateCharacterPlane])
            end

            t8[replicateCharacterPlane] = task.delay(2, function()
                t3[replicateCharacterPlane] = nil
                t8[replicateCharacterPlane] = nil
            end)
        end)
    end
}
