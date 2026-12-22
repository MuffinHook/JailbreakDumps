local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local SpeedometerUtils = require(ReplicatedStorage.Speedometer.SpeedometerUtils)
local VehicleKickflipEffects = require(script.Parent.VehicleKickflipEffects)
local VehicleKickflip = {}

VehicleKickflip.DEFAULTS = {
    jumpBaseAmount = 40,
    jumpMaxAmount = 75,
    jumpMaxMph = 500,
    jumpV2MinMph = 0,
    jumpV2Spins = 1,
    jumpV2RollDirection = 1,
    jumpV2RollStart = 0.6,
    jumpV2RollSeconds = 1.1,
    jumpV2HangGravity = 35,
    jumpV2RollTorque = 4,
    jumpV2CushionHeight = 16,
    jumpV2CushionAccel = 220
}

local thrusters = {
    "UnderFrontLeft",
    "UnderFrontRight",
    "UnderRearLeft",
    "UnderRearRight",
    "NoseLeft",
    "NoseRight",
    "RearOuterLeft",
    "RearInnerLeft",
    "RearInnerRight",
    "RearOuterRight"
}

VehicleKickflip.THRUSTERS = thrusters
VehicleKickflip.PHASE_THRUSTERS = {
    Launch = { "UnderFrontLeft", "UnderFrontRight", "UnderRearLeft", "UnderRearRight" },
    Rise = {},
    SpinUp = { "UnderFrontKick", "UnderRearKick" },
    SpinDown = { "UnderFrontCatch", "UnderRearCatch" },
    Level = { "NoseLeft", "NoseRight" },
    Cushion = { "UnderFrontLeft", "UnderFrontRight", "UnderRearLeft", "UnderRearRight" },
    Off = {}
}

local raycastParams = RaycastParams.new()

raycastParams.FilterType = Enum.RaycastFilterType.Exclude
raycastParams.RespectCanCollide = true

function VehicleKickflip.getThrusterStates(phase, rollDirection)
    local v2 = if rollDirection == -1 then "Left" else "Right"
    local v3 = if rollDirection == -1 then "Right" else "Left"
    local seen = {}

    for _, thruster in thrusters do
        seen[thruster] = false
    end

    for _, v4 in VehicleKickflip.PHASE_THRUSTERS[phase] or {} do
        seen[v4:gsub("Kick", v2):gsub("Catch", v3)] = true
    end

    return seen
end

function VehicleKickflip.getConfig(p1)
    local config = {}

    for key, value in VehicleKickflip.DEFAULTS do
        local v5 = p1[key]

        config[key] = if typeof(v5) == "number" then if v5 == v5 then v5 else value else value
    end

    return config
end

function VehicleKickflip.getLaunchSpeed(config, p2)
    local v6 = math.clamp(p2 / math.max(config.jumpMaxMph, 1), 0, 1)

    return config.jumpMaxAmount - (config.jumpMaxAmount - config.jumpBaseAmount) * v6
end

local function getRollSeconds(config)
    return (math.max(config.jumpV2RollSeconds, 0.3))
end

local function getHangGravity(config)
    return (math.clamp(config.jumpV2HangGravity, 0, 100))
end

local function getRollStartSpeed(config, p3)
    return p3 * (1 - math.clamp(config.jumpV2RollStart, 0, 1))
end

function VehicleKickflip.getAirtime(config, p4)
    local v7 = p4 * (1 - math.clamp(config.jumpV2RollStart, 0, 1))
    local v8 = math.max(config.jumpV2RollSeconds, 0.3)
    local v9 = math.clamp(config.jumpV2HangGravity, 0, 100)
    local v10 = math.max((p4 - v7) / 100, 0.3)
    local v11 = (p4 ^ 2 - v7 ^ 2) / 200 + v7 * v8 - v9 * v8 ^ 2 / 2
    local v12 = v7 - v9 * v8
    local v13 = (v12 + math.sqrt(v12 ^ 2 + math.max(v11, 0) * 200)) / 100

    return v10 + v8 + v13
end

