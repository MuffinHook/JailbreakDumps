local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local CameraConsts = require(script.Parent.CameraConsts)
local CCTVCamera = {}

CCTVCamera.__index = CCTVCamera

function CCTVCamera.new(obj, p1)
    local self = {}

    setmetatable(self, CCTVCamera)
    self.obj = obj
    self._maid = Maid.new()
    self._maid:GiveTask(p1.spotRemote.OnClientEvent:Connect(function(p2)
        if p2.isViewer then
            local spottedCharacter = p2.spottedCharacter
            local Player = Players:GetPlayerFromCharacter(spottedCharacter)

            if Player then
                Player:SetAttribute("CCTVSpotted", true)
                task.delay(CameraConsts.SPOT_DURATION, function()
                    Player:SetAttribute("CCTVSpotted", false)
                end)
            end

            Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 8274149535, {
                Volume = 0.5,
                RollOffMinDistance = 16,
                RollOffMaxDistance = 128
            })
        end
    end))

    return self
end

function CCTVCamera.Damage(self)
    self.obj:FindFirstChild("DamageRemote"):FireServer()
end

function CCTVCamera.Spot(self, p5)
    self.obj:FindFirstChild("SpotRemote"):FireServer(p5)
end

function CCTVCamera.Destroy(self)
    self._maid:Destroy()
    setmetatable(self, nil)
end

return (ManifestBinder.new("CCTVCamera", {
    spotRemote = "SpotRemote"
}, CCTVCamera))
