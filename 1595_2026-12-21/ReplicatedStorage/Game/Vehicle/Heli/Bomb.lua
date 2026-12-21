local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RayCast = require(ReplicatedStorage.Module.RayCast)
local Joint, Time, Event
local t1 = {}

t1.__index = t1

function t1.new(p1, v0)
    local self = setmetatable({}, t1)

    self.p0 = p1
    self.v0 = v0

    local clone = ReplicatedStorage.Resource.HeliBomb:Clone()

    Joint.WeldAllTo(clone, clone.Rocket)
    clone.Rocket.Anchored = true
    clone.Rocket.CFrame = p1
    clone.Parent = workspace
    self.Model = clone

    return self
end

local vector = Vector3.new()
local cframe = CFrame.Angles(0, 3.141592653589793, 0)

function t1:Animate(NowSync)
    NowSync = NowSync or Time.GetNowSync()

    local v1 = NowSync

    local function Heartbeat()
        local NowSync2 = Time.GetNowSync()
        local v2 = NowSync2 - NowSync
        local v3 = NowSync2 - v1

        v1 = NowSync2

        local y = -98.10000000000001 * v2 * v2
        local v4 = self.v0 * v2 + Vector3.new(0, y, 0)
        local v5 = self.p0.LookVector:Lerp(Vector3.new(0, -1, 0), (math.min(1, v2 * 1.3333333333333333)))

        self.Model.Rocket.CFrame = CFrame.new(vector, v5) * cframe + self.p0.p + v4

        if v2 - v3 < 0.3 and v2 > 0.3 then
            self.Model.Fire.Particle.Enabled = true
        end

        if v2 > 0.3 then
            local v6 = math.abs(self.v0.Y + -196.20000000000002 * v2)
            local hit, position = RayCast.RayIgnoreNonCollide(
                self.p0.p + v4,
                Vector3.new(0, -1, 0),
                v6 * v3,
                self.Model
            )

            if hit then
                self:Explode(position)
            end
        end

        if v2 > 5 and not self.Exploded then
            self:Destroy()
        end
    end

    self.Runtime = RunService.Heartbeat:Connect(Heartbeat)
end

function t1:Explode(position)
    self.Exploded = true
    task.delay(2, function()
        self:Destroy()
    end)

    if self.Runtime then
        self.Runtime:Disconnect()
        self.Runtime = nil
    end

    self.Model.Fire.Particle.Enabled = false
    self.Model.Rocket.Transparency = 1

    local Explosion = Instance.new("Explosion")

    Explosion.ExplosionType = Enum.ExplosionType.NoCraters
    Explosion.DestroyJointRadiusPercent = 0
    Explosion.Position = position
    Explosion.Parent = workspace

    local Sound = Instance.new("Sound")

    Sound.SoundId = "rbxassetid://55224766"
    Sound.Parent = self.Model.Rocket
    Sound.Volume = 0.8
    Sound:Play()

    if self._owner == Players.LocalPlayer then
        -- decoded: "q56uaojx"
        Event:FireServer(
            "q" .. ("cqn5br91"):sub(4, 4):reverse():reverse():reverse() .. "" .. "" .. ("r3u6w"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("izoal2sj"):sub(3, 4):reverse() .. "" .. "jx",
            position
        )
    end

    local Character = Players.LocalPlayer.Character

    if Character then
        local Humanoid = Character:FindFirstChild("Humanoid")

        if Humanoid then
            local RootPart = Humanoid.RootPart

            if RootPart then
                local v7 = RootPart.Position - position
                local v8 = math.max(24 - v7.Magnitude, 0) / 24

                if v8 > 0.001 then
                    RootPart.Velocity += v7.Unit * v8 * 30
                end
            end
        end
    end
end

function t1:SetOwner(owner)
    self._owner = owner
end

function t1:Destroy()
    if self.Runtime then
        self.Runtime:Disconnect()
        self.Runtime = nil
    end

    self.Model:Destroy()
end

return {
    Init = function(p6)
        Event = p6.Event
        Time = require(ReplicatedStorage.Module.Time)
        Joint = require(ReplicatedStorage.Std.Joint)
    end,
    DropBomb = function(p7, p8, NowSync, owner)
        local v9 = t1.new(p7, p8)

        v9:SetOwner(owner)
        v9:Animate(NowSync)
    end
}
