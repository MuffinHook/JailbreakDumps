local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GunUtils = require(ReplicatedStorage.Game.GunShop.GunUtils)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)
local CrossHair = require(ReplicatedStorage.Game.CrossHair)
local Audio = require(ReplicatedStorage.Std.Audio)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local InventoryItemUtils = require(ReplicatedStorage.Inventory.InventoryItemUtils)
local TagUtils = require(ReplicatedStorage.Tag.TagUtils)
local Notification = require(ReplicatedStorage.Game.Notification)
local LightningUtils = require(ReplicatedStorage.Game.LightningUtils)
local Basic = require(script.Parent.Basic)
local Taser = require(ReplicatedStorage.Game.ItemConfig.Taser)
local GunSystemConsts = require(ReplicatedStorage.Game.ItemSystem.GunSystemConsts)
local GeomUtils = require(ReplicatedStorage.Std.GeomUtils)
local Raycast = require(ReplicatedStorage.Std.Raycast)
local Event
local Taser2 = {}

Taser2.__ClassName = "Taser"
Taser2.__index = Taser2
setmetatable(Taser2, Basic)

function Taser2.Init(self)
    Event = self.Event

    local em = self.em

    function em.tysvpdri(p2, target)
        local Equipped = ItemSystem.GetEquipped(p2)

        if Equipped ~= nil and Equipped.Draw then
            Equipped:Draw(target)
        end
    end
end

function Taser2.new(p3, p4, p5)
    local self = Basic.new(p3, p4, Taser, p5)

    setmetatable(self, Taser2)
    self.Tip = self.Model.Skeleton.Tip
    self.IgnoreList = { self.Character, self.Model }

    if not InventoryItemUtils.getAttr(self.inventoryItemValue, "NextUse") then
        InventoryItemUtils.setAttr(self.inventoryItemValue, "NextUse", os.clock())
        InventoryItemUtils.setAttr(self.inventoryItemValue, "LastUsedAt", 0)
    end

    if self.Local then
        self:SetupCrossHair()
    end

    self._customCollidableFunc = self:_buildCustomCollidableFunc()

    if self.Local then
        local shouldAddEquipTime = GunUtils.getShouldAddEquipTime(self)
        local v1 = InventoryItemUtils.getAttr(self.inventoryItemValue, "NextUse") or 0
        local v2 = InventoryItemUtils.getAttr(self.inventoryItemValue, "LastUsedAt") or 0
        local now = os.clock()

        if now < v1 then
            self:StartReloadProgressCircle(v1 - v2, os.clock() - (now - v2))

            return self
        end

        if shouldAddEquipTime then
            self.IsEquipping = true
            self:StartReloadProgressCircle(GunSystemConsts.GUN_EQUIP_TIME)
            self.maid:GiveTask(task.delay(GunSystemConsts.GUN_EQUIP_TIME, function()
                self.IsEquipping = false
            end))
        end
    end

    return self
end

function Taser2._buildCustomCollidableFunc(self)
    return function(part)
        if part.CanCollide then
            return true
        end

        if self._lastListCharacter then
            for _, ancestor in ipairs(self._lastListCharacter) do
                if part:IsDescendantOf(ancestor) then
                    return true
                end
            end
        end
    end
end

function Taser2.UpdateCrossHair(self)
    self.CrossHair:Update(self:GetMouseLocation())
end

function Taser2.SetupCrossHair(self)
    self.CrossHair = CrossHair.Make()
    self.CrossHair.Gui.Parent = self.Player.PlayerGui
    self.Maid:GiveTask(function()
        self.CrossHair:Destroy()
        self.CrossHair = nil
    end)
end

function Taser2.Heartbeat(self)
    Basic.Heartbeat(self)

    if self.Local then
        self:UpdateCrossHair()
    end
end

function Taser2.GetLeftArmPosition(_)
    return nil
end

