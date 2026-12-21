local Popper = require(script:WaitForChild("Popper"))
local clamp = math.clamp
local exp = math.exp
local min = math.min
local max = math.max
local CameraMinZoomDistance, CameraMaxZoomDistance
local LocalPlayer = game:GetService("Players").LocalPlayer

assert(LocalPlayer)

local function updateBounds()
    CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
    CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance
end

CameraMinZoomDistance = LocalPlayer.CameraMinZoomDistance
CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance
LocalPlayer:GetPropertyChangedSignal("CameraMinZoomDistance"):Connect(updateBounds)
LocalPlayer:GetPropertyChangedSignal("CameraMaxZoomDistance"):Connect(updateBounds)

local t1 = {}

t1.__index = t1

function t1.new(freq: number, p1: number, minValue: number, maxValue: number)
    p1 = clamp(p1, minValue, maxValue)

    return (setmetatable({
        v = 0,
        freq = freq,
        x = p1,
        minValue = minValue,
        maxValue = maxValue,
        goal = p1
    }, t1))
end

function t1.Step(self: table, p3: number)
    local v2 = self.freq * 2 * 3.141592653589793
    local x = self.x
    local v = self.v
    local minValue = self.minValue
    local maxValue = self.maxValue
    local goal = self.goal
    local v3 = goal - x
    local v4 = v2 * p3
    local v5 = exp(-v4)
    local v6 = goal + (v * p3 - v3 * (v4 + 1)) * v5
    local v7 = ((v3 * v2 - v) * v4 + v) * v5

    if v6 < minValue then
        v6 = minValue
        v7 = 0
    elseif maxValue < v6 then
        v6 = maxValue
        v7 = 0
    end

    self.x = v6
    self.v = v7

    return v6
end

local v1 = t1.new(4.5, 12.5, 0.5, CameraMaxZoomDistance)

local function stepTargetZoom(p4: number, p5: number, p6: number, p7: number)
    p4 = clamp(p4 + p5 * (p4 * 0.0375 + 1), p6, p7)

    if p4 < 1 then
        p4 = p5 <= 0 and p6 or 1
    end

    return p4
end

local n1 = 0
local ZoomController = {}

function ZoomController.Update(p8: number, p9: CFrame, p10)
    local n2 = (1/0)

    if v1.goal > 1 then
        local x = v1.x
        local goal = v1.goal
        local v8 = n1
        local v9 = CameraMinZoomDistance
        local v10 = CameraMaxZoomDistance
        local v11 = clamp(goal + v8 * (goal * 0.0375 + 1), v9, v10)

        if v11 < 1 then
            v11 = v8 <= 0 and v9 or 1
        end

        local v12 = max(x, v11)

        n2 = Popper(p9 * CFrame.new(0, 0, 0.5), v12 - 0.5, p10) + 0.5
    end

    v1.minValue = 0.5
    v1.maxValue = min(CameraMaxZoomDistance, n2)

    return v1:Step(p8)
end

function ZoomController.GetZoomRadius()
    return v1.x
end

function ZoomController.SetZoomParameters(goal, zoomParameters)
    v1.goal = goal
    n1 = zoomParameters
end

function ZoomController.ReleaseSpring()
    v1.x = v1.goal
    v1.v = 0
end

return ZoomController
