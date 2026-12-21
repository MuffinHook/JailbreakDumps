local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local AdminPermUtils = require(ReplicatedStorage.App.AdminPermUtils)
require(ReplicatedStorage.Module.R15IKv2)
local SimulatedPhysicsProjectile = require(ReplicatedStorage.Module.SimulatedPhysicsProjectile)
local C4Binder = require(ReplicatedStorage.Game.C4.C4Binder)
local Audio = require(ReplicatedStorage.Std.Audio)
require(ReplicatedStorage.Inventory.InventoryItemUtils)
local Gun = require(script.Parent.Gun)

local function getDetonatableC4(player)
    local All = C4Binder:GetAll()

    for _, value in ipairs(All) do
        if value:GetCreator() == player and not value:IsListening() and not value:GetDetonated() and value:GetStuck() then
            return value
        end
    end
end

local function getThrowableC4(player)
    local All = C4Binder:GetAll()

    for _, value in ipairs(All) do
        if value:GetCreator() == player
            and not value:IsListening()
            and not value:GetDetonated()
            and not value:GetStuck() then
            return value
        end
    end
end

local function getNumActiveC4(player)
    local total = 0
    local All = C4Binder:GetAll()

    for _, value in ipairs(All) do
        if value:GetCreator() == player and (value:IsListening() or value:GetStuck()) then
            total += 1
        end
    end

    return total
end

local function randomVector()
    return Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1).Unit
end

local Event
local C4 = {}

C4.__ClassName = "C4"
C4.__index = C4
setmetatable(C4, Gun)

function C4.Init(self)
    Event = self.Event
end

function C4.new(p2, p3, p4)
    local self = Gun.new(p2, p3, p4)

    setmetatable(self, C4)
    self.ApplySkin = false
    self:Setup(p4)

    if self.Local and AdminPermUtils.hasPerms(self.Player) then
        self.Maid:GiveTask(ActionButtonService.add({
            priority = 750,
            image = "rbxassetid://4939740665",
            keyCodes = { Enum.KeyCode.F },
            onPressed = function()
                local detonatableC4 = getDetonatableC4(self.Player)

                if detonatableC4 then
                    detonatableC4:Detonate({
                        nuke = true
                    })
                end
            end
        }))
    end

    return self
end

function C4.SetupArmWelds(_)
end

function C4.UpdateArmIK(self)
    local IK = self.IK

    IK.RightArm = self.Model.Model.Hold.Position
    IK.RightAngle = self.Config.Motion.RightElbowAngle
end

function C4.SetupTip(self)
    self.TipOffset = Vector3.new()
end

function C4.BulletEmitterOnLocalHitPlayer(_)
end

function C4.ShootBegin(self, p10)
    tick()

    if self.Local then
        local v1 = false

        repeat
            local detonatableC4 = getDetonatableC4(self.Player)

            if detonatableC4 then
                v1 = true
                detonatableC4:Detonate()
            end
        until not detonatableC4

        if v1 then
            Audio.ObjectLocal(self.Model.Skeleton.BoundingBox, 6036722343, {
                Volume = 1
            })
            self.SpringItemOffset:SetTarget(self.Config.Motion.Raise.Springs.ItemOffset)
            self.SpringItemRotation:SetTarget(self.Config.Motion.Raise.Springs.ItemRotation)
            self.SpringNeckRotation:SetTarget(self.Config.Motion.Raise.Springs.NeckRotation)
            delay(0.2, function()
                self.SpringItemOffset:SetTarget(self.Config.Motion.Hip.Springs.ItemOffset)
                self.SpringItemRotation:SetTarget(self.Config.Motion.Hip.Springs.ItemRotation)
                self.SpringNeckRotation:SetTarget(self.Config.Motion.Hip.Springs.NeckRotation)
            end)
            self.Model.Model.Screen.Color = Color3.fromRGB(91, 93, 105)

            return
        end
    end

    local throwableC4

    if self.Local then
        if getNumActiveC4(self.Player) >= 2 then
            return false
        end

        throwableC4 = getThrowableC4(self.Player)

        if not throwableC4 then
            error("No throwable C4 left in pool")
        end
    end

    if not self:ShootCheckConditions() then
        return false
    end

    self:DecrementAmmo()
    self:SetNextShotPossible()

    if self.Local then
        local v2 = self.UpperTorso.CFrame * Vector3.new(0, 0, -2)
        local MousePosition = self.MousePosition
        local Gravity = workspace.Gravity
        local VelocityToHitTargetWithSpeed = SimulatedPhysicsProjectile.CalculateVelocityToHitTargetWithSpeed(v2, MousePosition, 50, Gravity, false)

        throwableC4._obj.PrimaryPart.Anchored = false
        throwableC4._obj:SetPrimaryPartCFrame(CFrame.new(v2, v2 + VelocityToHitTargetWithSpeed))
        throwableC4:SetVelocity(VelocityToHitTargetWithSpeed)
        throwableC4:SetRotVelocity(-0.25 * VelocityToHitTargetWithSpeed:Cross(Vector3.new(0, 1, 0)) + Vector3.new(
            math.random() * 2 - 1,
            math.random() * 2 - 1,
            math.random() * 2 - 1
        ).Unit * 5)
        task.spawn(function()
            throwableC4:ListenForAttach()
        end)
        -- decoded: "dqkb2n5x"
        Event:FireServer("d" .. "" .. ("bvqq"):sub(3, 3):reverse() .. "" .. "" .. ("rzt2bkds52"):sub(4, 6):reverse() .. "" .. "n5x")
        self.Model.Model.Screen.Color = Color3.new(1, 0, 0)
    end

    if self.Local then
        self:BroadcastInputBegan(p10)
    end
end

function C4.ShootEnd(self, p12)
    if self.Local then
        self:BroadcastInputEnded(p12)
    end
end

function C4.ShootSound(_, p14)
    if not p14 then
    end
end

function C4.ReloadDropAmmoSound(_)
end

function C4.ReloadRefillAmmoSound(_)
end

function C4.ReloadDropAmmoVisual(_)
end

function C4.ReloadRefillAmmoVisual(_)
end

C4.ScopeBegin = false
C4.ScopeEnd = false
C4.Reload = false

return C4