function Taser2.Draw(self, target)
    local now = os.clock()

    if self._lastDraw and now - self._lastDraw < 1 then
        return
    end

    self._lastDraw = now

    local v3 = LightningUtils.strikePosition({
        NumSegments = 10,
        OffsetRadius = 2,
        PartWidth = 0.1,
        Transparency = 0,
        Origin = self.Tip.Position,
        Target = target,
        Color = Color3.fromRGB(175, 130, 90)
    })

    game:GetService("Debris"):AddItem(v3, 0.1)

    if self.Local then
        -- decoded: "tysvpdri"
        Event:FireServer(
            "t" .. ("zxmfymcbm"):sub(5, 5):reverse() .. "" .. "" .. ("fmvsc"):sub(3, 4):reverse():reverse():reverse():reverse():reverse() .. "" .. "" .. ("fnnrdpp"):sub(4, 6):reverse() .. "" .. "i",
            target
        )
    end
end

function Taser2.Tase(self, input)
    if self.IsEquipping then
        return false
    end

    local now = os.clock()

    if now - InventoryItemUtils.getAttr(self.inventoryItemValue, "NextUse") < 0 then
        return false
    end

    local Character = Players.LocalPlayer.Character

    if not Character then
        return false
    end

    if TagUtils.isPointInTag(Character.PrimaryPart.Position, "NoTaser") then
        if self.Local then
            Notification.new({
                Text = "Tasers not allowed here."
            })
        end

        return false
    end

    Audio.ObjectLocal(self.Tip, self.Config.Sound.taser_buzz)
    self:UpdateMousePosition()

    if self.Local then
        self.CrossHair.Spring:Accelerate(600)

        local lastListCharacter = {}

        for _, player in Players:GetPlayers() do
            if player ~= LocalPlayer and player.Character then
                table.insert(lastListCharacter, player.Character)
            end
        end

        self._lastListCharacter = lastListCharacter

        local TipPosition = self.Tip.Position
        local v4 = self.MousePosition - self.Tip.Position

        RaycastParams.new().FilterDescendantsInstances = self.IgnoreList

        local hit = Raycast.collidable(TipPosition, v4.Unit, self.Config.Range)
        local v5, Position2

        if hit then
            Position2 = hit.Position
            v5 = hit.Instance
        else
            Position2 = TipPosition + v4.Unit * self.Config.Range
        end

        if not v5 then
            local v7 = TipPosition + v4.Unit * self.Config.Range

            for _, value in lastListCharacter do
                local PrimaryPart = value.PrimaryPart

                if PrimaryPart then
                    local v8 = GeomUtils.calcRayIntersectSphere(TipPosition, v7, PrimaryPart.Position, 3)

                    if v8 then
                        v5 = value.PrimaryPart
                        Position2 = v8
                    end
                end
            end
        end

        self:Draw(Position2)

        local ReloadTime = self.Config.ReloadTime
        local v6 = now + ReloadTime

        if v5 then
            local player = PlayerUtils.getPlayerFromDescendant(v5)

            if player then
                -- decoded: "ui319z49"
                Event:FireServer(
                    "u" .. ("n3iyks"):sub(2, 3):reverse():reverse():reverse() .. "" .. "" .. ("qacz91xfe"):sub(4, 6):reverse() .. "" .. "49",
                    Position2,
                    v5,
                    player
                )
                v6 = now + self.Config.ReloadTimeHit
                self.CrossHair:Flare()
                ReloadTime = self.Config.ReloadTimeHit
            end
        end

        if self.Local then
            self:StartReloadProgressCircle(ReloadTime)
        end

        InventoryItemUtils.setAttr(self.inventoryItemValue, "LastUsedAt", now)
        InventoryItemUtils.setAttr(self.inventoryItemValue, "NextUse", v6)
        self:BroadcastInputBegan(input)
    end

    GunUtils.setLastShotTime(self.Player, workspace:GetServerTimeNow())

    return true
end

function Taser2.InputBegan(self, input, p14)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.ButtonR2 then
        self:Tase(input)
    end

    Basic.InputBegan(self, input, p14)
end

function Taser2.InputEnded(_)
end

return Taser2
