local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local RayCast = require(ReplicatedStorage.Module.RayCast)
local RocketLauncherUtils = require(ReplicatedStorage.RocketLauncher.RocketLauncherUtils)
local Audio = require(ReplicatedStorage.Std.Audio)
local _ = {
    explosion_large_02 = 2205008239,
    nitro_loop = 9058734199,
    nitro_ignite = 1386598740
}
local RocketWorld = {}

RocketWorld.__index = RocketWorld

function RocketWorld.new()
    local self = {}

    setmetatable(self, RocketWorld)
    self.Maid = Maid.new()
    self.OnRocketQueueEmptied = Signal.new()
    self.OnRocketExploded = Signal.new()
    self:Setup()

    return self
end

function RocketWorld.CreatePart(self, p3, p4)
    local clone = ReplicatedStorage.Resource.ItemSystem.Projectiles.Rocket:Clone()

    clone.CFrame = CFrame.new(Vector3.new(), p4) + p3
    clone.Parent = workspace
    self:AddSmoke(clone)
    Audio.ObjectLocal(clone, 1386598740, {
        Pitch = 0.7,
        TimePosition = 0.6,
        Volume = 0.3
    })

    local sound = Audio.ObjectLocal(clone, 9058734199, {
        Pitch = 0.6,
        Volume = 1
    })

    sound.Looped = true
    sound.EmitterSize = 25
    sound.Parent = clone

    return clone
end

function RocketWorld.AddSmoke(self, parent)
    ReplicatedStorage.Resource.ItemSystem.Projectiles.RocketFire:Clone().Parent = parent
    ReplicatedStorage.Resource.ItemSystem.Projectiles.RocketSmoke:Clone().Parent = parent
end

function RocketWorld.Launch(self, p7, p8, p9)
    assert(p7)
    assert(p8)
    assert(p9)

    local rocket = { p7, p8, p9, self:CreatePart(p7, p8), 6 }

    table.insert(self.ListRocket, rocket)
end

function RocketWorld.Setup(self)
    self.ListRocket = {}
    self.IgnoreList = {}

    local connection = RunService.Heartbeat:Connect(function()
        self:Update()
    end)

    self.Maid:GiveTask(function()
        if #self.ListRocket > 0 then
            self.OnRocketQueueEmptied:Connect(function()
                connection:Disconnect()
                connection = nil
                self.OnRocketQueueEmptied:Destroy()
                self.OnRocketQueueEmptied = nil
                self.OnRocketExploded:Destroy()
                self.OnRocketExploded = nil
            end)
        else
            connection:Disconnect()
            connection = nil
            self.OnRocketQueueEmptied:Destroy()
            self.OnRocketQueueEmptied = nil
            self.OnRocketExploded:Destroy()
            self.OnRocketExploded = nil
        end
    end)
end

function RocketWorld.Update(self)
    local now = tick()
    local dt = now - (self.LastUpdate or now)

    self.LastUpdate = now

    local numRockets = #self.ListRocket

    for i = numRockets, 1, -1 do
        local rocket = self.ListRocket[i]
        local v1 = rocket[1]
        local v2 = rocket[2]
        local v3 = rocket[3]
        local v4 = rocket[4]
        local v5 = rocket[5]

        if v5 > 0 then
            local v6 = v3 * dt
            local position

            do
                local hit, position2, _, _ = RayCast.RayIgnoreNonCollideWithIgnoreList(v1, v2, v6, self.IgnoreList)

                position = position2

                if hit ~= nil then
                    v5 = 0
                end
            end

            v4.CFrame = CFrame.new(Vector3.new(), v2) + position
            v4.Velocity = v2 * v3
            rocket[1] = position
            rocket[2] = v2
            rocket[3] = v3
            rocket[5] = v5 - dt
        else
            v4.Transparency = 1
            game.Debris:AddItem(v4, 1)

            for _, child in next, v4:GetChildren() do
                if child:IsA("Sound") then
                    Audio.FadeOut(child, 0.3)
                elseif child:IsA("ParticleEmitter") then
                    child.Enabled = false
                end
            end

            self:ExplodeAt(v1)
            rocket[4] = nil
            table.remove(self.ListRocket, i)
        end
    end

    if numRockets > 0 and #self.ListRocket == 0 then
        self.OnRocketQueueEmptied:Fire()
    end
end

function RocketWorld.ExplodeAt(self, p13)
    RocketLauncherUtils.explodeAt(p13)
    self.OnRocketExploded:Fire(p13)
end

function RocketWorld.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return RocketWorld