function VehicleKickflip.getLenientSeconds(p5)
    local config = VehicleKickflip.getConfig(p5)
    local v14 = math.max(config.jumpBaseAmount, config.jumpMaxAmount)

    return (math.clamp(VehicleKickflip.getAirtime(config, v14) + 1, 1, 4))
end

function VehicleKickflip.getEffectInfo(p6, p7, p8)
    local config = VehicleKickflip.getConfig(p6)

    return {
        rollDirection = if p7 == -1 then -1 else 1,
        rideHeight = if typeof(p8) == "number" and p8 == p8 then math.clamp(p8, 0, 20) else 3,
        spins = config.jumpV2Spins,
        cushionHeight = config.jumpV2CushionHeight,
        cushionAccel = config.jumpV2CushionAccel,
        rollStart = config.jumpV2RollStart,
        rollSeconds = math.max(config.jumpV2RollSeconds, 0.3)
    }
end

local function getEngine(model)
    return model:FindFirstChild("Engine") or model.PrimaryPart
end

local function castDown(model, position, p9)
    local filterDescendantsInstances = { model }

    for _, player in Players:GetPlayers() do
        if player.Character then
            table.insert(filterDescendantsInstances, player.Character)
        end
    end

    raycastParams.FilterDescendantsInstances = filterDescendantsInstances

    local raycastResult = workspace:Raycast(position, Vector3.new(0, -p9, 0), raycastParams)

    return raycastResult and raycastResult.Distance
end

local function getRawRoll(cframe)
    local LookVector = cframe.LookVector
    local Unit = Vector3.new(0, 1, 0) - LookVector * LookVector.Y

    if Unit.Magnitude < 0.2 then
        return nil
    end

    Unit = Unit.Unit

    local UpVector = cframe.UpVector

    return math.atan2(Unit:Cross(UpVector):Dot(LookVector), (Unit:Dot(UpVector)))
end

local function smootherstep(p10)
    return p10 * p10 * p10 * (p10 * (p10 * 6 - 15) + 10)
end

local function smootherstepRate(p11)
    return 30 * p11 * p11 * (p11 - 1) * (p11 - 1)
end

VehicleKickflip.SOUND_ID = "rbxassetid://125068830170025"
VehicleKickflip.SOUND_NAME = "KickflipSound"

local t1 = {}

t1.__index = t1

local t2 = { 0, 0.36, 0.98, 1.4, 1.8, 2.11, 2.5, 3.05 }
local t3 = {
    [4] = 0.25,
    [5] = 0.5,
    [6] = 0.75,
    [7] = 0.97
}

local function solveSmootherstep(value)
    local n1 = 0
    local n2 = 1

    for _ = 1, 30 do
        local v15 = (n1 + n2) / 2

        if v15 * v15 * v15 * (v15 * (v15 * 6 - 15) + 10) < value then
            n1 = v15
        else
            n2 = v15
        end
    end

    return (n1 + n2) / 2
end

local t4 = {}

for key, value in t3 do
    t4[key] = solveSmootherstep(value)
end

t1.ROLL_SEEN_TIME = solveSmootherstep(0.02)

local function newVoice(parent, timePosition, volume)
    local sound = parent:FindFirstChild(VehicleKickflip.SOUND_NAME)
    local clone

    if sound and sound:IsA("Sound") then
        clone = sound:Clone()
    else
        clone = Instance.new("Sound")
        clone.SoundId = VehicleKickflip.SOUND_ID
    end

    clone.Name = VehicleKickflip.SOUND_NAME .. "Voice"
    clone.Volume = volume
    clone.RollOffMode = Enum.RollOffMode.InverseTapered
    clone.RollOffMinDistance = 20
    clone.RollOffMaxDistance = 400

    local PitchShiftSoundEffect = Instance.new("PitchShiftSoundEffect")

    PitchShiftSoundEffect.Octave = 1
    PitchShiftSoundEffect.Parent = clone
    clone.TimePosition = timePosition
    clone.Parent = parent
    clone:Play()
    clone.Ended:Once(function()
        clone:Destroy()
    end)

    return {
        sound = clone,
        pitch = PitchShiftSoundEffect
    }
