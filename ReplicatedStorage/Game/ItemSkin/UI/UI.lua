local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemSkinUIUtils = require(script.Parent.ItemSkinUIUtils)
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local ViewportSlider = require(ReplicatedStorage.Game.Garage.GarageUI.ViewportSlider)
local ItemSkin = require(ReplicatedStorage.Game.ItemSkin.ItemSkin)
require(ReplicatedStorage.Game.ItemSkin.ItemSkinIds)
local ItemSkinList = require(ReplicatedStorage.Game.ItemSkin.ItemSkinList)
local ItemSystem = require(ReplicatedStorage.Game.ItemSystem.ItemSystem)

local function comma(p1)
    local v1, v2, v3 = string.match(p1, "^([^%d]*%d)(%d*)(.-)$")

    return v1 .. v2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v3
end

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local function Anchor(parent, anchored)
    for _, child in next, parent:GetChildren() do
        if child:IsA("BasePart") then
            child.Anchored = anchored
        end

        Anchor(child, anchored)
    end
end

local function ItemFrameGen(p2, p3)
    local Frame = p3.Frame
    local TextLabel = Instance.new("TextLabel")

    TextLabel.Size = UDim2.new(1, 0, 0, 20)
    TextLabel.Position = UDim2.new(0, 0, 0, 5)
    TextLabel.Text = p2.Name
    TextLabel.BackgroundTransparency = 1
    TextLabel.TextColor3 = Color3.new(1, 1, 1)
    TextLabel.Font = Enum.Font.SourceSansBold
    TextLabel.TextSize = 20
    TextLabel.Parent = Frame

    if p2.Price then
        local TextLabel = Instance.new("TextLabel")

        TextLabel.Size = UDim2.new(1, 0, 0.2, 0)
        TextLabel.Position = UDim2.new(0, 0, 0.75, 0)

        local Price = p2.Price
        local v4, v6, v7 = string.match(Price, "^([^%d]*%d)(%d*)(.-)$")

        TextLabel.Text = ("$%s"):format(v4 .. v6:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v7)
        TextLabel.BackgroundTransparency = 1
        TextLabel.TextColor3 = Color3.new(0, 1, 0)
        TextLabel.TextStrokeTransparency = 0.5
        TextLabel.TextStrokeColor3 = Color3.fromRGB(11, 111, 0)
        TextLabel.Font = Enum.Font.SourceSansBold
        TextLabel.TextScaled = true
        TextLabel.Parent = Frame
        p3.TextLabelPrice = TextLabel

        local TextButton = Instance.new("TextButton")

        TextButton.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
        TextButton.TextColor3 = Color3.new(1, 1, 1)
        TextButton.Size = UDim2.new(0.8, 0, 0.2, 0)
        TextButton.Position = UDim2.new(0.1, 0, 0.75, 0)

        local Price2 = p2.Price
        local v5, v8, v9 = string.match(Price2, "^([^%d]*%d)(%d*)(.-)$")

        TextButton.Text = ("Buy $%s"):format(v5 .. v8:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. v9)
        TextButton.BorderSizePixel = 0
        TextButton.Font = Enum.Font.SourceSansBold
        TextButton.TextScaled = true
        TextButton.Visible = false
        TextButton.Parent = Frame
        p3.TextButtonBuy = TextButton
    end
end

local function UpdateItemFrame(p4, p5)
    local owned = ItemSkin.DoesPlayerOwn(p4.Name)

    p5.Owned = owned

    if owned then
        local TextLabelPrice = p5.TextLabelPrice

        TextLabelPrice.Text = "OWNED"
        TextLabelPrice.TextColor3 = Color3.fromRGB(230, 230, 230)
        TextLabelPrice.TextStrokeTransparency = 1
        TextLabelPrice.Font = Enum.Font.SourceSansBold
    end
end

local function GetInstance(p6)
    local LocalEquipped = ItemSystem.GetLocalEquipped()

    if LocalEquipped == nil then
        error("Player has no item equipped.")
    end

    local __ClassName = LocalEquipped.__ClassName

    return ItemSkinUIUtils.getModel(p6.Name, __ClassName)
end

local function ViewportUpdate(p7, p8)
    local now = tick()

    p7.CFrame = CFrame.Angles(0, now % 6.283185307179586, 0) * CFrame.Angles(math.sin(now * 0.5) * 0.25 - 0.3, 0, 0) * CFrame.new(
        0,
        0,
        p8.Skeleton.BoundingBox.Size.Magnitude * 0.8
    )
