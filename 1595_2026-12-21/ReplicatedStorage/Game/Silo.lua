local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Anim = require(ReplicatedStorage.Module.Anim)

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local Silo = {}

Silo.__index = Silo

function Silo.new(model)
    assert(model ~= nil)

    local self = {}

    setmetatable(self, Silo)
    self.Model = model
    self.Door1CF = self.Model.Door1.CFrame
    self.Door2CF = self.Model.Door2.CFrame
    self.OnOpened = Signal.new()
    self.Anim = nil
    self.IsOpen = false

    return self
end

function Silo.Transition(self, p3, callback)
    p3 = p3 or 6

    if self.Anim ~= nil then
        self.Anim:Destroy()
    end

    self.Anim = Anim.new(p3)
    self.Anim.OnCompleted:Connect(function()
        self.Anim:Destroy()
        self.Anim = nil
    end)
    self.Anim.OnCanceled:Connect(function()
        self.Anim:Destroy()
        self.Anim = nil
    end)
    self.Anim.Maid:GiveTask(RunService.RenderStepped:Connect(function()
        callback(self, (self.Anim:Update()))
    end))
end

function Silo.Open(self, p5)
    self.IsOpen = true

    return self:Transition(p5, self.SeqOpen)
end

function Silo.Close(self, p7)
    self.IsOpen = false

    return self:Transition(p7, self.SeqClose)
end

function Silo.SetDoorOpen(self, doorOpen)
    local Model = self.Model
    local Door1 = Model.Door1
    local cframe = CFrame.new(0, 0, -Door1.Size.Z * 0.5)

    Door1.CFrame = self.Door1CF * cframe * CFrame.Angles(doorOpen * 3.141592653589793 * 0.5, 0, 0) * cframe:Inverse()

    local Door2 = Model.Door2
    local cframe2 = CFrame.new(0, 0, -Door2.Size.Z * 0.5)

    Door2.CFrame = self.Door2CF * cframe2 * CFrame.Angles(doorOpen * 3.141592653589793 * 0.5, 0, 0) * cframe2:Inverse()
end

function Silo.SeqOpen(self, doorOpen)
    if doorOpen == 1 then
        self.OnOpened:Fire()
    end

    local v1 = doorOpen

    doorOpen = v1 < 0.5 and 2 * v1 * v1 or -1 - 2 * (v1 - 2) * v1
    self:SetDoorOpen(doorOpen)
end

function Silo.SeqClose(self, doorOpen)
    local v2 = 1 - doorOpen

    doorOpen = v2 < 0.5 and 2 * v2 * v2 or -1 - 2 * (v2 - 2) * v2
    self:SetDoorOpen(doorOpen)
end

function Silo.Destroy(self)
    if self.Anim ~= nil then
        self.Anim:Destroy()
        self.Anim = nil
    end

    self.OnOpened:Destroy()
    self.OnOpened = nil
end

return Silo
