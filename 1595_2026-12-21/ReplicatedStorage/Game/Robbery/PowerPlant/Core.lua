local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local Core = {}

Core.__index = Core

function Core.new(model)
    local self = {}

    setmetatable(self, Core)
    self.Model = model

    local Spinner = self.Model:FindFirstChild("Spinner")

    self.Spinner = Spinner
    RxInstanceUtils.yieldForProperty(Spinner, "PrimaryPart")
    assert(self.Spinner.PrimaryPart, "spinner is missing PrimaryPart")
    self.Spinner.PrimaryPart.CFrame = CFrame.new(self.Spinner.PrimaryPart.Position)
    self.Maid = Maid.new()
    self.Maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
        self:Heartbeat(dt)
    end))

    return self
end

function Core.Heartbeat(self, dt)
    local PrimaryPartPosition = self.Spinner.PrimaryPart.Position
    local distance = (CurrentCamera.CFrame.Position - PrimaryPartPosition).Magnitude

    if distance * distance > 250000 then
        return
    end

    debug.profilebegin("PowerPlant Core")
    self.Spinner:SetPrimaryPartCFrame(self.Spinner.PrimaryPart.CFrame * CFrame.Angles(0, dt, 0))

    local v1 = math.cos(tick() * 2) * 20

    self.Model.Part.Color = Color3.fromRGB(v1 + 129, v1 + 125, v1 + 152)
    self.Model.PowerWire.Color = Color3.fromRGB(v1 + 129, v1 + 125, v1 + 152)
    debug.profileend()
end

function Core.Destroy(self)
    self.Maid:Destroy()
    self.Maid = nil
end

return Core