end

local function fadeOut(voice, p12)
    local tween = TweenService:Create(voice.sound, TweenInfo.new(p12), {
        Volume = 0
    })

    tween.Completed:Once(function()
        voice.sound:Destroy()
    end)
    tween:Play()
end

local function predictLanding(p13)
    local engine = p13.engine
    local clearance = p13.clearance

    if clearance == (1/0) then
        local v16 = castDown(p13.model, engine.Position, p13.rideHeight + 300)

        if not v16 then
            return nil
        end

        clearance = v16 - p13.rideHeight
    end

    local Y = engine.AssemblyLinearVelocity.Y
    local isCushioning = p13.isCushioning
    local total = 0

    while clearance > 1.5 and total < 8 do
        if not isCushioning and Y < 0 and clearance <= p13:getCushionHeight(-Y) then
            isCushioning = true
        end

        Y -= 3.3333333333333335

        if isCushioning and -Y > 25 then
            Y += math.min(p13.cushionAccel * 0.03333333333333333, -Y - 25)
        end

        clearance += Y * 0.03333333333333333
        total += 0.03333333333333333
    end

    return total
end

function t1.new(engine)
    return (setmetatable({
        nextCue = 2,
        rate = nil,
        maxVelocityY = 0,
        engine = engine,
        voice = newVoice(engine, t2[1], 0.85),
        cueTimes = { 0 }
    }, t1))
end

function t1._getRollStartSpeed(self, p15)
    return self.maxVelocityY * (1 - p15.rollStart)
end

function t1._isReached(self, nextCue, p17)
    if nextCue == 2 then
        return p17.isAirborne or p17.isRolling
    end

    if nextCue == 3 then
        return p17.isRolling
            or p17.elapsed >= 0.3 and p17.engine.AssemblyLinearVelocity.Y <= self:_getRollStartSpeed(p17)
    end

    if nextCue == 7 then
        return p17.isRollDone
    end

    if t3[nextCue] then
        return p17:getProgress() >= t3[nextCue]
    end

    return false
end

function t1._predict(self, nextCue, p19)
    local elapsed = p19.elapsed
    local Y = p19.engine.AssemblyLinearVelocity.Y

    if nextCue == 2 then
        return elapsed + math.max(3 - p19.clearance, 0) / math.max(Y, 10)
    end

    if nextCue == 3 then
        local v18 = (Y - self:_getRollStartSpeed(p19)) / 100

        return elapsed + math.max(v18, 0.3 - elapsed, 0)
    end

    if t4[nextCue] then
        return (p19.rollStartedAt or self.cueTimes[3] or elapsed) + p19.rollSeconds * t4[nextCue]
    end

    local v17 = predictLanding(p19)

    return v17 and elapsed + v17
end

function t1._crossfadeTo(self, timePosition, playbackSpeed)
    fadeOut(self.voice, 0.07)

    local voice = newVoice(self.engine, timePosition, 0)

    voice.sound.PlaybackSpeed = playbackSpeed
    voice.pitch.Octave = math.clamp(playbackSpeed ^ -0.7, 0.5, 2)
    TweenService:Create(voice.sound, TweenInfo.new(0.07), {
        Volume = 0.85
    }):Play()
    self.voice = voice
end

function t1._setRate(self, p22)
    self.rate = p22

    local voice = self.voice

    voice.sound.PlaybackSpeed = p22
    voice.pitch.Octave = math.clamp(p22 ^ -0.7, 0.5, 2)
end

