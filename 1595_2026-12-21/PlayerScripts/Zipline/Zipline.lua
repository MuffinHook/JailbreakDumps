local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Audio = require(ReplicatedStorage.Std.Audio)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local ZiplineConsts = require(ReplicatedStorage.Zipline.ZiplineConsts)
local v1, tween

CharacterUtils.observeLocalCharacterAdded(function(instance, maid)
    maid:GiveTask(RxInstanceUtils.observeAttribute(instance, ZiplineConsts.OnZiplineAttrName, function(p1, maid)
        if p1 == true and instance:FindFirstChild("Head") then
            workspace.CurrentCamera.CameraSubject = instance.Head
            tween = TweenService:Create(
                workspace.CurrentCamera,
                TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
                {
                    FieldOfView = 90
                }
            )
            tween:Play()

            local sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 114263747201737, {
                Looped = true,
                Volume = 0
            })

            v1 = Audio.promiseFadeTo(sound, 1.5, 0.5):finally(function()
                v1 = nil
            end)
            maid:GiveTask(function()
                workspace.CurrentCamera.CameraSubject = instance.Humanoid

                if v1 then
                    v1:cancel()
                    v1 = nil
                end

                if tween then
                    tween:Cancel()
                    tween = nil
                end

                tween = TweenService:Create(
                    workspace.CurrentCamera,
                    TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
                    {
                        FieldOfView = 70
                    }
                )
                tween:Play()
                Audio.promiseFadeTo(sound, 0, 0.4):finally(function()
                    sound:Destroy()
                end)
            end)
        end
    end))
end)
