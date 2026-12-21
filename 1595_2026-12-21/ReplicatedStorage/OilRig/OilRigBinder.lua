local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseObject = require(ReplicatedStorage.Std.BaseObject)
local Players = game:GetService("Players")
local CharacterUtil = require(ReplicatedStorage.Game.CharacterUtil)
local Falling = require(ReplicatedStorage.Game.Falling)
local Shockwave = require(ReplicatedStorage.Game.Shockwave)
local Maid = require(ReplicatedStorage.Std.Maid)
require(ReplicatedStorage.Module.UI)
local Binder = require(ReplicatedStorage.Std.Binder)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local RobberyUtils = require(ReplicatedStorage.Robbery.RobberyUtils)
local OilRigConsts = require(ReplicatedStorage.OilRig.OilRigConsts)
local OilRigUtils = require(ReplicatedStorage.OilRig.OilRigUtils)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local OilRigBinder = {}

OilRigBinder.__index = OilRigBinder
setmetatable(OilRigBinder, BaseObject)

function OilRigBinder.new(p1, _)
    local self = BaseObject.new(p1)

    setmetatable(self, OilRigBinder)

    local function handleProgressionState()
        local maid = Maid.new()

        self.maid.progressionMaid = maid

        if not OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
            return
        end

        OilRigUtils.getProgressionState(self.obj)
    end

    self.maid:GiveTask(OilRigUtils.getProgressionStateChangedSignal(self.obj):Connect(handleProgressionState))

    local function handleStatus()
        local status = RobberyUtils.getStatus(self.obj)
        local maid = Maid.new()

        self.maid.currRobberyMaid = maid

        if not OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
            return
        end

        if status ~= RobberyConsts.ENUM_STATUS.STARTED then
        end
    end

    self.maid:GiveTask(RobberyUtils.getStatusChangedSignal(self.obj):Connect(handleStatus))
    self.maid.localPlayerRobberyMaid = Maid.new()

    local function handleLocalPlayerInRobbery()
        local maid = Maid.new()

        self.maid.progressionMaid = maid

        if OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
            OilRigUtils.getProgressionState(self.obj)
        end

        local status = RobberyUtils.getStatus(self.obj)
        local maid2 = Maid.new()

        self.maid.currRobberyMaid = maid2

        if OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer)
            and status ~= RobberyConsts.ENUM_STATUS.STARTED then
        end

        self.maid.localPlayerRobberyMaid:DoCleaning()
    end

    self.maid:GiveTask(RxInstanceUtils.observeOneChildNamed(self.obj, OilRigConsts.PLAYERS_IN_ROBBERY_FOLDER_NAME, function(p3, maid)
        maid:GiveTask(RxInstanceUtils.observeChildren(p3, function(p4, p5)
            if p4.Name == tostring(Players.LocalPlayer.UserId) then
                local maid = Maid.new()

                self.maid.progressionMaid = maid

                if OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer) then
                    OilRigUtils.getProgressionState(self.obj)
                end

                local status = RobberyUtils.getStatus(self.obj)
                local maid2 = Maid.new()

                self.maid.currRobberyMaid = maid2

                if OilRigUtils.getIsPlayerInRobbery(self.obj, Players.LocalPlayer)
                    and status ~= RobberyConsts.ENUM_STATUS.STARTED then
                end

                self.maid.localPlayerRobberyMaid:DoCleaning()
                p5:GiveTask(p4.Changed:Connect(handleLocalPlayerInRobbery))
            end
        end))
    end))

    local UpdateOilTankRemote = self.obj:WaitForChild("UpdateOilTankRemote")

    self.maid:GiveTask(UpdateOilTankRemote.OnClientEvent:Connect(function(instance, p6: number)
        local OriginalCFrame = instance:GetAttribute("OriginalCFrame")
        local OriginalSize = instance:GetAttribute("OriginalSize")
        local Oil = instance:FindFirstChild("Oil")

        assert(Oil and Oil:IsA("BasePart"))

        local y = 1 - p6

        Oil.Size = Vector3.new(1, y, 1) * OriginalSize
        Oil.CFrame = OriginalCFrame * CFrame.new(0, -OriginalSize.Y / 2 * (1 - y), 0)

        if y <= 0.001 then
            Oil.Transparency = 1
        else
            Oil.Transparency = 0
        end
    end))
    self:_listenEverywhere()

    return self
end

function OilRigBinder._listenEverywhere(self)
    local function handleProgressionState()
        if OilRigUtils.getProgressionState(self.obj) == OilRigConsts.PROGRESSION_STATE.BlowUp then
            self:_launchBlowUp()
        end
    end

    self.maid:GiveTask(OilRigUtils.getProgressionStateChangedSignal(self.obj):Connect(handleProgressionState))
end

function OilRigBinder.IsPlayerInRobbery(self, p9)
    return OilRigUtils.getIsPlayerInRobbery(self.obj, p9)
end

function OilRigBinder._launchBlowUp(self)
    local Explosion = self.obj:FindFirstChild("OpenCloseSignal"):FindFirstChild("Explosion")

    assert(Explosion)

    local t1 = {
        Duration = 4,
        MaxRadius = 750,
        StartTransparency = 0.2,
        EndTransparency = 1
    }

    Shockwave.new(Explosion.Position, t1).OnPastLocalPlayer:Connect(function()
        local ShockwaveRemote = self.obj:FindFirstChild("ShockwaveRemote")

        if ShockwaveRemote then
            ShockwaveRemote:FireServer()
        end

        if VehicleUtils.GetLocalVehiclePacket() ~= nil then
            CharacterUtil.OnJump()
            task.wait(0.1)
        end

        Falling.StartRagdolling(5)
    end)
end

return Binder.new(OilRigConsts.TAG_NAME, OilRigBinder)
