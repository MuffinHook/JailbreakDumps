local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local UI = require(ReplicatedStorage.Module.UI)
local Settings = require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local CircleAction = UI.CircleAction
local SmallStoreConsts = require(ReplicatedStorage.SmallStore.SmallStoreConsts)
local Binder = require(ReplicatedStorage.Std.Binder)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local LocalPlayer = Players.LocalPlayer
local t1 = {}

local function loadAnimations(maid, humanoid)
    local animations = {}

    for key, value in SmallStoreConsts.NPC_ANIMATIONS do
        local Animation = Instance.new("Animation")

        Animation.AnimationId = "rbxassetid://" .. value

        local track = humanoid:LoadAnimation(Animation)

        maid:GiveTask(function()
            track:Stop(0)
            track:Destroy()
        end)
        animations[key] = track
    end

    return animations
end

local Animation = Instance.new("Animation")

Animation.AnimationId = "rbxassetid://" .. SmallStoreConsts.THREAT_ANIMATION

local function newStore(p1)
    local maid = Maid.new()
    local remote

    maid:GivePromise(waitForChild(p1, SmallStoreConsts.ROB_REMOTE_NAME):andThen(function(p2)
        remote = p2
    end))

    local track, humanoid

    local function action(_, p4)
        if remote then
            remote:FireServer(not p4 or "Rob")
        end

        if not p4 then
            local humanoid2 = CharacterUtils.getHumanoid(LocalPlayer.Character)

            if humanoid2 and (not track or humanoid ~= humanoid2) then
                track = humanoid2:LoadAnimation(Animation)
                humanoid = humanoid2
                print("created")
            end

            if track and humanoid and humanoid.Parent then
                track:Play(0.5)
            end
        end

        return true
    end

    local function release()
        if remote then
            remote:FireServer(false)
        end

        if track then
            track:Stop(0.5)
        end
    end

    maid:GivePromise(waitForChild(p1, "Prompt"):andThen(function(part)
        local t2 = {
            Name = "Rob",
            Timed = true,
            Dist = 8,
            Part = part,
            Duration = SmallStoreConsts.HOLD_DURATION,
            Callback = action,
            ReleaseCallback = release
        }

        local function update()
            t2.Enabled = RobberyUtils.getStatus(p1) ~= RobberyConsts.ENUM_STATUS.CLOSED
                and GameUtil.Team ~= Settings.EnumTeam.Police
        end

        t2.Enabled = RobberyUtils.getStatus(p1) ~= RobberyConsts.ENUM_STATUS.CLOSED
            and GameUtil.Team ~= Settings.EnumTeam.Police
        t1[p1] = update
        maid:GiveTask(function()
            t1[p1] = nil
        end)
        maid:GiveTask(CircleAction.Add(t2, part))
    end))
    maid:GivePromise(waitForChild(p1, SmallStoreConsts.NPC_NAME):andThen(function(character)
        local animations = loadAnimations(maid, (character:FindFirstChild("Humanoid")))

        maid:GiveTask(RxInstanceUtils.observeAttribute(character, SmallStoreConsts.NPC_STATE_ATTR_NAME, function(p5, maid)
            if not p5 then
                return
            end

            local animation = animations[SmallStoreConsts.NPC_STATE:GetValueFromEnum(p5)]

            animation:Play(0.5)
            maid:GiveTask(function()
                animation:Stop(0.5)
            end)

            if p5 == SmallStoreConsts.NPC_STATE.Sleep then
                local SleepEmitter = character:FindFirstChild("SleepEmitter", true)

                if SleepEmitter then
                    SleepEmitter.Enabled = true
                    maid:GiveTask(function()
                        SleepEmitter.Enabled = false
                    end)
                end
            end
        end))
    end))

    local function updateRobbery()
        RobberyUtils.getStatus(p1)
        local v2 = t1[p1]

        if v2 then
            v2()
        end
    end

    RobberyUtils.getStatus(p1)
    local v1 = t1[p1]

    if v1 then
        v1()
    end

    maid:GiveTask(RobberyUtils.getStatusChangedSignal(p1):Connect(updateRobbery))

    return maid
end

local function updateTeam()
    for _, value in t1 do
        value()
    end
end

for _, value in t1 do
    value()
end

GameUtil.OnTeamChanged:Connect(updateTeam)
Binder.new(SmallStoreConsts.SMALL_STORE_TAG, newStore):Start()
