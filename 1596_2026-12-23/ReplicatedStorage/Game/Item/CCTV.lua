local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BountyBoardService = require(ReplicatedStorage.Bounty.BountyBoardService)
require(ReplicatedStorage.CCTV.CCTVService)
local Basic = require(script.Parent.Basic)
local t1 = {}

t1.Motion = {
    Hip = {
        Springs = {
            ItemOffset = Vector3.new(0.9, 0.6, -1.5),
            ItemRotation = Vector3.new(),
            NeckRotation = Vector3.new(),
            WaistRotation = Vector3.new()
        }
    },
    RightWristRotation = CFrame.new(),
    LeftWristRotation = CFrame.new()
}

local CCTV = {}

CCTV.__ClassName = "CCTV"
CCTV.__index = CCTV
setmetatable(CCTV, Basic)

function CCTV.new(p1, p2, p3)
    local self = Basic.new(p1, p2, t1, p3)

    setmetatable(self, CCTV)
    self:DefaultDisableCamLock()

    if self.Local then
        self:_showGui()
    end

    return self
end

function CCTV._showGui(self)
    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.Name = "BountyBoard"
    ScreenGui.Parent = Players.LocalPlayer:FindFirstChild("PlayerGui")
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.DisplayOrder = 5
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Enabled = true

    local Frame = Instance.new("Frame")

    Frame.BackgroundTransparency = 0.75
    Frame.BackgroundColor3 = Color3.new(0, 0, 0)
    Frame.BorderSizePixel = 0
    Frame.Name = "Container"
    Frame.Size = UDim2.fromScale(0.5, 0.4)
    Frame.Position = UDim2.fromScale(0.5, 0.5)
    Frame.AnchorPoint = Vector2.new(0.5, 0.5)
    Frame.Parent = ScreenGui

    local UICorner = Instance.new("UICorner")

    UICorner.CornerRadius = UDim.new(0, 12)
    UICorner.Parent = Frame

    local UIStroke = Instance.new("UIStroke")

    UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    UIStroke.Color = Color3.new(0.3, 0.3, 0.3)
    UIStroke.Thickness = 2
    UIStroke.Transparency = 0.5
    UIStroke.Parent = Frame

    local UIPadding = Instance.new("UIPadding")

    UIPadding.PaddingTop = UDim.new(0, 10)
    UIPadding.PaddingBottom = UDim.new(0, 10)
    UIPadding.PaddingLeft = UDim.new(0, 10)
    UIPadding.PaddingRight = UDim.new(0, 10)
    UIPadding.Parent = Frame

    local topBounties = BountyBoardService.getTopBounties(6)
    local TextLabel = Instance.new("TextLabel")

    TextLabel.Name = "Title"
    TextLabel.BackgroundTransparency = 1
    TextLabel.Size = UDim2.new(1, 0, 0.15, 0)
    TextLabel.Position = UDim2.new(0.5, 0, 0, 0)
    TextLabel.AnchorPoint = Vector2.new(0.5, 0)
    TextLabel.Text = if #topBounties == 0 then "No criminals have a bounty" else "Bounty board. Arrest to collect!"
    TextLabel.TextColor3 = Color3.new(1, 1, 1)
    TextLabel.Font = Enum.Font.Bangers
    TextLabel.TextScaled = true
    TextLabel.TextWrapped = true
    TextLabel.TextXAlignment = Enum.TextXAlignment.Center
    TextLabel.TextYAlignment = Enum.TextYAlignment.Center
    TextLabel.Parent = Frame

    local Frame2 = Instance.new("Frame")

    Frame2.BackgroundTransparency = 1
    Frame2.Name = "ContentFrame"
    Frame2.Size = UDim2.new(1, 0, 0.8, 0)
    Frame2.Position = UDim2.new(0, 0, 0.2, 0)
    Frame2.Parent = Frame

    local UIListLayout = Instance.new("UIListLayout")

    UIListLayout.Name = "UIListLayout"
    UIListLayout.FillDirection = Enum.FillDirection.Horizontal
    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Wraps = true
    UIListLayout.Padding = UDim.new(0.05, 0)
    UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
    UIListLayout.Parent = Frame2
    BountyBoardService.updateGui(Frame2, topBounties)
    self.maid:GiveTask(ScreenGui)
end

function CCTV.GetLeftArmPosition(_)
    return nil
end

function CCTV.InputBegan(self, input, p7)
    Basic.InputBegan(self, input, p7)
end

function CCTV.InputEnded(_)
end

return CCTV
