local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local Binder = require(ReplicatedStorage.Std.Binder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local UI = require(ReplicatedStorage.Module.UI)
local Notification = require(ReplicatedStorage.Game.Notification)
local CircleAction = UI.CircleAction
local store = require(ReplicatedStorage.App.store)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local CasinoRobberyConsts = require(script.Parent.CasinoRobberyConsts)
local CasinoRobberyService = {}

function CasinoRobberyService.init()
    CasinoRobberyService.setupCollect()
    CasinoRobberyService.setupComputers()
    CasinoRobberyService.setupRobberyDoor()
    CasinoRobberyService.setupMusic()
    CasinoRobberyService.setupAlarm()
end

function CasinoRobberyService.setupCollect()
    Binder.new(CasinoRobberyConsts.LOOT_TAG_NAME, function(model)
        local maid = Maid.new()

        local function action(_, p2)
            if p2 then
                model:FindFirstChild(CasinoRobberyConsts.LOOT_COLLECT_REMOTE_NAME):FireServer()

                return true
            end
        end

        local PrimaryPart

        if model:IsA("Model") then
            RxInstanceUtils.yieldForProperty(model, "PrimaryPart")
            PrimaryPart = model.PrimaryPart
        elseif model:IsA("BasePart") then
            PrimaryPart = model
        else
            error("Invalid ClassName for Casino Collect obj")
        end

        local t1 = {
            Name = "Collect",
            NoRay = true,
            Timed = true,
            Duration = 0.5,
            Dist = 8,
            Part = PrimaryPart,
            Callback = action
        }

        CircleAction.Add(t1, PrimaryPart)
        maid:GiveTask(function()
            CircleAction.Remove(PrimaryPart)
        end)

        return maid
    end):Start()
end

function CasinoRobberyService.setupComputers()
    Binder.new(CasinoRobberyConsts.COMPUTER_TAG_NAME, function(model)
        RxInstanceUtils.yieldForProperty(model, "PrimaryPart")

        local maid = Maid.new()

        local function action(_, p4)
            if p4 then
                model:FindFirstChild(CasinoRobberyConsts.COMPUTER_HACK_REMOTE_NAME):FireServer()

                return true
            end
        end

        local PrimaryPart = model.PrimaryPart
        local t2 = {
            Name = "Hack",
            NoRay = true,
            Timed = true,
            Duration = 0.5,
            Dist = 8,
            Part = PrimaryPart,
            Callback = action
        }

        local function update()
            t2.Enabled = model:GetAttribute("ComputerActive") == true

            local name = "Hack"
            local timed = false

            if model:GetAttribute("ShowDisableSecurityPrompt") == true then
                name = "Disable Vault Security"
                timed = true
            end

            t2.Name = name
            t2.Timed = timed
        end

        t2.Enabled = model:GetAttribute("ComputerActive") == true

        local name = "Hack"
        local timed = false

        if model:GetAttribute("ShowDisableSecurityPrompt") == true then
            name = "Disable Vault Security"
            timed = true
        end

        t2.Name = name
        t2.Timed = timed
        maid:GiveTask(model:GetAttributeChangedSignal("ComputerActive"):Connect(update))
        maid:GiveTask(model:GetAttributeChangedSignal("ShowDisableSecurityPrompt"):Connect(update))
        CircleAction.Add(t2, PrimaryPart)
        maid:GiveTask(function()
            CircleAction.Remove(PrimaryPart)
        end)

        return maid
    end):Start()
end

function CasinoRobberyService.setupRobberyDoor()
    Binder.new(CasinoRobberyConsts.KEYPAD_TAG_NAME, function(part)
        local maid = Maid.new()

        local function action(_, p6)
            local open = workspace:FindFirstChild(CasinoRobberyConsts.WORKSPACE_MODEL_NAME):GetAttribute(CasinoRobberyConsts.OPEN_ATTR_NAME) == true
            local v1 = PlayerUtils.getTeamId(Players.LocalPlayer) == Settings.EnumTeam.Police

            if not open then
                Notification.new({
                    Text = "Wait for the Crown Jewel to open..."
                })

                return false
            end

            if p6 then
                local keypadSubmitRemote = part:FindFirstChild(CasinoRobberyConsts.KEYPAD_SUBMIT_REMOTE_NAME)

                if v1 then
                    keypadSubmitRemote:FireServer(true)

                    return
                end

                store:dispatch({
                    type = "setCasinoKeypadVisible",
                    visible = true
                })
                store:dispatch({
                    type = "setCasinoKeypadCallback",
                    callback = function(p7)
                        keypadSubmitRemote:FireServer(p7)
                    end
                })

                return true
            end
        end

        local t3 = {
            Name = "Open Keypad",
            Dist = 8,
            Part = part,
            ValidRoot = part.Parent,
            Callback = action
        }

        CircleAction.Add(t3, part)
        maid:GiveTask(function()
            CircleAction.Remove(part)
        end)

        return maid
    end):Start()
end

function CasinoRobberyService.setupMusic()
    local sound, v2

    Players.LocalPlayer:GetAttributeChangedSignal(CasinoRobberyConsts.ROBBERY_MUSIC_PLAYING_ATTR_NAME):Connect(function()
        local robberyMusicPlaying = Players.LocalPlayer:GetAttribute(CasinoRobberyConsts.ROBBERY_MUSIC_PLAYING_ATTR_NAME)

        if v2 then
            v2:cancel()
            v2 = nil
        end

        if sound then
            local v3 = sound

            sound = nil
            Audio.promiseFadeTo(v3, 0, 3):finally(function()
                v3:Destroy()
            end)
        end

        if robberyMusicPlaying then
            sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 1837987527, {
                Looped = true,
                Volume = 0
            })
            sound.Name = "CasinoMusic"
            sound.SoundGroup = game:GetService("SoundService").RobberyMusic
            v2 = Audio.promiseFadeTo(sound, 0.5, 3):finally(function()
                v2 = nil
            end)
        end
    end)
end

function CasinoRobberyService.setupAlarm()
    Binder.new("CasinoTriggerAlarm", function(p8)
        local maid = Maid.new()
        local lastTime = 0

        maid:GiveTask(p8.Touched:Connect(function(hit)
            if hit:IsDescendantOf(Players.LocalPlayer.Character) then
                local now = os.clock()

                if now - lastTime < 0.3 then
                    return
                end

                lastTime = now
                ReplicatedStorage:FindFirstChild(CasinoRobberyConsts.TRIGGER_ALARM_REMOTE_NAME):FireServer()
            end
        end))

        return maid
    end):Start()
end

return CasinoRobberyService