end

local UI = {}

UI.OnSkinClick = Signal.new()
UI.OnSkinBuyClick = Signal.new()
UI.OnClosed = Signal.new()
UI.IsOpen = false

function UI.Init()
end

function UI.Open()
    if UI.IsOpen == true then
        error("Already open!")
    end

    UI.IsOpen = true
    UI.Maid = Maid.new()

    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.Parent = LocalPlayer.PlayerGui
    UI.Maid:GiveTask(ScreenGui)

    local UIListLayout = Instance.new("UIListLayout")

    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Padding = UDim.new(0.02, 0)
    UIListLayout.FillDirection = Enum.FillDirection.Vertical
    UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
    UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    UIListLayout.Parent = ScreenGui

    local t1 = {}

    for _, value in ipairs(ItemSkinList) do
        if not value.Hidden or ItemSkin.DoesPlayerOwn(value.Name) then
            table.insert(t1, {
                Name = value.Name,
                Price = value.Price
            })
        end
    end

    local v10

    local function ClearSelection()
        if v10 then
            v10.TextButtonBuy.Visible = false
            v10 = nil
        end
    end

    local viewportSlider = ViewportSlider.new(t1, ItemFrameGen, GetInstance, ViewportUpdate)

    viewportSlider:SetParent(ScreenGui)
    UI.mViewportSlider = viewportSlider
    UI.Maid:GiveTask(UI.mViewportSlider)

    for i = 1, #viewportSlider.ListItem do
        local item = viewportSlider.ListItem[i]
        local viewport = viewportSlider.Viewports[i]

        local function OnClick()
            if v10 then
                v10.TextButtonBuy.Visible = false
                v10 = nil
            end

            UI.OnSkinBuyClick:Fire(item)
        end

        UI.Maid:GiveTask(viewport.TextButtonBuy.MouseButton1Down:Connect(OnClick))

        local owned = ItemSkin.DoesPlayerOwn(item.Name)

        viewport.Owned = owned

        if owned then
            local TextLabelPrice = viewport.TextLabelPrice

            TextLabelPrice.Text = "OWNED"
            TextLabelPrice.TextColor3 = Color3.fromRGB(230, 230, 230)
            TextLabelPrice.TextStrokeTransparency = 1
            TextLabelPrice.Font = Enum.Font.SourceSansBold
        end

        if i == 1 then
            spawn(function()
                local Frame = viewport.Frame

                EzUtils.selectIfGamepad(Frame)
            end)
        end
    end

    UI.Maid:GiveTask(viewportSlider.OnMouseClick:Connect(function(p9, p10)
        if v10 then
            v10.TextButtonBuy.Visible = false
            v10 = nil
        end

        if not p10.Owned then
            p10.TextButtonBuy.Visible = true
        end

        UI.OnSkinClick:Fire(p9)

        local TextButtonBuy = p10.TextButtonBuy

        EzUtils.selectIfGamepad(TextButtonBuy)
        v10 = p10
    end))
    UI.Maid:GiveTask(RunService.Heartbeat:Connect(function()
        UI.Heartbeat()
    end))
end

function UI.Heartbeat()
    UI.mViewportSlider:Update()
end

function UI.UpdateOwned()
    local mViewportSlider = UI.mViewportSlider

    if mViewportSlider == nil then
        return false
    end

    for i = 1, #mViewportSlider.ListItem do
        local item = mViewportSlider.ListItem[i]
        local viewport = mViewportSlider.Viewports[i]
        local owned = ItemSkin.DoesPlayerOwn(item.Name)

        viewport.Owned = owned

        if owned then
            local TextLabelPrice = viewport.TextLabelPrice

            TextLabelPrice.Text = "OWNED"
            TextLabelPrice.TextColor3 = Color3.fromRGB(230, 230, 230)
            TextLabelPrice.TextStrokeTransparency = 1
            TextLabelPrice.Font = Enum.Font.SourceSansBold
        end
    end
end

function UI.Close()
    if UI.IsOpen ~= true then
        error("Not open!")
    end

    UI.IsOpen = false
    UI.Maid:Destroy()
    UI.Maid = nil
    UI.OnClosed:Fire()
end

return UI
