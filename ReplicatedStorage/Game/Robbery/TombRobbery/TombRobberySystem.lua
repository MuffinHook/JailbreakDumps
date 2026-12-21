local LocalPlayer = game:GetService("Players").LocalPlayer
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Promise = require(ReplicatedStorage.Std.Promise)
local Audio = require(ReplicatedStorage.Std.Audio)
local Binder = require(ReplicatedStorage.Std.Binder)
local CartSystem = require(ReplicatedStorage.Game.Cart.CartSystem)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local TombRobberyConsts = require(script.Parent.TombRobberyConsts)
local Event
local TombRobberySystem = {}

function TombRobberySystem.init(p1)
    Event = p1.Event

    local sound, sound2, v1, v2

    local function playMusic()
        if v2 then
            v2:cancel()
            v2 = nil
        end

        if not sound then
            sound = Audio.ObjectLocal(LocalPlayer.PlayerGui, 9062816634, {
                Looped = true,
                Volume = 0
            })
            sound.SoundGroup = SoundService.RobberyMusic
        end

        if not sound2 then
            sound2 = Audio.ObjectLocal(LocalPlayer.PlayerGui, 9062816122, {
                Looped = true,
                Volume = 0
            })
            sound2.SoundGroup = SoundService.RobberyMusic
        end

        v2 = Promise.all({
            Audio.promiseFadeTo(sound, if v1 then 1 else 0, 3),
            Audio.promiseFadeTo(sound2, if not v1 then 1 else 0, 3)
        }):andThen(function()
            v2 = nil
        end)
    end

    local function stopMusic()
        if v2 then
            v2:cancel()
            v2 = nil
        end

        v2 = Promise.all({
            Audio.promiseFadeTo(sound, 0, 1):andThen(function()
                sound:Destroy()
                sound = nil
            end),
            Audio.promiseFadeTo(sound2, 0, 1):andThen(function()
                sound2:Destroy()
                sound2 = nil
            end)
        }):andThen(function()
            v2 = nil
        end)
    end

    local function changeTrack()
        if not sound or not sound2 then
            return
        end

        if v2 then
            v2:await()
        end

        if sound and sound2 then
            v2 = Promise.all({
                Audio.promiseFadeTo(sound, if v1 then 1 else 0, 2),
                Audio.promiseFadeTo(sound2, if not v1 then 1 else 0, 2)
            }):andThen(function()
                v2 = nil
            end)
        end
    end

    waitForChild(LocalPlayer.PlayerGui, TombRobberyConsts.MUSIC_ENABLED_VALUE_NAME):andThen(function(p2)
        p2.Changed:Connect(function(p3)
            if p3 then
                playMusic()
            else
                stopMusic()
            end
        end)

        if p2.Value then
            playMusic()
        end
    end)
    waitForChild(LocalPlayer.PlayerGui, TombRobberyConsts.MUSIC_TRACK_VALUE_NAME):andThen(function(p4)
        p4.Changed:Connect(function(p5)
            v1 = p5
            changeTrack()
        end)
        v1 = p4.Value
        changeTrack()
    end)

    local function hookCharacter(character)
        local Humanoid = character:WaitForChild("Humanoid")
        local CartDuckAnimation = ReplicatedStorage.Resource.CartDuckAnimation
        local track = Humanoid:LoadAnimation(CartDuckAnimation)

        TombRobberySystem._duckTrack = track

        local connection

        connection = Humanoid.Died:Connect(function()
            connection:Disconnect()
            track:Destroy()
            TombRobberySystem._duckTrack = nil
        end)
    end

    if LocalPlayer.Character then
        hookCharacter(LocalPlayer.Character)
    end

    LocalPlayer.CharacterAdded:Connect(hookCharacter)
    TombRobberySystem.setupSpikes()
    TombRobberySystem.setupGems()
    TombRobberySystem.setupWood()
    TombRobberySystem.setupBranches()
end

