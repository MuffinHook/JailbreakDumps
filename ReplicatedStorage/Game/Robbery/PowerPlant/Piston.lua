local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local Spring = require(ReplicatedStorage.Std.Spring)
local Piston = {}

Piston.__index = Piston

function Piston.new(parent)
    local self = {}

    setmetatable(self, Piston)
    self.Maid = Maid.new()

    local Piston2 = parent:FindFirstChild("Piston")
    local PistonOrigin = parent:FindFirstChild("PistonOrigin")

    if not PistonOrigin then
        PistonOrigin = Instance.new("Part")
        PistonOrigin.Name = "PistonOrigin"
        PistonOrigin.Anchored = true
        PistonOrigin.Transparency = 1
        PistonOrigin.CanCollide = false
        PistonOrigin.CFrame = Piston2.CFrame
        PistonOrigin.Parent = parent
    end

    self.RemoteEvent = parent:WaitForChild("RemoteEvent")

    local spring = Spring.new(0, 0, 1, 0)

    assert(true)

    local lastTime = tick()
    local v1 = true

    self.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        local now = tick()

        if now - lastTime > 3 then
            lastTime = now
            spring.Damp = 0.7
            spring.Freq = 50
            spring:SetTarget(1)
            Audio.ObjectLocal(Piston2, 5327245125, {
                MaxDistance = 96
            })
            v1 = false
            delay(1, function()
                spring.Damp = 0.9
                spring.Freq = 10
                spring:SetTarget(0)
                v1 = true
            end)
        end

        local v2 = spring:Update()

        Piston2.CFrame = PistonOrigin.CFrame * CFrame.new(0, (1 - v2) * 10, 0)
    end))

    local lastTime2 = 0

    self.Maid:GiveTask(Piston2.Touched:Connect(function(hit)
        local v3 = spring:Update()
        local Player = Players:GetPlayerFromCharacter(hit.Parent)

        if Player then
            local now = tick()

            if now - lastTime2 > 1.5 and v3 > 0.05 and v3 < 0.95 and v1 == false then
                lastTime2 = now
                self:SlamPlayer(Player)
            end
        end
    end))

    return self
end

function Piston.SlamPlayer(self, player)
    local Humanoid = player.Character.Humanoid

    Humanoid.BodyHeightScale.Value = 0.3
    Audio.ObjectLocal(Humanoid.RootPart, 5333889062)
    delay(4, function()
        Humanoid.BodyHeightScale.Value = 1
        Audio.ObjectLocal(Humanoid.RootPart, 5333889401)
    end)
    self.RemoteEvent:FireServer()
end

function Piston.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return Piston
