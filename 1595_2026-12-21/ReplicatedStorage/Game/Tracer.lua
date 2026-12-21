local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Part = Instance.new("Part")

Part.Name = "TracerRoot"
Part.Anchored = true
Part.CFrame = CFrame.new(0, 0, 0)
Part.CanCollide = false
Part.Transparency = 1
Part.Parent = workspace

local Folder = Instance.new("Folder")

Folder.Name = "TracerLines"
Folder.Parent = workspace

local Tracer = {}

Tracer.__index = Tracer
setmetatable(Tracer, BaseObject)

function Tracer.new()
    local self = BaseObject.new()

    setmetatable(self, Tracer)
    self:_setup()
    self:SetColor(Color3.fromRGB(255, 235, 141))

    return self
end

function Tracer.SetColor(self, color3)
    self.lineHandle.Color3 = color3
end

function Tracer.SetThickness(self, thickness)
    self.lineHandle.Thickness = thickness
end

function Tracer._setup(self)
    local LineHandleAdornment = Instance.new("LineHandleAdornment")

    LineHandleAdornment.Adornee = Part
    LineHandleAdornment.Transparency = 0.1
    LineHandleAdornment.Thickness = 2
    LineHandleAdornment.SizeRelativeOffset = Vector3.new(0, 0, 0)
    LineHandleAdornment.Length = 0
    LineHandleAdornment.CFrame = CFrame.new()
    LineHandleAdornment.Parent = Folder
    self.maid:GiveTask(LineHandleAdornment)
    self.lineHandle = LineHandleAdornment
end

function Tracer.Draw(self, p5, p6)
    self.lineHandle.Length = (p6 - p5).Magnitude
    self.lineHandle.CFrame = CFrame.lookAt(p5, p6)
end

return Tracer
