local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local NightclubService = {}

function NightclubService.init()
    local sound, v1

    Players.LocalPlayer:GetAttributeChangedSignal("NightclubMusicPlaying"):Connect(function()
        if v1 then
            v1:cancel()
            v1 = nil
        end

        if sound then
            local v2 = sound

            sound = nil
            Audio.promiseFadeTo(v2, 0, 3):finally(function()
                v2:Destroy()
            end)
        end

        if NightclubService.isMusicPlaying() then
            sound = Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 1839822990, {
                Looped = true,
                Volume = 0
            })
            sound.SoundGroup = game:GetService("SoundService"):FindFirstChild("RobberyMusic")
            sound.Name = "ClubMusic"

            local ReverbSoundEffect = Instance.new("ReverbSoundEffect")

            ReverbSoundEffect.Enabled = NightclubService.isMusicMuffled()
            ReverbSoundEffect.DecayTime = 5
            ReverbSoundEffect.Parent = sound
            v1 = Audio.promiseFadeTo(sound, 0.4, 3):finally(function()
                v1 = nil
            end)
        end
    end)
    Players.LocalPlayer:GetAttributeChangedSignal("NightclubMusicMuffled"):Connect(function()
        if v1 then
            v1:cancel()
            v1 = nil
        end

        if sound then
            v1 = Audio.promiseFadeTo(sound, if NightclubService.isMusicMuffled() then 0.04000000000000001 else 0.4, 0.1):finally(function()
                v1 = nil
            end)
            sound:FindFirstChild("ReverbSoundEffect").Enabled = NightclubService.isMusicMuffled()
        end
    end)
end

function NightclubService.isMusicPlaying()
    return Players.LocalPlayer:GetAttribute("NightclubMusicPlaying") == true
end

function NightclubService.isMusicMuffled()
    return Players.LocalPlayer:GetAttribute("NightclubMusicMuffled") == true
end

return NightclubService
