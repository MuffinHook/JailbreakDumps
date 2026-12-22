local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunUtils = require(ReplicatedStorage.App.RunUtils)

local function Ease_InOutQuad(p1)
    return p1 < 0.5 and 2 * p1 * p1 or -1 - 2 * (p1 - 2) * p1
end

local t1 = {}

t1.__index = t1

function t1.new(model, primaryPart)
    assert(model ~= nil)
    assert(primaryPart ~= nil)

    local self = {}

    setmetatable(self, t1)
    self.HingeCF = primaryPart.CFrame
    self.Model = model
    self.Model.PrimaryPart = primaryPart
    self.Event = nil
    self.Angle = 0

    return self
end

function t1.AnimateToAngle(self, goal, duration)
    assert(goal ~= nil)
    assert(duration ~= nil)

    if self.Event ~= nil then
        self.Event:Disconnect()
        self.Event = nil
    end

    local Angle = self.Angle
    local startTime = tick()

    self.Event = RunService.Heartbeat:Connect(function()
        local v1 = (tick() - startTime) / duration

        if v1 > 1 then
            v1 = 1
            self.Event:Disconnect()
            self.Event = nil
        end

        local v2 = v1
        local alpha = v2 < 0.5 and 2 * v2 * v2 or -1 - 2 * (v2 - 2) * v2

        self.Angle = Angle * (1 - alpha) + goal * alpha
        self.Model:PivotTo(self.HingeCF * CFrame.Angles(self.Angle, 0, 0))
    end)
end

local Drawbridge = {}

function Drawbridge._initSpawned(p3)
    p3.Model = workspace:WaitForChild("Drawbridge", 5)

    if p3.Model == nil then
        if RunUtils.isMainWorld() and not RunService:IsStudio() then
            error("Missing `Drawbridge` in Workspace.")
            p3.Door0 = t1.new(p3.Model.Model.RoadA.Bridge, p3.Model.Model.RoadA.Hinge)
        end
    else
        p3.Door0 = t1.new(p3.Model.Model.RoadA.Bridge, p3.Model.Model.RoadA.Hinge)
    end
end

function Drawbridge.Init(p4)
    local em = p4.em

    task.spawn(Drawbridge._initSpawned, Drawbridge)

    function em.pdfxqubq(p5)
        if p5 then
            Drawbridge.Open()
        else
            Drawbridge.Close()
        end
    end
end

function Drawbridge.Open()
    Drawbridge.Door0:AnimateToAngle(0.9424777960769379, 10)
end

function Drawbridge.Close()
    Drawbridge.Door0:AnimateToAngle(0, 10)
end

return Drawbridge
