local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local TextService = game:GetService("TextService")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local Maid = require(ReplicatedStorage.Std.Maid)
local Audio = require(ReplicatedStorage.Std.Audio)
local TypeWrite = require(ReplicatedStorage.Game.TypeWrite)
require(ReplicatedStorage.Game.GameUtil)
require(ReplicatedStorage.Resource.Settings)
local RobberyConsts = require(ReplicatedStorage.Robbery.RobberyConsts)
local TaskConsts = require(ReplicatedStorage.Task.TaskConsts)
local TaskService = require(ReplicatedStorage.Task.TaskService)
local n1 = 0
local CurrentCamera = workspace.CurrentCamera
local vector2 = Vector2.new(1539, 804)
local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Linear)

local function getBox(p1: Vector2)
    return (math.min(p1.X, p1.Y))
end

local function getScreenRatio()
    local ViewportSize = CurrentCamera.ViewportSize

    return math.min(ViewportSize.X, ViewportSize.Y) / math.min(vector2.X, vector2.Y)
end

local function ScaleNotification(p2)
    p2.Message.TextSize = math.floor(24 * (CurrentCamera.ViewportSize.Y / vector2.Y))

    local UIStroke = p2.UIStroke
    local ViewportSize = CurrentCamera.ViewportSize

    UIStroke.Thickness = math.min(ViewportSize.X, ViewportSize.Y) / math.min(vector2.X, vector2.Y) * 3
end

local t1 = {}
local t2 = {}

local function ProcessQueue()
    if #t1 > 0 then
        local v1 = table.remove(t1, 1)

        table.insert(t2, v1)
        v1:Hook()
    end
end

local t3 = {
    Default = {
        Sound = 131184732929614,
        Color = Color3.fromRGB(249, 210, 49)
    },
    Alert = {
        Sound = 700153902,
        TimePosition = 0.07,
        Color = Color3.fromRGB(249, 92, 49)
    },
    Boss = {
        Sound = 1843025542,
        Color = Color3.fromRGB(255, 30, 0)
    },
    Gift = {
        Sound = 2671105631,
        Color = Color3.fromRGB(0, 255, 0)
    }
}
local Notification = {}

Notification.__index = Notification

function Notification.Init(self)
    local NotificationGui = ReplicatedStorage.StarterGui:FindFirstChild("NotificationGui")

    NotificationGui.Parent = LocalPlayer.PlayerGui
    NotificationGui.DisplayOrder = 9
    Notification.Gui = NotificationGui
    Notification.Templates = NotificationGui:WaitForChild("Templates")

    local Container = NotificationGui.Container

    local function updateContainer()
        local isSmallScreen = EzUtils.isSmallScreen()
        local yOffset = if isSmallScreen then 29 else 0

        if TaskService.getText() then
            yOffset += if isSmallScreen then 28 else 60
        end

        TweenService:Create(Container, TweenInfo.new(0.2), {
            Position = UDim2.new(0.5, 0, 0, yOffset)
        }):Play()
    end

    CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        for _, value in t2 do
            local Frame = value.Frame

            Frame.Message.TextSize = math.floor(24 * (CurrentCamera.ViewportSize.Y / vector2.Y))

            local UIStroke = Frame.UIStroke
            local ViewportSize = CurrentCamera.ViewportSize

            UIStroke.Thickness = math.min(ViewportSize.X, ViewportSize.Y) / math.min(vector2.X, vector2.Y) * 3
        end

        updateContainer()
    end)
    TaskService.changed:Connect(function()
        local duration = if TaskService.getText() then 0 else TaskConsts.COLLAPSE_TIME + TaskConsts.LEAVE_TIME

        task.delay(duration, updateContainer)
    end)
    task.spawn(updateContainer)
end

local function GetTextLines(text)
    local GetTextBoundsParams = Instance.new("GetTextBoundsParams")

    GetTextBoundsParams.Text = text
    GetTextBoundsParams.Font = Font.new(
        "rbxasset://fonts/families/SourceSansPro.json",
        Enum.FontWeight.Bold,
        Enum.FontStyle.Italic
    )
    GetTextBoundsParams.Size = 24
    GetTextBoundsParams.Width = 312

    return (math.ceil(TextService:GetTextBoundsAsync(GetTextBoundsParams).Y / 24))
end

