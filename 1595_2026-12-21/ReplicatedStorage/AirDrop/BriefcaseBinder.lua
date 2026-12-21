local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
require(ReplicatedStorage.Std.Audio)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Binder = require(ReplicatedStorage.Std.Binder)
local Roact = require(ReplicatedStorage.Roact)
local Interval = require(ReplicatedStorage.Std.Interval)
local createElement = Roact.createElement
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local BriefcaseConsts = require(ReplicatedStorage.AirDrop.BriefcaseConsts)
local BriefcaseUtils = require(ReplicatedStorage.AirDrop.BriefcaseUtils)
local BriefcaseDisplay = require(ReplicatedStorage.AirDrop.UI.BriefcaseDisplay)
local AirDropUtils = require(ReplicatedStorage.AirDrop.AirDropUtils)
local t1 = { 9238451278, 9238451797, 9238452703, 9238452956, 9238453431, 9238453749 }
local BriefcaseBinder = {}

BriefcaseBinder.__index = BriefcaseBinder
setmetatable(BriefcaseBinder, BaseObject)

function BriefcaseBinder.new(instance)
    local self = BaseObject.new(instance)

    setmetatable(self, BriefcaseBinder)
    self.maid:GiveTask(RxInstanceUtils.observeAttribute(instance, BriefcaseConsts.BORN_AT_ATTR_NAME, function(startTime, _)
        if startTime then
            self.maid.updatePositionThread = RunService.Heartbeat:Connect(function()
                self:_update(startTime)
            end)
        end
    end))

    local function pressCallback(p2, p3)
        self:_pressed(p2, p3)

        if p3 then
            return self:_collect()
        end
    end

    local function releaseCallback(p4, p5)
        self:_released(p4, p5)
    end

    local function whilePressedUpdate(p6)
        local v1 = math.ceil(p6 * #t1)

        for _, descendant in ipairs(instance:FindFirstChild("Walls"):GetDescendants()) do
            if descendant:IsA("Decal") then
                if t1[v1] then
                    descendant.Texture = ("rbxassetid://%d"):format(t1[v1])
                else
                    descendant.Texture = ""
                end
            end
        end
    end

    local function getCurrentAccumulation()
        return self.obj:GetAttribute(BriefcaseConsts.BRIEFCASE_PRESS_DURATION_ACCUMULATION_ATTRIBUTE_NAME)
    end

    local openDuration = BriefcaseUtils.getOpenDuration(self.obj)

    assert(openDuration, "No opening duration for this briefcase")

    local t2 = {
        Name = "Open Crate",
        Timed = true,
        Dist = 10,
        Duration = openDuration,
        Callback = pressCallback,
        ReleaseCallback = releaseCallback,
        GetAccumulation = getCurrentAccumulation,
        WhilePressedUpdate = whilePressedUpdate
    }

    local function onCollectedChanged()
        if self:GetCollected() then
            t2.Enabled = false
            instance:FindFirstChild("Particles"):FindFirstChild("Dust").Enabled = true
            instance:FindFirstChild("Particles"):FindFirstChild("Planks").Enabled = true

            local function onFinished()
                instance:FindFirstChild("Particles"):FindFirstChild("Dust").Enabled = false
                instance:FindFirstChild("Particles"):FindFirstChild("Planks").Enabled = false
            end

            local startTime = os.clock()
            local connection

            connection = RunService.Heartbeat:Connect(function()
                local elapsed = os.clock() - startTime

                if elapsed > 0.4 then
                    elapsed = 0.4
                    connection:Disconnect()
                    connection = nil
                    instance:FindFirstChild("Particles"):FindFirstChild("Dust").Enabled = false
                    instance:FindFirstChild("Particles"):FindFirstChild("Planks").Enabled = false
                end

                local transparency = elapsed / 0.4

                instance:FindFirstChild("Particles").Transparency = transparency
            end)
        end
    end

    onCollectedChanged()
    self.maid:GiveTask(self:GetCollectedChangedSignal():Connect(onCollectedChanged))

    local function onLandedChanged()
        if self:GetLanded() then
            self.maid.updatePositionThread = nil
            t2.Part = self.obj.PrimaryPart
            t2.ValidRoot = self.obj
            self.maid:GiveTask(CircleAction.Add(t2, self.obj))
            self:_update(instance:GetAttribute(BriefcaseConsts.BORN_AT_ATTR_NAME))
            self.maid:GiveTask(RunService.Heartbeat:Connect(function()
                local Enabled = t2.Enabled
                local enabled = not AirDropUtils.getPlayerIsInAmbulanceStretcher(Players.LocalPlayer)

                if Enabled ~= enabled then
                    t2.Enabled = enabled
                end
            end))

            local Chute = instance:FindFirstChild("Chute")
            local startTime = os.clock()
            local connection

            connection = RunService.Heartbeat:Connect(function()
                local elapsed = os.clock() - startTime

                if elapsed > 1 then
                    elapsed = 1
                    connection:Disconnect()
                    connection = nil
                end

                local alpha = elapsed / 1

                if not Chute then
                    Chute = instance:FindFirstChild("Chute")
                end

                if Chute then
                    Chute.Transparency = alpha * 0.75
                end
            end)
        end
    end

    onLandedChanged()
    self.maid:GiveTask(self:GetLandedChangedSignal():Connect(onLandedChanged))
    self.maid:GivePromise(Promise.all({
        RxInstanceUtils.waitForChild(instance, "RarityProbsDisplay"),
        RxInstanceUtils.waitForChild(instance, BriefcaseConsts.BRIEFCASE_RARITY_PROBABILITIES_FOLDER_NAME),
        RxInstanceUtils.waitForChild(instance, BriefcaseConsts.RELEASE_REMOTE_NAME),
        RxInstanceUtils.waitForChild(instance, BriefcaseConsts.HOLD_UPDATE_REMOTE_NAME)
    }):andThen(function(p7)
        local adornee = p7[1]
        local probsFolder = p7[2]
        local remote = p7[3]
        local v2 = p7[4]
        local element = createElement("SurfaceGui", {
            ResetOnSpawn = false,
            PixelsPerStud = 16,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
            Adornee = adornee,
            Face = Enum.NormalId.Front
        }, {
            Display = createElement(BriefcaseDisplay, {
                probsFolder = probsFolder
            })
        })
        local BriefcaseGui = Roact.mount(element, Players.LocalPlayer.PlayerGui, "BriefcaseGui")

        self.maid:GiveTask(function()
            Roact.unmount(BriefcaseGui)
        end)
        self.maid:GiveTask(remote.OnClientEvent:Connect(function()
            if t2.Pressed then
                t2.ForceRelease = true
            end
        end))
        self.maid:GiveTask(Interval.every(0.3333333333333333):Connect(function()
            if t2.Pressed then
                v2:FireServer()
            end
        end))
    end))

    return self
end

function BriefcaseBinder._collect(self)
    self.obj:FindFirstChild(BriefcaseConsts.COLLECT_REMOTE_NAME):FireServer()

    return true
end

function BriefcaseBinder._pressed(self, _, p11)
    self.obj:FindFirstChild(BriefcaseConsts.PRESS_REMOTE_NAME):FireServer(p11)

    return true
end

function BriefcaseBinder._released(self, _, p14)
    self.obj:FindFirstChild(BriefcaseConsts.RELEASE_REMOTE_NAME):FireServer(p14)

    return true
end

function BriefcaseBinder._update(self, startTime)
    local elapsed = workspace:GetServerTimeNow() - startTime
    local Duration = self:GetDuration()

    if Duration < elapsed then
        elapsed = Duration
    end

    if not self.obj.PrimaryPart then
        return
    end

    local _CFrame = self:GetCFrameAt(elapsed)

    self.obj:PivotTo(_CFrame * CFrame.new(0, self.obj.PrimaryPart.Size.Y * 0.5, 0))
end

function BriefcaseBinder.SetOrigin(self, origin)
    return BriefcaseUtils.setOrigin(self.obj, origin)
end

function BriefcaseBinder.GetOrigin(self)
    return BriefcaseUtils.getOrigin(self.obj)
end

function BriefcaseBinder.SetTarget(self, target)
    return BriefcaseUtils.setTarget(self.obj, target)
end

function BriefcaseBinder.GetTarget(self)
    return BriefcaseUtils.getTarget(self.obj)
end

function BriefcaseBinder.SetTargetNormal(self, targetNormal)
    return BriefcaseUtils.setTargetNormal(self.obj, targetNormal)
end

function BriefcaseBinder.GetTargetNormal(self)
    return BriefcaseUtils.getTargetNormal(self.obj)
end

function BriefcaseBinder.SetSpeed(self, speed)
    return BriefcaseUtils.setSpeed(self.obj, speed)
end

function BriefcaseBinder.GetSpeed(self)
    return BriefcaseUtils.getSpeed(self.obj)
end

function BriefcaseBinder.SetBornAt(self, bornAt)
    return BriefcaseUtils.setBornAt(self.obj, bornAt)
end

function BriefcaseBinder.GetBornAt(self)
    return BriefcaseUtils.getBornAt(self.obj)
end

function BriefcaseBinder.SetLanded(self, landed)
    return BriefcaseUtils.setLanded(self.obj, landed)
end

function BriefcaseBinder.GetLanded(self)
    return BriefcaseUtils.getLanded(self.obj)
end

function BriefcaseBinder.GetLandedChangedSignal(self)
    return BriefcaseUtils.getLandedChangedSignal(self.obj)
end

function BriefcaseBinder.SetLandedTime(self, landedTime)
    return BriefcaseUtils.setLandedTime(self.obj, landedTime)
end

function BriefcaseBinder.GetLandedTime(self)
    return BriefcaseUtils.getLandedTime(self.obj)
end

function BriefcaseBinder.SetRarityProbabilities(self, rarityProbabilities)
    return BriefcaseUtils.setRarityProbabilities(self.obj, rarityProbabilities)
end

function BriefcaseBinder.GetRarityProbabilities(self)
    return BriefcaseUtils.getRarityProbabilities(self.obj)
end

function BriefcaseBinder.GetCollected(self)
    return BriefcaseUtils.getCollected(self.obj)
end

function BriefcaseBinder.SetCollected(self, collected)
    return BriefcaseUtils.setCollected(self.obj, collected)
end

function BriefcaseBinder.GetCollectedChangedSignal(self)
    return BriefcaseUtils.getCollectedChangedSignal(self.obj)
end

function BriefcaseBinder.GetDuration(self)
    local Origin = self:GetOrigin()
    local Target = self:GetTarget()
    local Speed = self:GetSpeed()

    assert(Speed > 0, "speed must be > 0")

    return (Target - Origin).Magnitude / Speed
end

function BriefcaseBinder.GetPositionAt(self, p38)
    local Origin = self:GetOrigin()

    if not Origin then
        return
    end

    local Target = self:GetTarget()

    if not Target then
        return
    end

    local Duration = self:GetDuration()

    return BriefcaseUtils.getPositionAt(p38, Origin, Target, Duration)
end

function BriefcaseBinder.GetCFrameAt(self, elapsed)
    local Origin = self:GetOrigin()

    if not Origin then
        return
    end

    local Target = self:GetTarget()

    if not Target then
        return
    end

    local TargetNormal = self:GetTargetNormal()

    if not TargetNormal then
        return
    end

    local Duration = self:GetDuration()

    return BriefcaseUtils.getCFrameAt(elapsed, Origin, Target, TargetNormal, Duration)
end

return Binder.new(BriefcaseConsts.TAG_NAME, BriefcaseBinder)