function t1.update(self, p24, p25)
    if not self.voice.sound.Parent then
        return
    end

    local elapsed = p24.elapsed

    self.maxVelocityY = math.max(self.maxVelocityY, p24.engine.AssemblyLinearVelocity.Y)

    while self.nextCue < 8 do
        if not self:_isReached(self.nextCue, p24) then
            break
        end

        self.cueTimes[self.nextCue] = elapsed
        self.nextCue += 1
    end

    local nextCue = self.nextCue
    local TimePosition = self.voice.sound.TimePosition
    local v19 = t2[nextCue]
    local v20 = self:_predict(nextCue, p24)

    if nextCue == 8 and TimePosition >= 2.97 and (not v20 or v20 - elapsed > (v19 - TimePosition) / 0.45 + 0.05) then
        self:_crossfadeTo(2.55, self.rate or 1)
        TimePosition = 2.55
    end

    local v21 = if v20 and TimePosition < v19 then (v19 - TimePosition) / math.max(v20 - elapsed, 0.05) else 0.45
    local v22 = math.clamp(v21, 0.45, 3.2)
    local v23 = if self.rate then self.rate + (v22 - self.rate) * (1 - math.exp(-p25 / 0.04)) else v22

    self:_setRate((math.clamp(v23, 0.45, 3.2)))
end

function t1.land(self)
    local voice = self.voice

    if not voice.sound.Parent then
        return
    end

    if voice.sound.TimePosition < t2[8] - 0.25 then
        self:_crossfadeTo(t2[8], 1)
    else
        local tweenInfo = TweenInfo.new(0.045)

        TweenService:Create(voice.sound, tweenInfo, {
            PlaybackSpeed = 1
        }):Play()
        TweenService:Create(voice.pitch, tweenInfo, {
            Octave = 1
        }):Play()
    end
end

function t1.cancel(self)
    if self.voice.sound.Parent then
        fadeOut(self.voice, 0.2)
    end
end

local t5 = {}

t5.__index = t5

function t5.new(model, p28, isDriver)
    local engine = model:FindFirstChild("Engine") or model.PrimaryPart
    local t7 = {
        elapsed = 0,
        roll = 0,
        clearance = 0,
        lastVelocityY = 0,
        isAirborne = false,
        isRolling = false,
        rollStartedAt = nil,
        isRollDone = false,
        rollDoneAt = nil,
        hasLandingEffect = false,
        isCushioning = false,
        phase = nil,
        isDone = false,
        sound = nil,
        model = model,
        engine = engine,
        rollDirection = p28.rollDirection,
        rideHeight = p28.rideHeight,
        cushionHeight = p28.cushionHeight,
        cushionAccel = p28.cushionAccel or VehicleKickflip.DEFAULTS.jumpV2CushionAccel,
        rollStart = math.clamp(
            if typeof(p28.rollStart) == "number" then p28.rollStart else VehicleKickflip.DEFAULTS.jumpV2RollStart,
            0,
            1
        ),
        rollSeconds = math.max(
            if typeof(p28.rollSeconds) == "number" then p28.rollSeconds else math.max(VehicleKickflip.DEFAULTS.jumpV2RollSeconds, 0.3),
            0.3
        ),
        total = 6.283185307179586 * math.max(p28.spins, 0),
        effectInfo = {
            rollDirection = p28.rollDirection,
            isDriver = isDriver
        }
    }
    local CFrame = engine.CFrame
    local LookVector = CFrame.LookVector
    local Unit = Vector3.new(0, 1, 0) - LookVector * LookVector.Y
    local angle

    if Unit.Magnitude < 0.2 then
        angle = nil
    else
        Unit = Unit.Unit

        local UpVector = CFrame.UpVector

        angle = math.atan2(Unit:Cross(UpVector):Dot(LookVector), (Unit:Dot(UpVector)))
    end

    t7.lastRawRoll = angle
    t7.tiresPoppedAt = model:GetAttribute("VehicleTiresLastPop") or 0

    local v24 = setmetatable(t7, t5)

    v24:_callSound(function()
        v24.sound = t1.new(engine)
    end)

    return v24
end

function t5:_callSound(p30)
    local ok, result = pcall(p30)

    if not ok then
        warn("[VehicleKickflip] sound: " .. tostring(result))
        self.sound = nil
    end
end

