local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Maid = require(ReplicatedStorage.Std.Maid)
local Promise = require(ReplicatedStorage.Std.Promise)
local Joint = require(ReplicatedStorage.Std.Joint)
require(ReplicatedStorage.Std.Audio)
local PlankConsts = require(script.Parent.PlankConsts)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
local Plank = {}

Plank.__index = Plank

function Plank.new(obj)
    local self = {}

    setmetatable(self, Plank)
    self._maid = Maid.new()
    self._obj = obj
    self._maid:GiveTask(function()
        self._obj = nil
    end)

    local t1 = {}
    local v1, v2

    self._maid:GiveTask(DoorUtils.getDoorOpenChangedSignal(obj):Connect(function()
        if DoorUtils.getOpen(obj) then
            if v2 then
                return
            end

            v1 = {}
            v2 = Promise.delay(DoorUtils.getDuration(obj)):andThen(function()
                local Model = Instance.new("Model")

                for _, descendant in ipairs(obj:GetDescendants()) do
                    if descendant:IsA("BasePart") then
                        local clone = descendant:Clone()

                        clone.Parent = Model

                        local connection

                        connection = RunService.Heartbeat:Connect(function()
                            if not clone:IsDescendantOf(workspace) then
                                connection:Disconnect()
                            elseif clone.Position.Y < -146.542 then
                                connection:Disconnect()

                                local BodyForce = Instance.new("BodyForce")

                                BodyForce.Force = Vector3.new(0, 1, 0) * clone:GetMass() * workspace.Gravity * 0.9
                                BodyForce.Parent = clone
                                clone.AssemblyLinearVelocity = Vector3.new(0, 4, 0)
                            end
                        end)
                        table.insert(v1, clone)
                        t1[descendant] = descendant.Transparency
                        descendant.Transparency = 1
                    end
                end

                Model.Parent = workspace
                Joint.WeldAllTo(Model, Model:GetChildren()[1])
            end):andThenCall(Promise.delay, PlankConsts.REGEN_DURATION):finally(function()
                for _, descendant in ipairs(obj:GetDescendants()) do
                    if t1[descendant] then
                        descendant.Transparency = t1[descendant]
                    end
                end

                for _, value in ipairs(v1) do
                    value:Destroy()
                end

                v1 = nil
            end):finally(function()
                v2 = nil
            end)
        end
    end))

    return self
end

function Plank.Destroy(self)
    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return Plank
