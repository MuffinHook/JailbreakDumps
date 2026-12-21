local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local HomeItemConsts = require(script.Parent.HomeItemConsts)
local HomeItemUtils = require(script.Parent.HomeItemUtils)
local HomeBinder = require(script.Parent.Parent.HomeBinder)
local Fabricate = script.Parent.Fabricate
local HomeItem = {}

HomeItem.__index = HomeItem
HomeItem.__ClassName = "HomeItem"

function HomeItem.new(obj)
    local self = {}

    setmetatable(self, HomeItem)
    RxInstanceUtils.yieldForProperty(obj, "PrimaryPart")
    self._maid = Maid.new()
    self._obj = obj
    self._placeRemote = obj:WaitForChild(HomeItemConsts.PLACE_REMOTE_NAME)
    self._deleteRemote = obj:WaitForChild(HomeItemConsts.DELETE_REMOTE_NAME)
    self._ownerIdValue = obj:WaitForChild(HomeItemConsts.OWNER_ID_VALUE_NAME)
    self._upDotValue = obj:WaitForChild(HomeItemConsts.UP_DOT_VALUE_NAME)
    self._isPlacedValue = obj:WaitForChild(HomeItemConsts.IS_PLACED_VALUE_NAME)
    self._isGhostValue = obj:WaitForChild(HomeItemConsts.IS_GHOST_VALUE_NAME)
    self._damageRemote = nil
    self._isBeingDragged = false
    self._offsetCF = CFrame.new(0, -obj.PrimaryPart.Size.Y * 0.5, 0):Inverse()

    local child = Fabricate:FindFirstChild(self._obj.Name)

    if child then
        require(child).setup(self)
    end

    return self
end

function HomeItem.GetHome(self)
    return HomeBinder:Get(self._obj.Parent)
end

function HomeItem.GetOwner(self)
    local Value = self._ownerIdValue.Value

    return (Players:GetPlayerByUserId(Value))
end

function HomeItem.GetObj(self)
    return self._obj
end

function HomeItem.TranslateCf(self, p5)
    return p5 * self._offsetCF
end

function HomeItem.UntranslateCf(self, p7)
    return p7 * self._offsetCF:Inverse()
end

function HomeItem.SetCFrame(self, cframe)
    self._obj:SetPrimaryPartCFrame(cframe)
end

function HomeItem.SetServerCFrame(self, serverCFrame)
    self._placeRemote:FireServer(serverCFrame)
end

function HomeItem.CacheSurfaces(self)
    local Home = self:GetHome()

    assert(Home ~= nil)
    self._cacheSurfaces = Home:GetSurfaces()
end

function HomeItem.ClearCacheSurfaces(self)
    self._cacheSurfaces = nil
end

function HomeItem.IsWithinBoundsCached(self, p13)
    return HomeItemUtils.isWithinBounds(self._obj.PrimaryPart, p13, self._cacheSurfaces)
end

function HomeItem.IsValidUpDot(self, p15)
    return math.abs(p15 - self._upDotValue.Value) < 0.1
end

function HomeItem.AttemptDelete(self)
    self._deleteRemote:FireServer()
end

function HomeItem.Damage(self)
    if not self._damageRemote then
        self._damageRemote = self._obj:FindFirstChild(HomeItemConsts.DAMAGE_REMOTE_NAME)
    end

    if self._damageRemote then
        self._damageRemote:FireServer()
        Audio.ObjectLocal(self._obj.PrimaryPart, 2837091387, {
            Volume = 1
        })
    end
end

function HomeItem.SetBeingDragged(self, isBeingDragged)
    self._isBeingDragged = isBeingDragged
end

function HomeItem.IsBeingDragged(self)
    return self._isBeingDragged
end

function HomeItem.GetGhosted(self)
    return self._isGhostValue.Value
end

function HomeItem.IsPlaced(self)
    return self._isPlacedValue.Value
end

function HomeItem.Destroy(self)
    local _maid = self._maid

    assert(_maid ~= nil)
    self._maid = nil
    _maid:Destroy()
end

return HomeItem