function t5:getCushionHeight(p32)
    local v25 = self.cushionAccel - 100

    if v25 <= 0 or p32 <= 25 then
        return self.cushionHeight
    end

    local v26 = (p32 ^ 2 - 625) / (2 * v25) * 1.15

    return math.max(self.cushionHeight, (math.min(v26, 60)))
end

function t5:getProgress()
    if self.total > 0 then
        return self.roll / self.total
    end

    return 1
end

function t5:_setPhase(phase)
    if self.phase == phase then
        return
    end

    self.phase = phase
    task.spawn(
        VehicleKickflipEffects.setThrusters,
        self.model,
        VehicleKickflip.getThrusterStates(phase, self.rollDirection),
        phase,
        self.effectInfo
    )
end

function t5:finish(p36)
    if self.isDone then
        return
    end

    self.isDone = true

    local sound = self.sound

    if sound then
        self:_callSound(function()
            if p36 then
                sound:land()
            else
                sound:cancel()
            end
        end)
    end

    self:_setPhase("Off")
end

function t5:update(p38)
    if self.isDone then
        return
    end

    local engine = self.engine

    if not engine.Parent
        or not self.model.Parent
        or (self.model:GetAttribute("VehicleTiresLastPop") or 0) > self.tiresPoppedAt then
        self:finish()

        return
    end

    self.elapsed += p38

    local CFrame = engine.CFrame
    local LookVector = CFrame.LookVector
    local Unit = Vector3.new(0, 1, 0) - LookVector * LookVector.Y
    local angle

    if Unit.Magnitude < 0.2 then
        angle = nil
    else
        Unit = Unit.Unit

        local UpVector = CFrame.UpVector

        angle = math.atan2(Unit:Cross(UpVector):Dot(LookVector), (Unit:Dot(UpVector)))
    end

    if angle and self.lastRawRoll then
        self.roll -= ((angle - self.lastRawRoll + 3.141592653589793) % 6.283185307179586 - 3.141592653589793) * self.rollDirection
    end

    self.lastRawRoll = angle or self.lastRawRoll

    if self:getProgress() >= 0.02 then
        self.isRolling = true
        self.rollStartedAt = self.rollStartedAt or self.elapsed - self.rollSeconds * t1.ROLL_SEEN_TIME
    end

    if self:getProgress() >= 0.97 and not self.isRollDone then
        self.isRollDone = true
        self.rollDoneAt = self.elapsed
    end

    local Y = engine.AssemblyLinearVelocity.Y
    local cushionHeight = self:getCushionHeight(-Y)
    local v27 = self.rideHeight + cushionHeight + 10
    local v28 = castDown(self.model, engine.Position, v27)

    self.clearance = if v28 then v28 - self.rideHeight else (1/0)

    if self.clearance > 3 then
        self.isAirborne = true
    end

    local isAirborne = self.isAirborne and self.elapsed > 0.3

    if isAirborne and not self.hasLandingEffect and Y < 0 and self.clearance <= 1.5 - Y * 0.12 then
        self.hasLandingEffect = true
        task.spawn(VehicleKickflipEffects.onLanded, self.model, -Y, self.effectInfo)
    end

    if isAirborne and self.clearance <= 1.5 then
        if not self.hasLandingEffect then
            local v29 = math.max(-math.min(self.lastVelocityY, Y), 0)

            self.hasLandingEffect = true
            task.spawn(VehicleKickflipEffects.onLanded, self.model, v29, self.effectInfo)
        end

        self:finish(true)

        return
    end

    self.lastVelocityY = Y

    if self.elapsed > 8 then
        self:finish()

        return
    end

    local phase

    if self.elapsed < 0.3 then
        phase = "Launch"
    elseif not self.isRolling then
        phase = "Rise"
    elseif not self.isRollDone then
        phase = if self:getProgress() < 0.5 then "SpinUp" else "SpinDown"
    elseif self.isCushioning or Y < 0 and self.clearance <= cushionHeight then
        self.isCushioning = true
        phase = "Cushion"
    elseif self.elapsed - self.rollDoneAt < 0.3 then
        phase = "SpinDown"
    else
        phase = "Level"
    end

    self:_setPhase(phase)

    local sound = self.sound

    if sound then
        self:_callSound(function()
            sound:update(self, p38)
        end)
    end
