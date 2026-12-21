local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LevelSystem = require(ReplicatedStorage.Game.Level2.LevelSystem)
local LevelUtils = require(ReplicatedStorage.Game.Level2.LevelUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Format = require(ReplicatedStorage.Module.Format)
local GamepassUtils = require(ReplicatedStorage.Gamepass.GamepassUtils)
local GamepassSystem = require(ReplicatedStorage.Gamepass.GamepassSystem)
local GunShop = ReplicatedStorage.Resource.GunShop
local GunShopItem = {}

GunShopItem.__index = GunShopItem
GunShopItem.__ClassName = "GunShopItem"

function GunShopItem.new()
    local self = {}

    setmetatable(self, GunShopItem)
    self._maid = Maid.new()
    self._itemFrame = GunShop.PresetItem:Clone()
    self._maid:GiveTask(self._itemFrame)
    self._layoutOrder = 0

    local TextButton = Instance.new("TextButton")

    TextButton.BackgroundTransparency = 1
    TextButton.Text = ""
    TextButton.Size = UDim2.fromScale(1, 1)
    TextButton.Parent = self._itemFrame
    self.onMouseButton1Down = TextButton.MouseButton1Click
    self._price = 0
    self._owned = false
    self._equipped = false
    self._level = nil
    self._itemName = nil
    self._maid:GiveTask(LevelSystem.getOnLevelChangedSignal():Connect(function(player)
        if player == LocalPlayer then
            self:UpdateLevel()
        end
    end))

    return self
end

function GunShopItem.GetName(self)
    return self._itemName
end

function GunShopItem.SetName(self, p3, str)
    self._itemName = p3
    self._itemFrame.Name = p3
    self._itemFrame.Top.Title.Text = str:upper()
end

function GunShopItem.SetImageId(self, image)
    if typeof(image) == "number" then
        image = ("rbxassetid://%d"):format(image)
    end

    self._itemFrame.Top.Icon.Image = image
end

function GunShopItem.SetImageColor(self, imageColor3)
    self._itemFrame.Top.Icon.ImageColor3 = imageColor3
end

function GunShopItem.SetPrice(self, price)
    self._price = price
    self:Update()
end

function GunShopItem.SetLevel(self, level)
    self._level = level
    self:UpdateLevel()
end

function GunShopItem.SetOwned(self, owned)
    if self._owned ~= owned then
        self._owned = owned
        self:Update()
        self:UpdateLevel()
    end
end

function GunShopItem.GetEquipped(self)
    return self._equipped
end

function GunShopItem.SetEquipped(self, equipped)
    if self._equipped ~= equipped then
        self._equipped = equipped
        self:Update()
    end
end

function GunShopItem.UpdateLevel(self)
    local visible = self._level ~= nil and not self._owned

    self._itemFrame.Bottom.Level.Visible = visible

    if visible then
        self._itemFrame.Bottom.Level.Text = ("LVL %d"):format(self._level)

        local v1 = LevelUtils.yieldLevel(LocalPlayer)

        self._itemFrame.Bottom.Level.Lock.Visible = v1 < self._level
    end
end

function GunShopItem.AddRequiredGamepass(self, requiredGamepass)
    assert(requiredGamepass)

    local clone = GunShop.PresetRequiredIcon:Clone()

    clone.Parent = self._itemFrame.Bottom.RequiredContainer

    local Gamepass = GamepassUtils.GetGamepassFromEnum(requiredGamepass)

    self._maid:GivePromise(GamepassSystem.promiseImageId(Gamepass.PassId):andThen(function(assetId)
        clone.Image = ("rbxassetid://%d"):format(assetId)
        clone.Visible = true
    end):catch(warn))
    self._maid:GiveTask(clone.MouseButton1Down:Connect(function()
        GamepassUtils.PromptGamepass(requiredGamepass)
    end))
end

function GunShopItem.Update(self)
    if self._equipped then
        self._itemFrame.Bottom.Action.Text = "UNEQUIP"
        self._itemFrame.Bottom.Action.TextColor3 = Color3.fromRGB(212, 39, 39)
    elseif self._owned then
        self._itemFrame.Bottom.Action.Text = "EQUIP"
        self._itemFrame.Bottom.Action.TextColor3 = Color3.fromRGB(212, 39, 39)
    else
        if self._price == 0 then
            self._itemFrame.Bottom.Action.Text = "FREE"
        else
            self._itemFrame.Bottom.Action.Text = Format.Currency(self._price)
        end

        self._itemFrame.Bottom.Action.TextColor3 = Color3.fromRGB(112, 212, 69)
    end

    if self._owned then
        self._itemFrame.Image = "rbxassetid://5834235796"
    else
        self._itemFrame.Image = "rbxassetid://5834236192"
    end
end

function GunShopItem.GetLayoutOrder(self)
    return self._itemFrame.LayoutOrder
end

function GunShopItem.SetLayoutOrder(self, layoutOrder)
    self._itemFrame.LayoutOrder = layoutOrder
end

function GunShopItem.SetParent(self, parent)
    self._itemFrame.Parent = parent
end

function GunShopItem.Destroy(self)
    self._maid:Destroy()
    self._maid = nil
end

return GunShopItem
