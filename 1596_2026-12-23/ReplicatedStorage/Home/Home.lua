local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local CircleAction = require(ReplicatedStorage.Module.UI).CircleAction
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local SurfaceBinder = require(script.Parent.Surface.SurfaceBinder)
local HomeConsts = require(script.Parent.HomeConsts)
local HomeItemBinder
local HomeSaleUISystem = require(script.Parent.HomeUI.HomeSaleUISystem)
local DoorUtils = require(ReplicatedStorage.Door2.DoorUtils)
require(ReplicatedStorage.Game.GameUtil)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)

local function isPointInPrism(prism, cframe, p1)
    local v1 = cframe:pointToObjectSpace(prism) + p1 * 0.5

    return v1.x >= 0 and v1.x <= p1.x and v1.y >= 0 and v1.y <= p1.y and v1.z >= 0 and v1.z <= p1.z
end

local Home = {}

Home.__index = Home
Home.__ClassName = "Home"

function Home.new(obj)
    local self = {}

    setmetatable(self, Home)
    self._maid = Maid.new()
    self._obj = obj
    self._priceValue = obj:WaitForChild(HomeConsts.PRICE_VALUE_NAME)
    self._homeItemNewRemote = obj:WaitForChild(HomeConsts.HOME_ITEM_NEW_REMOTE_NAME)
    self._homePurchaseRemote = obj:WaitForChild(HomeConsts.HOME_PURCHASE_REMOTE_NAME)
    self._doorInteractRemote = obj:WaitForChild(HomeConsts.DOOR_INTERACT_REMOTE_NAME)
    self._updateCustomizingRemote = obj:WaitForChild(HomeConsts.UPDATE_CUSTOMIZING_REMOTE_NAME)
    self._homeClaimRemote = obj:WaitForChild(HomeConsts.HOME_CLAIM_REMOTE_NAME)
    self._homeUnclaimRemote = obj:WaitForChild(HomeConsts.HOME_UNCLAIM_REMOTE_NAME)
    self._permissionsFolder = obj:WaitForChild(HomeConsts.PERMISSIONS_FOLDER_NAME)
    self._setSavedSettingRemote = obj:WaitForChild(HomeConsts.SET_SAVED_SETTING_REMOTE_NAME)

    local function doIOwnThisHomeName()
        local homesOwnedFolder = LocalPlayer:FindFirstChild(HomeConsts.HOMES_OWNED_FOLDER_NAME)

        if not homesOwnedFolder then
            error("Player does not have a homes owned folder")

            return
        end

        return homesOwnedFolder:FindFirstChild(self._obj.Name) ~= nil
    end

    local Sign = self._obj:WaitForChild("SaleSign"):WaitForChild("Sign")
    local t1 = {
        Name = "Buy",
        NoRay = true,
        Timed = false,
        Dist = 16,
        PreUpdatePeriod = 0.1,
        Part = Sign,
        Callback = function(_, p3)
            if p3 then
                if self:GetOwnerId() == nil then
                    local homesOwnedFolder = LocalPlayer:FindFirstChild(HomeConsts.HOMES_OWNED_FOLDER_NAME)
                    local v2

                    if not homesOwnedFolder then
                        error("Player does not have a homes owned folder")
                        v2 = nil
                    else
                        v2 = homesOwnedFolder:FindFirstChild(self._obj.Name) ~= nil
                    end

                    if v2 then
                        self._homeClaimRemote:FireServer()
                    else
                        HomeSaleUISystem.setPrice(self._priceValue.Value)
                        HomeSaleUISystem.open()
                        self._maid._onSaleYes = HomeSaleUISystem.getOnClickYesSignal():Connect(function()
                            HomeSaleUISystem.close()
                            self._homePurchaseRemote:FireServer()
                        end)
                        self._maid._onSaleNo = HomeSaleUISystem.getOnClickNoSignal():Connect(function()
                            HomeSaleUISystem.close()
                        end)
                        self._maid._onClosed = HomeSaleUISystem.getOnClosedSignal():Connect(function()
                            self._maid._onClosed = nil
                            self._maid._onSaleYes = nil
                            self._maid._onSaleNo = nil
                        end)
                    end
                elseif self:GetOwnerId() == LocalPlayer.UserId then
                    local confirmation = Confirmation.new("Unclaim home? You will still own it, but will have to claim the land again.")

                    self._maid._confirm = confirmation
                    confirmation.Maid:GiveTask(confirmation.OnYes:Connect(function()
                        self._homeUnclaimRemote:FireServer()
                        self._maid._confirm = nil
                    end))
                    confirmation.Maid:GiveTask(confirmation.OnNo:Connect(function()
                        self._maid._confirm = nil
                    end))
                end

                return true
            end

            return false
        end,
        PreUpdateFun = function(p4)
            local enabled = false
            local name

            if not HomeSaleUISystem.isOpen() then
                if self:GetOwnerId() == nil then
                    enabled = true

                    local homesOwnedFolder = LocalPlayer:FindFirstChild(HomeConsts.HOMES_OWNED_FOLDER_NAME)
                    local v3

                    if not homesOwnedFolder then
                        error("Player does not have a homes owned folder")
                        v3 = nil
                    else
                        v3 = homesOwnedFolder:FindFirstChild(self._obj.Name) ~= nil
                    end

                    name = if v3 then "Claim" else "Buy"
                elseif self:GetOwnerId() == LocalPlayer.UserId then
                    enabled = true
                    name = "Unclaim"
                end
            end

            p4.Enabled = enabled
            p4.Name = name
        end
    }

    CircleAction.Add(t1, Sign)
    self._maid:GiveTask(function()
        CircleAction.Remove(Sign)
    end)
    self._maid:GiveTask(RxInstanceUtils.observeChildrenNamed(self._obj, "Door", function(door, _)
        self:_receiveDoorModel(door)
    end))

    return self