end

local v1

function VehicleKickflip.isActive(p39)
    return p39._kickflip ~= nil
end

function VehicleKickflip.isLocalActive()
    return v1 ~= nil and v1._kickflip ~= nil
end

function VehicleKickflip.tryStart(p40, p41)
    if not p40.JumpV2 or p40._kickflip or p40.Type ~= "Chassis" then
        return nil
    end

    local Model = p40.Model
    local part = Model and (Model:FindFirstChild("Engine") or Model.PrimaryPart)

    if not part then
        return nil
    end

    local CFrame = part.CFrame

    if CFrame.UpVector.Y < 0.7 then
        return nil
    end

    local config = VehicleKickflip.getConfig(p40)
    local AssemblyLinearVelocity = part.AssemblyLinearVelocity
    local v30 = SpeedometerUtils.sToH(SpeedometerUtils.studsToMi((math.abs((AssemblyLinearVelocity:Dot(CFrame.LookVector))))))

    if v30 < config.jumpV2MinMph then
        return nil
    end

    local v31 = castDown(Model, part.Position, (p40.Height or 3) * 2 + 2)

    if v31 then
        p40._kickflipRideHeight = v31
    else
        v31 = p40._kickflipRideHeight or p40.Height or 3
    end

    local rollDirection = if not (p41 > 0.5) and (p41 < -0.5 or config.jumpV2RollDirection < 0) then -1 else 1
    local launchSpeed = VehicleKickflip.getLaunchSpeed(config, v30)
    local t8 = {
        rollDirection = rollDirection,
        rideHeight = v31,
        spins = config.jumpV2Spins,
        cushionHeight = config.jumpV2CushionHeight,
        cushionAccel = config.jumpV2CushionAccel,
        rollStart = config.jumpV2RollStart,
        rollSeconds = math.max(config.jumpV2RollSeconds, 0.3)
    }

    v1 = p40
    p40._kickflip = {
        rollStartedAt = nil,
        config = config,
        tracker = t5.new(Model, t8, true),
        rollStartSpeed = launchSpeed * (1 - math.clamp(config.jumpV2RollStart, 0, 1)),
        rollSeconds = math.max(config.jumpV2RollSeconds, 0.3),
        hangGravity = math.clamp(config.jumpV2HangGravity, 0, 100),
        lenientUntil = VehicleKickflip.getLenientSeconds(p40) - 0.35
    }

    if p40.seatMaid then
        function p40.seatMaid._kickflip()
            VehicleKickflip.stop(p40)
        end
    end

    part:ApplyImpulse((Vector3.new(0, math.max(launchSpeed - AssemblyLinearVelocity.Y, 0) * part.AssemblyMass, 0)))
    VehicleKickflip.step(p40, 0)

    return {
        kickflip = true,
        rollDirection = rollDirection,
        rideHeight = v31
    }
end

function VehicleKickflip.stop(p42)
    local _kickflip = p42._kickflip

    if not _kickflip then
        return
    end

    p42._kickflip = nil

    if v1 == p42 then
        v1 = nil
    end

    _kickflip.tracker:finish()

    if p42.seatMaid then
        p42.seatMaid._kickflip = nil
    end

    local Rotate = p42.Rotate
    local engine = _kickflip.tracker.engine

    if Rotate and engine.Parent then
        Rotate.AngularVelocity = Vector3.new(0, 0, 0)
        Rotate.MaxTorque = Vector3.new(0, engine.AssemblyMass * 9.81 * 20 * 2, 0)
    end
end

local function level(p43, cframe, p44)
    local UpVector = cframe.UpVector
    local cross = UpVector:Cross(Vector3.new(0, 1, 0))
    local Magnitude = cross.Magnitude
    local angularVelocity = Vector3.new(0, 0, 0)

    if Magnitude > 0.0001 then
        local angle = math.atan2(Magnitude, UpVector.Y)

        angularVelocity = cross / Magnitude * math.min(angle * 6, 6)
    end

    p43.AngularVelocity = angularVelocity

    local v32 = p44 * 2

    p43.MaxTorque = Vector3.new(v32, v32, v32)
