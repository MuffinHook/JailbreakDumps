local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local SimulatedPhysicsProjectile = require(ReplicatedStorage.Module.SimulatedPhysicsProjectile)
local Nuke = {}

Nuke.__index = Nuke

function Nuke.new()
    local self = {}

    setmetatable(self, Nuke)

    local clone = ReplicatedStorage.Resource.Nuke:Clone()

    clone.PrimaryPart = clone.Base
    clone.Parent = workspace
    self.Model = clone
    self.Maid = Maid.new()
    self.OnImpact = Signal.new()
    self.Maid:GiveTask(self.OnImpact)

    return self
end

function Nuke.Launch(self, p3)
    assert(p3 ~= nil)
    assert(p3.Origin ~= nil)
    assert(p3.Target ~= nil)
    assert(p3.TimeDilation ~= nil)
    assert(p3.Speed ~= nil)
    self.ProjPhysics = SimulatedPhysicsProjectile.new(p3.Origin)

    local ProjPhysics = self.ProjPhysics

    function ProjPhysics._GetNow()
        return tick() * p3.TimeDilation
    end

    self.ProjPhysics.Birthdate = self.ProjPhysics._GetNow()
    self.ProjPhysics:HitTargetWithSpeed(p3.Target, p3.Speed, true)
    self.BornAt = tick()
    self:SetupRuntime()
end

function Nuke.RenderStepped(self)
    local _PrevUpdatePosition = self.ProjPhysics._PrevUpdatePosition
    local Elapsed = self.ProjPhysics:GetElapsed()
    local ElapsedPosition = self.ProjPhysics:CalculateElapsedPosition(Elapsed)

    self.ProjPhysics._PrevUpdatePosition = ElapsedPosition

    local cframe = CFrame.new(_PrevUpdatePosition, ElapsedPosition)

    self.Model:SetPrimaryPartCFrame(cframe)

    if self.ProjPhysics.Duration < Elapsed then
        self.OnImpact:Fire()
        self:Destroy()
    end
end

function Nuke.SetupRuntime(self)
    self.LastHeartbeat = tick()
    self.Maid:GiveTask(RunService.RenderStepped:Connect(function()
        self:RenderStepped()
    end))
end

function Nuke.Destroy(self)
    self.Model:Destroy()
    self.Model = nil
    self.Maid:Destroy()
    self.Maid = nil
end

return Nuke
