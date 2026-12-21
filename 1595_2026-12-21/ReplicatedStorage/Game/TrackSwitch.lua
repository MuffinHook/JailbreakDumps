local ReplicatedStorage = game:GetService("ReplicatedStorage")
local NetSync = require(ReplicatedStorage.Module.NetSync)
local Audio = require(ReplicatedStorage.Std.Audio)
local RunService = game:GetService("RunService")
local t1 = {}

t1.__index = t1

function t1.new(_, callback)
    local self = setmetatable({}, t1)
    local startTime = tick()

    local function Heartbeat(dt)
        local elapsed = tick() - startTime

        if elapsed >= 1 then
            elapsed = 1
            self.Event:Disconnect()
            self.Done = true
        end

        callback(elapsed, dt)
    end

    self.Event = RunService.Heartbeat:Connect(Heartbeat)
    self.Done = false

    return self
end

function t1:Destroy()
    self.Event:Disconnect()
    self.Event = nil
    self.Done = true
end

return {
    Init = function(p3)
        local v1

        local function Update(p4)
            if not p4.Tagged or p4.Type ~= "TrackSwitch" then
                return false
            end

            if v1 and not v1.Done then
                v1:Destroy()
            end

            local Inst = p4.Inst
            local Rail = Inst.Parent.Parent.Rail
            local Invert = Rail:FindFirstChild("Invert")
            local v2 = if p4.Flipped then 0 else 1

            Rail.Transparency = Invert and 1 - v2 or v2

            local InstParent = Inst.Parent

            InstParent.PrimaryPart = InstParent.Root

            local Root = InstParent.Parent.Model.Root

            v1 = t1.new(0.5, function(p5, _)
                local Rot = p4.Rot or 0

                p4.Rot = (if p4.Flipped then -0.9424777960769379 else 0) * p5 + Rot * (1 - p5)
                InstParent:SetPrimaryPartCFrame(Root.CFrame * CFrame.Angles(0, 0, p4.Rot))
            end)
            Audio.ObjectLocal(Inst, 2803301098)
        end

        NetSync.Signals.InstAddedSignal:Connect(Update)
        NetSync.Signals.UpdatedSignal:Connect(Update)
    end
}