end

function VehicleKickflip.step(p45, p46)
    local _kickflip = p45._kickflip

    if not _kickflip then
        return
    end

    local tracker = _kickflip.tracker

    tracker:update(p46)

    if tracker.isDone then
        VehicleKickflip.stop(p45)

        return
    end

    local Rotate = p45.Rotate
    local engine = tracker.engine
    local CFrame = engine.CFrame
    local v33 = engine.AssemblyMass * 9.81 * 20
    local Y = engine.AssemblyLinearVelocity.Y

    if not _kickflip.rollStartedAt
        and not tracker.isRollDone
        and tracker.elapsed >= 0.3
        and Y <= _kickflip.rollStartSpeed then
        _kickflip.rollStartedAt = tracker.elapsed
        tracker.isRolling = true
        tracker.rollStartedAt = tracker.elapsed
    end

    if _kickflip.rollStartedAt and not tracker.isRollDone then
        local v34 = math.clamp((tracker.elapsed - _kickflip.rollStartedAt) / _kickflip.rollSeconds, 0, 1)
        local v35 = tracker.total * (v34 * v34 * v34 * (v34 * (v34 * 6 - 15) + 10))
        local v36 = tracker.total * (30 * v34 * v34 * (v34 - 1) * (v34 - 1)) / _kickflip.rollSeconds + (v35 - tracker.roll) * 10
        local v37 = math.clamp(v36, -6.25, 25)

        Rotate.AngularVelocity = CFrame.LookVector * (-tracker.rollDirection * v37)

        local v38 = v33 * _kickflip.config.jumpV2RollTorque

        Rotate.MaxTorque = Vector3.new(v38, v38, v38)

        if tracker.elapsed < _kickflip.lenientUntil then
            engine:ApplyImpulse((Vector3.new(0, (100 - _kickflip.hangGravity) * p46 * engine.AssemblyMass, 0)))
        end
    else
        local UpVector = CFrame.UpVector
        local cross = UpVector:Cross(Vector3.new(0, 1, 0))
        local Magnitude = cross.Magnitude
        local angularVelocity = Vector3.new(0, 0, 0)

        if Magnitude > 0.0001 then
            local angle = math.atan2(Magnitude, UpVector.Y)

            angularVelocity = cross / Magnitude * math.min(angle * 6, 6)
        end

        Rotate.AngularVelocity = angularVelocity

        local v39 = v33 * 2

        Rotate.MaxTorque = Vector3.new(v39, v39, v39)
    end

    local jumpV2CushionAccel = _kickflip.config.jumpV2CushionAccel

    if tracker.phase == "Cushion"
        and jumpV2CushionAccel > 0
        and (tracker.elapsed < _kickflip.lenientUntil or tracker.clearance <= 7) then
        local v40 = -Y

        if v40 > 25 then
            engine:ApplyImpulse((Vector3.new(0, math.min(jumpV2CushionAccel * p46, v40 - 25) * engine.AssemblyMass, 0)))
        end
    end
end

local t6 = {}

function VehicleKickflip.observe(p47, p48)
    if typeof(p47) ~= "Instance"
        or not p47.Parent
        or typeof(p48) ~= "table"
        or not (p47:FindFirstChild("Engine") or p47.PrimaryPart) then
        return
    end

    local v41 = t6[p47]

    if v41 then
        v41.connection:Disconnect()
        v41.tracker:finish()
    end

    local tracker = t5.new(p47, p48, false)
    local t9 = {
        tracker = tracker
    }

    t9.connection = RunService.Heartbeat:Connect(function(dt)
        tracker:update(dt)

        if tracker.isDone then
            t9.connection:Disconnect()

            if t6[p47] == t9 then
                t6[p47] = nil
            end
        end
    end)
    t6[p47] = t9
    tracker:update(0)
end

return VehicleKickflip
