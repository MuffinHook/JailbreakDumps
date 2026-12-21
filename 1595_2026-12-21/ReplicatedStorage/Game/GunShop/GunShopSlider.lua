local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local GunShop = ReplicatedStorage.Resource.GunShop
local GunShopSlider = {}

GunShopSlider.__index = GunShopSlider

function GunShopSlider.new()
    local self = {}

    setmetatable(self, GunShopSlider)
    self._maid = Maid.new()

    local clone = GunShop.PresetSlider:Clone()

    clone.Name = "Slider"
    self._sliderFrame = clone
    self._maid:GiveTask(clone)

    local UIListLayout = clone.UIListLayout

    self._maid:GiveTask(UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        clone.CanvasSize = UDim2.new(0, UIListLayout.AbsoluteContentSize.X + 20, 1, 0)
    end))
    self._listItem = {}

    return self
end

function GunShopSlider.AddItem(self, item)
    item:SetLayoutOrder((if #self._listItem > 0 then self._listItem[#self._listItem]:GetLayoutOrder() else 0) + 1)
    item:SetParent(self._sliderFrame)
    table.insert(self._listItem, item)
end

function GunShopSlider.SetParent(self, parent)
    self._sliderFrame.Parent = parent
end

function GunShopSlider.Destroy(self)
    for _, item in ipairs(self._listItem) do
        item:Destroy()
    end

    self._maid:Destroy()
    self._maid = nil
end

return GunShopSlider
