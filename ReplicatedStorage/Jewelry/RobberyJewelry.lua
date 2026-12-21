local LocalPlayer = game:GetService("Players").LocalPlayer
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CamShaker = require(ReplicatedStorage.Game.CamShaker.CamShaker)
local UI = require(ReplicatedStorage.Module.UI)
local Audio = require(ReplicatedStorage.Std.Audio)
local Promise = require(ReplicatedStorage.Std.Promise)
local JewelryPunchHintSystem = require(script.Parent.JewelryPunchHintSystem)
local CircleAction = UI.CircleAction
local Event, em

local function PlaySound(parent, assetId)
    local Sound = Instance.new("Sound")

    Sound.SoundId = ("rbxassetid://%d"):format(assetId)
    Sound.Volume = 0.75
    Sound.Parent = parent
    Sound:Play()
    delay(1, function()
        game.Debris:AddItem(Sound, Sound.TimeLength)
    end)
end

local function AddedJewel(part)
    local t1 = {
        Name = "Grab Jewel",
        Timed = true,
        Duration = 3,
        Dist = 8,
        Part = part,
        Callback = function(_, p2)
            if p2 then
                -- decoded: "rt0ltpgv"
                Event:FireServer("r" .. ("pg2itl0ta"):sub(5, 8):reverse():reverse():reverse() .. "" .. "pgv", part.Name)
                Audio.ObjectLocal(LocalPlayer.PlayerGui, 6875006205, {
                    Volume = 0.4
                })
            end

            return true
        end
    }

    CircleAction.Add(t1, part)
end

local function AddedLaserButton(part)
    local t2 = {
        Name = "",
        Dist = 8,
        Part = part,
        Callback = function(_, p4)
            if p4 then
                -- decoded: "rt0ltpgv"
                Event:FireServer(
                    "r" .. ("ljhdl0tc6xm"):sub(5, 7):reverse():reverse():reverse() .. "" .. "" .. ("iiktx"):sub(4, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "pgv",
                    "LaserButton"
                )
            end

            return true
        end
    }

    CircleAction.Add(t2, part)
end

return {
    Init = function(p5)
        local Event2 = p5.Event
        local em2 = p5.em

        Event = Event2
        em = em2

        local Sound = Instance.new("Sound")

        Sound.SoundId = "rbxassetid://1837825257"
        Sound.Looped = true
        Sound.Volume = 0
        Sound.SoundGroup = game:GetService("SoundService").RobberyMusic
        Sound.Parent = LocalPlayer.PlayerGui

        local function FadeInSound()
            Sound:Play()
            Audio.FadeTo(Sound, 1, 2)
        end

        local function FadeOutSound()
            Audio.FadeTo(Sound, 0, 2)
            task.wait(2)
            Sound:Stop()
        end

        function em.kvgknfzg(p6)
            task.delay(0.2, function()
                p6.Transparency = 0.25
                TweenService:Create(
                    p6,
                    TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false),
                    {
                        Transparency = 0.4
                    }
                ):Play()
            end)
        end

        function em.f1wknqs6(p7, p8)
            PlaySound(LocalPlayer, 1837831244)
            delay(1, function()
                PlaySound(LocalPlayer, 1843025542)
            end)
            spawn(FadeInSound)

            if not p7 then
                return
            end

            for _, value in p8 do
                value.CanCollide = true
                task.delay(2, function()
                    value.CanCollide = false
                end)
            end

            local CurrentCamera = workspace.CurrentCamera
            local CFrame = CurrentCamera.CFrame
            local camShaker = CamShaker.new(Enum.RenderPriority.Camera.Value + 2, function(p9)
                CFrame = CurrentCamera.CFrame
                CurrentCamera.CFrame *= p9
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

        function em.de3t6yhs()
            spawn(FadeOutSound)
        end

        for _, robberyJewelryJewel in next, CollectionService:GetTagged("RobberyJewelryJewel") do
            if robberyJewelryJewel:GetAttribute("LaserButton") then
                AddedLaserButton(robberyJewelryJewel)
            else
                AddedJewel(robberyJewelryJewel)
            end
        end

        CollectionService:GetInstanceAddedSignal("RobberyJewelryJewel"):Connect(function(robberyJewelryJewel)
            if robberyJewelryJewel:GetAttribute("LaserButton") then
                AddedLaserButton(robberyJewelryJewel)
            else
                AddedJewel(robberyJewelryJewel)
            end
        end)
        CollectionService:GetInstanceRemovedSignal("RobberyJewelryJewel"):Connect(CircleAction.Remove)
        task.spawn(JewelryPunchHintSystem.init)
    end
}