function Notification.notifyBoss(self, p5)
    local Gui = Notification.Gui
    local clone = Notification.Templates.BossAlert:Clone()
    local v2 = self[1] and RobberyConsts.PRETTY_NAME[self[1]] or ""

    if p5 then
        clone.TitleMessage.Text = "CRIME BOSS ALERT"
        clone.OpenMessage.Text = "The " .. v2 .. " is about to open"
    else
        clone.TitleMessage.Text = "ROBBERY ALERT"
        clone.OpenMessage.Text = "The " .. v2 .. " is open"
    end

    for layoutOrder, value in self do
        local v3 = RobberyConsts.DATA_ROBBERY[value]

        if v3 then
            local clone2 = Notification.Templates.RobberyFrame:Clone()

            clone2.LayoutOrder = layoutOrder
            clone2.ImageLabel.RobberyIcon.Image = "rbxassetid://" .. v3.imageId
            clone2.Visible = true
            clone2.Parent = clone.ListFrame
        end
    end

    ContentProvider:PreloadAsync(clone:GetDescendants())
    clone.LayoutOrder = 10
    clone.Parent = Gui.Container

    if Gui.Enabled then
        Audio.ObjectLocal(Gui, 1837831357, {
            Volume = 0.15,
            YieldForLoaded = true
        })
    end

    for _, descendant in clone:GetDescendants() do
        if descendant:IsA("TextLabel") then
            descendant.TextTransparency = 1
            TweenService:Create(descendant, tweenInfo, {
                TextTransparency = 0
            }):Play()
        elseif descendant:IsA("ImageLabel") then
            descendant.ImageTransparency = 1
            TweenService:Create(descendant, tweenInfo, {
                ImageTransparency = 0
            }):Play()
        end
    end

    clone.Visible = true
    task.delay(3.5, function()
        for _, descendant in clone:GetDescendants() do
            if descendant:IsA("TextLabel") then
                TweenService:Create(descendant, tweenInfo, {
                    TextTransparency = 1
                }):Play()
            elseif descendant:IsA("ImageLabel") then
                TweenService:Create(descendant, tweenInfo, {
                    ImageTransparency = 1
                }):Play()
            end
        end

        task.wait(tweenInfo.Time)
        clone:Destroy()
    end)
end

local function getNumOfNotificationsWith(text)
    local total = 0

    for _, value in t2 do
        if value.Text == text then
            total += 1
        end
    end

    for _, value in t1 do
        if value.Text == text then
            total += 1
        end
    end

    return total
end

function Notification.new(p6: table)
    assert(p6 ~= nil)
    assert(p6.Text ~= nil)

    if p6.Duration == nil then
        p6.Duration = math.min(5, 4 * utf8.len(p6.Text) / 50)
    end

    if p6.Style == nil then
        p6.Style = "Default"
    end

    if not t3[p6.Style] then
        warn("INVALID NOTIFICATION STYLE FOR STRING:", p6.Text)
        p6.Style = "Default"
    end

    if p6.Style == "Default" and getNumOfNotificationsWith(p6.Text) >= 3 then
        return
    end

    assert(p6.Duration ~= nil)
    assert(p6.Style ~= nil)

    local self = {}

    setmetatable(self, Notification)
    self.Maid = Maid.new()
    self.Text = p6.Text
    self.Duration = p6.Duration
    self.Style = p6.Style
    table.insert(t1, self)

    if #t2 < 3 and #t1 > 0 then
        local v4 = table.remove(t1, 1)

        table.insert(t2, v4)
        v4:Hook()
    end

    return self
end

function Notification.Hook(self)
    n1 += 1

    local Gui = Notification.Gui
    local clone = Notification.Templates.Notification:Clone()
    local v5 = t3[self.Style]

    self.Frame = clone
    clone.Visible = true
    clone.UIStroke.Color = v5.Color
    clone.LayoutOrder = -n1
    clone.Message.Text = self.Text
    clone.Message.MaxVisibleGraphemes = 0

    local Size = clone.Size
    local TextLines = GetTextLines(self.Text)

    if TextLines > 1 then
        local v6 = 1 + 0.5 * (TextLines - 1)

        Size = UDim2.fromScale(clone.Size.X.Scale, clone.Size.Y.Scale * v6)
    end

    clone.Message.TextSize = math.floor(24 * (CurrentCamera.ViewportSize.Y / vector2.Y))

    local UIStroke = clone.UIStroke
    local ViewportSize = CurrentCamera.ViewportSize

    UIStroke.Thickness = math.min(ViewportSize.X, ViewportSize.Y) / math.min(vector2.X, vector2.Y) * 3
    clone.Size = UDim2.fromScale(clone.Size.X.Scale, 0)
    TweenService:Create(clone, TweenInfo.new(0.2, 0), {
        Size = Size
    }):Play()

    local Sound = Instance.new("Sound")

    Sound.SoundId = ("rbxassetid://%d"):format(215658476)
    Sound.Volume = 0.3
    Sound.Parent = clone
    self.Maid:GiveTask(Sound)
    clone.Parent = Gui.Container

    local n2 = 1

    self.Maid:GiveTask(TypeWrite(self.Text, function(p8)
        if self.Maid == nil then
            return false
        end

        if n2 == 1 and Gui.Enabled then
            Sound:Play()
        end

        n2 = n2 % 3 + 1
        clone.Message.MaxVisibleGraphemes = #p8
    end, 50))

    if Gui.Enabled then
        Audio.ObjectLocal(Gui, v5.Sound, {
            Volume = 0.25,
            TimePosition = v5.TimePosition or 0
        })
    end

    task.delay(self.Duration, function()
        self:Destroy()
    end)
end

function Notification.Destroy(self)
    if self.Maid ~= nil then
        TweenService:Create(self.Frame, tweenInfo, {
            BackgroundTransparency = 1
        }):Play()
        TweenService:Create(self.Frame.Message, tweenInfo, {
            TextTransparency = 1
        }):Play()
        TweenService:Create(self.Frame.UIStroke, tweenInfo, {
            Transparency = 1
        }):Play()
        task.delay(tweenInfo.Time, function()
            self.Frame:Destroy()

            local index = table.find(t2, self)

            if index then
                table.remove(t2, index)
            end

            self.Maid:Destroy()
            self.Maid = nil

            if #t1 > 0 then
                local v7 = table.remove(t1, 1)

                table.insert(t2, v7)
                v7:Hook()
            end
        end)
    end
end

return Notification