function TombRobberySystem.setupSpikes()
    local n1 = 0

    Binder.new(TombRobberyConsts.SPIKE_TAG_NAME, function(p6)
        RxInstanceUtils.yieldForProperty(p6, "PrimaryPart")

        local innerModel = DoorUtils.getInnerModel(p6)

        RxInstanceUtils.yieldForProperty(innerModel, "PrimaryPart")

        local maid = Maid.new()
        local lastTime = 0

        innerModel.PrimaryPart.Touched:Connect(function(hit)
            if hit.Parent ~= LocalPlayer.Character
                or (hit.Position - LocalPlayer.Character.PrimaryPart.Position).Magnitude > 32 then
                return
            end

            local now = os.clock()

            if now - lastTime > 1 and now - n1 > 0.5 then
                lastTime = now
                n1 = now
                -- decoded: "ko2maboo"
                Event:FireServer(
                    "k" .. ("qs2ojso"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("ubams"):sub(2, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "oo",
                    36,
                    "Spikes"
                )
            end
        end)
        DoorUtils.getDoorOpenChangedSignal(p6):Connect(function()
            if DoorUtils.getOpen(p6) then
                lastTime = 0
            end
        end)

        return maid
    end):Start()
end

function TombRobberySystem.setupGems()
    Binder.new(TombRobberyConsts.GEM_TAG_NAME, function(model)
        RxInstanceUtils.yieldForProperty(model, "PrimaryPart")

        local maid = Maid.new()

        local function action(_, p8)
            if p8 then
                local gemCollectRemote = model:FindFirstChild(TombRobberyConsts.GEM_COLLECT_REMOTE_NAME)

                assert(gemCollectRemote)
                gemCollectRemote:FireServer()

                return true
            end
        end

        local function preUpdateFun(p9)
            p9.Enabled = p9.Part.Transparency < 0.999
        end

        local PrimaryPart = model.PrimaryPart
        local t1 = {
            Name = "Collect",
            NoRay = true,
            Timed = false,
            Dist = 8,
            PreUpdatePeriod = 0.5,
            Part = PrimaryPart,
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t1, PrimaryPart)
        maid:GiveTask(function()
            CircleAction.Remove(PrimaryPart)
        end)

        return maid
    end):Start()
end

function TombRobberySystem.duck()
    local _duckTrack = TombRobberySystem._duckTrack

    if not _duckTrack then
        return
    end

    if TombRobberySystem._duckPromise then
        TombRobberySystem._duckPromise:cancel()
        TombRobberySystem._duckPromise = nil
    end

    _duckTrack:Play()
    TombRobberySystem._duckPromise = Promise.delay(2):andThen(function()
        _duckTrack:Stop()
        TombRobberySystem._duckPromise = nil
    end)
end

local function preUpdateFun(p10)
    local ignoreOverride = {}

    if LocalPlayer.Character then
        table.insert(ignoreOverride, LocalPlayer.Character)

        local cart = CartSystem.getCartForCharacter(LocalPlayer.Character)

        if cart then
            table.insert(ignoreOverride, cart._obj)
        end
    end

    p10.IgnoreOverride = ignoreOverride
end

local function duckPreUpdateFun(p11)
    local ignoreOverride = {}

    if LocalPlayer.Character then
        table.insert(ignoreOverride, LocalPlayer.Character)

        local cart = CartSystem.getCartForCharacter(LocalPlayer.Character)

        if cart then
            table.insert(ignoreOverride, cart._obj)
        end
    end

    p11.IgnoreOverride = ignoreOverride
    p11.Enabled = LocalPlayer.Character
        and CartSystem.getCartForCharacter(LocalPlayer.Character) ~= nil
        and not p11._duckOnCooldown
end

function TombRobberySystem.setupWood()
    Binder.new(TombRobberyConsts.WOOD_TAG_NAME, function(part)
        local maid = Maid.new()
        local t2 = {
            Name = "Duck",
            NoRay = true,
            Timed = false,
            Dist = 36,
            Enabled = false,
            PreUpdatePeriod = 0.2,
            Part = part,
            Callback = function(p12, p13)
                if p13 then
                    TombRobberySystem.duck()
                    p12._duckOnCooldown = true
                    Promise.delay(2):andThen(function()
                        p12._duckOnCooldown = false
                    end)

                    return true
                end
            end,
            PreUpdateFun = duckPreUpdateFun
        }

        CircleAction.Add(t2, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)

        local lastTime = 0

        maid:GiveTask(part.Touched:Connect(function(hit)
            if not hit:IsDescendantOf(LocalPlayer.Character)
                or (hit.Position - LocalPlayer.Character.PrimaryPart.Position).Magnitude > 32 then
                return
            end

            local now = os.clock()

            if now - lastTime < 10 then
                return
            end

            lastTime = now

            if TombRobberySystem._duckTrack and not TombRobberySystem._duckTrack.IsPlaying then
                -- decoded: "ko2maboo"
                Event:FireServer(
                    "k" .. ("qqgogv8"):sub(4, 4):reverse() .. "" .. "" .. ("jbobam2ggv"):sub(3, 7):reverse():reverse():reverse() .. "" .. "o",
                    30,
                    "Duck"
                )
                Audio.ObjectLocal(part, 6875020869, {
                    Volume = 0.6,
                    RollOffMaxDistance = 64
                })
            else
                Audio.ObjectLocal(part, 3772601178, {
                    Volume = 0.2,
                    RollOffMaxDistance = 64
                })
            end
        end))

        return maid
    end):Start()
end

function TombRobberySystem.setupBranches()
    Binder.new(TombRobberyConsts.BRANCH_SWITCH_TAG_NAME, function(model)
        local maid = Maid.new()

        local function action(_, p15)
            if p15 then
                model:WaitForChild(TombRobberyConsts.BRANCH_SWITCH_REMOTE_NAME):FireServer()

                return true
            end
        end

        local t3 = {
            Name = "Switch",
            Dist = 80,
            PreUpdatePeriod = 0.2,
            Part = model.PrimaryPart,
            ValidRoot = model.Parent,
            Callback = action,
            PreUpdateFun = preUpdateFun
        }

        CircleAction.Add(t3, model)
        maid:GiveTask(function()
            CircleAction.Remove(model)
        end)

        return maid
    end):Start()
end

return TombRobberySystem
