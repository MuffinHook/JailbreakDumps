local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local ManifestBinder = require(ReplicatedStorage.ManifestBinder)
local DoorConsts = require(ReplicatedStorage.Door2.DoorConsts)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local VaultDoorPuzzleUtils = require(ReplicatedStorage.Casino.VaultDoorPuzzleUtils)
local VaultDoorPuzzle = {}

VaultDoorPuzzle.__index = VaultDoorPuzzle
setmetatable(VaultDoorPuzzle, BaseObject)

function VaultDoorPuzzle.new(p1, manifest)
    local self = BaseObject.new(p1)

    setmetatable(self, VaultDoorPuzzle)
    RxInstanceUtils.yieldForProperty(p1, "PrimaryPart")
    self.manifest = manifest
    self._pos = 0

    local function action(_, p3)
        if p3 then
            if not self:GetHacker() then
                manifest.requestHackRemote:FireServer()
            else
                manifest.updateDirectionRemote:FireServer()
            end
        end

        return true
    end

    local function preUpdateFun(p4)
        local Hacker = self:GetHacker()

        p4.Enabled = not self:GetDisabled() and (Hacker == nil or Hacker == Players.LocalPlayer)
    end

    local spec = {
        Name = "",
        Timed = false,
        Dist = 8,
        Enabled = true,
        PreUpdatePeriod = 0.1,
        Part = self.obj.PrimaryPart,
        Callback = action,
        PreUpdateFun = preUpdateFun
    }

    self.spec = spec
    self.maid:GiveTask(CircleAction.Add(spec, self.obj.PrimaryPart))
    self.maid:GiveTask(self:GetHackerChangedSignal():Connect(function()
        local Hacker = self:GetHacker()

        if Hacker then
            local maid = Maid.new()

            self.maid.hackMaid = maid
            self:_hookHacker(maid, Hacker)
        else
            self.maid.hackMaid = nil
            self:_hookHacker()
        end
    end))
    self:_hookHacker()

    return self
end

function VaultDoorPuzzle._hookHacker(self, maid, player)
    if maid ~= nil then
        local n1 = 0
        local Direction = self:GetDirection()

        maid:GiveTask(self:GetDirectionChangedSignal():Connect(function()
            Direction = self:GetDirection()
        end))
        maid:GiveTask(RunService.Heartbeat:Connect(function(dt)
            n1 += 5 * Direction * dt
            n1 *= 0.95
            self._pos += n1 * dt
            self.manifest.innerModel:SetPrimaryPartCFrame(self.obj.PrimaryPart.CFrame * CFrame.Angles(0, 0, self._pos))
        end))

        if player == Players.LocalPlayer then
            self.spec.Name = "Change Direction"
        end
    else
        self.spec.Name = "Crack"
    end
end

function VaultDoorPuzzle.GetHackerChangedSignal(self)
    return VaultDoorPuzzleUtils.getHackerChangedSignal(self.obj)
end

function VaultDoorPuzzle.GetHacker(self)
    return VaultDoorPuzzleUtils.getHacker(self.obj)
end

function VaultDoorPuzzle.SetDirection(self, direction)
    return VaultDoorPuzzleUtils.setDirection(self.obj, direction)
end

function VaultDoorPuzzle.GetDirection(self)
    return VaultDoorPuzzleUtils.getDirection(self.obj)
end

function VaultDoorPuzzle.GetDirectionChangedSignal(self)
    return VaultDoorPuzzleUtils.getDirectionChangedSignal(self.obj)
end

function VaultDoorPuzzle.GetDisabled(self)
    return VaultDoorPuzzleUtils.getDisabled(self.obj)
end

return ManifestBinder.new("VaultDoorPuzzle", {
    requestHackRemote = "RequestHack",
    updateDirectionRemote = "UpdateDirection",
    innerModel = DoorConsts.INNER_MODEL_NAME
}, VaultDoorPuzzle)
