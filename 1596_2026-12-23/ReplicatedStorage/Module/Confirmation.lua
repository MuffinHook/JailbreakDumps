local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EzUtils = require(ReplicatedStorage.EzUi.EzUtils)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local Settings = require(ReplicatedStorage.Resource.Settings)
local Maid = require(ReplicatedStorage.Std.Maid)
local Signal = require(ReplicatedStorage.Std.Signal)
local Localization = require(ReplicatedStorage.Module.Localization)
local v1 = false
local t1 = {}

local function ProcessQueue()
    if #t1 > 0 then
        v1 = true
        table.remove(t1, 1):Hook()
    else
        v1 = false
    end
end

local function SelectIfGamepad(ifGamepad)
    EzUtils.selectIfGamepad(ifGamepad)
end

local Confirmation = {}

Confirmation.__index = Confirmation

function Confirmation.Init(self)
    local em = self.em
    local ConfirmationGui = ReplicatedStorage.StarterGui:FindFirstChild("ConfirmationGui")

    ConfirmationGui.Parent = LocalPlayer.PlayerGui
    Confirmation.Gui = ConfirmationGui
    ConfirmationGui.Confirmation.Background.ContainerButtons.ContainerYes.Button.Message.Text = Localization:FormatByKey("General.Yes")
    ConfirmationGui.Confirmation.Background.ContainerButtons.ContainerNo.Button.Message.Text = Localization:FormatByKey("General.No")

    function em.igplr9jn(text, p2)
        local confirmation = Confirmation.new(text, p2)

        confirmation.OnYes:Connect(function()
            confirmation = nil
        end)
        confirmation.OnNo:Connect(function()
            confirmation = nil
        end)
    end

    GameUtil.OnTeamChanged:Connect(function(p3)
        local imageColor3 = Settings.TeamColor[p3]

        Confirmation.SetColor(imageColor3)
    end)

    local imageColor3 = Settings.TeamColor[GameUtil.Team]

    Confirmation.SetColor(imageColor3)
end

function Confirmation.SetColor(imageColor3)
    local Gui = Confirmation.Gui

    Gui.Confirmation.Background.ImageColor3 = imageColor3
    Gui.Confirmation.Background.ContainerButtons.ContainerYes.Button.ImageColor3 = imageColor3
    Gui.Confirmation.Background.ContainerButtons.ContainerNo.Button.ImageColor3 = imageColor3
end

function Confirmation.new(text, p4)
    local self = {}

    setmetatable(self, Confirmation)
    self.OptionSingleChoice = p4 ~= nil and p4.SingleChoice
    self.Maid = Maid.new()
    self.OnYes = Signal.new()
    self.Maid:GiveTask(self.OnYes)

    if not self.OptionSingleChoice then
        self.OnNo = Signal.new()
        self.Maid:GiveTask(self.OnNo)
    end

    self.Text = text
    table.insert(t1, self)

    if v1 == false then
        if #t1 > 0 then
            v1 = true
            table.remove(t1, 1):Hook()

            return self
        end

        v1 = false
    end

    return self
end

function Confirmation.Hook(self)
    local Gui = Confirmation.Gui

    Gui.Enabled = true
    Gui.Confirmation.Background.ContainerMessage.Message.Text = self.Text

    local Button = Gui.Confirmation.Background.ContainerButtons.ContainerYes.Button

    EzUtils.selectIfGamepad(Button)
    self.Maid:GiveTask(Button.MouseButton1Down:Connect(function()
        self.OnYes:Fire()
        self:Destroy()
    end))

    local ContainerNo = Gui.Confirmation.Background.ContainerButtons.ContainerNo

    ContainerNo.Visible = not self.OptionSingleChoice

    local Button2 = ContainerNo.Button

    if not self.OptionSingleChoice then
        self.Maid:GiveTask(Button2.MouseButton1Down:Connect(function()
            self.OnNo:Fire()
            self:Destroy()
        end))
    end
end

function Confirmation.Destroy(self)
    if self.Maid ~= nil then
        Confirmation.Gui.Enabled = false
        self.Maid:Destroy()
        self.Maid = nil

        if #t1 > 0 then
            v1 = true
            table.remove(t1, 1):Hook()
        else
            v1 = false
        end
    end
end

return Confirmation
