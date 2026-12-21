local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local Interval = require(ReplicatedStorage.Std.Interval)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
require(ReplicatedStorage.Door2.DoorBinder)
local Elevator = {}

Elevator.__index = Elevator
setmetatable(Elevator, BaseObject)

function Elevator.new(p1, manifest)
    local self = BaseObject.new(p1)

    setmetatable(self, Elevator)
    self.manifest = manifest
    self.maid:GiveTask(Interval.every(0.5):Connect(function()
        if self:_isLocalColliding() then
            if not self.maid.running then
                self:_hook()
            end
        elseif self.maid.running then
            self.maid.running = nil
        end
    end))

    return self
end

function Elevator._isLocalColliding(self)
    local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)
    local raycastParams = RaycastParams.new()

    raycastParams.FilterType = Enum.RaycastFilterType.Whitelist
    raycastParams.FilterDescendantsInstances = { self.manifest.floor }

    if not rootPart then
        return false
    end

    return workspace:Raycast(rootPart.Position, Vector3.new(0, -20, 0), raycastParams) ~= nil
end

function Elevator._hook(self)
    local floor = self.manifest.floor
    local CFrame = floor.CFrame

    self.maid.running = RunService.Heartbeat:Connect(function()
        local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)
        local CFrame2 = floor.CFrame

        rootPart.CFrame = CFrame2 * CFrame:Inverse() * rootPart.CFrame
        CFrame = CFrame2
    end)
end

return ManifestBinder.new("Elevator", {
    floor = "Car/InnerModel/Floor"
}, Elevator)