end

function Home._receiveDoorModel(self, door)
    local Door = DoorUtils.getInnerModel(door):FindFirstChild("Door")

    assert(Door)

    local t2 = {
        Name = "Open",
        NoRay = true,
        Timed = false,
        Dist = 10,
        PreUpdatePeriod = 0.5,
        Part = Door,
        Callback = function(p7, p8)
            if p8 then
                self._doorInteractRemote:FireServer(door, true)

                return true
            end

            if p7.Timed then
                self._doorInteractRemote:FireServer(door, false)
            end

            return false
        end,
        PreUpdateFun = function(p9)
            local v4 = DoorUtils.getPctOpen(door) ~= 0
            local rootPart = PlayerUtils.getRootPart(LocalPlayer)

            if not rootPart then
                return
            end

            local Position = rootPart.Position
            local v5 = self:IsPointInStandingPrism(Position)
            local v6 = self:HasPermissionToEnter(LocalPlayer)
            local enabled

            if v6 or v5 then
                enabled = true
                p9.Timed = false
                p9.Name = if v4 then "Close" else "Open"
            else
                local OwnerId = self:GetOwnerId()
                local v7 = OwnerId and Players:GetPlayerByUserId(OwnerId)
                local v8 = v7 and PlayerUtils.getTeamId(v7)

                if OwnerId ~= nil and v8 ~= PlayerUtils.getTeamId(LocalPlayer) then
                    enabled = true
                    p9.Timed = true
                    p9.Duration = HomeConsts.POLICE_BUST_DOOR_DURATION
                    p9.Name = "Break In"
                else
                    enabled = false
                end
            end

            p9.Enabled = enabled
        end
    }

    CircleAction.Add(t2, Door)
    self._maid:GiveTask(function()
        CircleAction.Remove(Door)
    end)
end

function Home.GetObj(self)
    return self._obj
end

function Home.GetHomeItems(self)
    if not HomeItemBinder then
        HomeItemBinder = require(script.Parent.HomeItem.HomeItemBinder)
    end

    return BinderUtils.getChildren(HomeItemBinder, self._obj)
end

function Home.AttemptCreateHomeItem(self, p13)
    assert(p13 ~= nil)
    self._homeItemNewRemote:FireServer(p13)
end

function Home.GetSurfaces(self)
    return BinderUtils.getDescendants(SurfaceBinder, self._obj)
end

function Home.IsPointInStandingPrism(self, position)
    local Surfaces = self:GetSurfaces()

    for _, surface in ipairs(Surfaces) do
        local StandingPrism, StandingPrism2 = surface:GetStandingPrism()

        if not (StandingPrism.UpVector:Dot(Vector3.new(0, 1, 0)) < -0.5) then
            local v9 = StandingPrism:pointToObjectSpace(position) + StandingPrism2 * 0.5

            if v9.x >= 0
                and v9.x <= StandingPrism2.x
                and v9.y >= 0
                and v9.y <= StandingPrism2.y
                and v9.z >= 0
                and v9.z <= StandingPrism2.z then
                return true
            end
        end
    end

    return false
end

function Home.GetArmedVault(self)
    local HomeItems = self:GetHomeItems()

    for _, homeItem in ipairs(HomeItems) do
        local _vault = homeItem._vault

        if _vault and _vault:GetIsVaultArmed() then
            return _vault
        end
    end

    return nil
end

function Home.ReplicateCustomizing(self, p18)
    self._updateCustomizingRemote:FireServer(p18)
end

function Home.GetOwnerId(self)
    return self._obj:GetAttribute(HomeConsts.OWNER_ID_ATTR_NAME)
end

function Home._getPlayerPermObj(self: table, player)
    return self._permissionsFolder:FindFirstChild((tostring(player.UserId))) or nil
end

function Home.HasPermissionToEnter(self: table, player)
    local playerPermObj = self:_getPlayerPermObj(player)

    if not playerPermObj then
        return false
    end

    return playerPermObj:GetAttribute(HomeConsts.PERMISSION_CAN_ENTER_ATTR_NAME) == true
end

function Home.HasPermissionToEdit(self: table, player)
    local playerPermObj = self:_getPlayerPermObj(player)

    if not playerPermObj then
        return false
    end

    return playerPermObj:GetAttribute(HomeConsts.PERMISSION_CAN_EDIT_ATTR_NAME) == true
end

function Home.SetSavedSetting(self: table, p24: string, p25: boolean)
    self._setSavedSettingRemote:FireServer(p24, p25)
end

function Home.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return Home
