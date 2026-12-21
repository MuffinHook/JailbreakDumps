local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Window = require(ReplicatedStorage.Module.Window.Window)
local GameUtil = require(ReplicatedStorage.Game.GameUtil)
local Format = require(ReplicatedStorage.Module.Format)
local Interval = require(ReplicatedStorage.Std.Interval)
local Settings = require(ReplicatedStorage.Resource.Settings)
local t1 = {
    "ACE",
    "RACER",
    "HENRY",
    "HARLEY",
    "ROMEO",
    "DAVE",
    "MAX",
    "ZEUS",
    "SCOOTER",
    "RUFUS",
    "OREO",
    "OSCAR",
    "ATHENA",
    "DAISY",
    "COCO",
    "LILY",
    "OLIVE",
    "WILLOW",
    "SIERRA",
    "MISTY",
    "LUCY",
    "LACEY",
    "GRACIE",
    "MOLLY"
}
local AdoptionStandUI = {}

function AdoptionStandUI.init()
    local AdoptionStandGui = ReplicatedStorage.StarterGui:FindFirstChild("AdoptionStandGui")

    AdoptionStandGui.Parent = LocalPlayer.PlayerGui
    AdoptionStandUI.gui = AdoptionStandGui

    local window = Window.new()

    window:GetOnOpenedSignal():Connect(AdoptionStandUI._open)
    window:GetOnClosedSignal():Connect(AdoptionStandUI._close)
    AdoptionStandUI._window = window
    GameUtil.getCenterWindowGroup():Add(window)
end

function AdoptionStandUI.setTitle(text)
    assert(text ~= nil)
    AdoptionStandUI.gui.Container.Right.Title.TextLabel.Text = text
end

function AdoptionStandUI.setImageId(assetId)
    assert(assetId ~= nil)
    AdoptionStandUI.gui.Container.Left.Icon.ImageLabel.Image = ("rbxassetid://%d"):format(assetId)
end

function AdoptionStandUI.setPrice(price)
    AdoptionStandUI.gui.Container.Right.Price.TextLabel.Text = price ~= nil and Format.Currency(price) or "FREE"
end

function AdoptionStandUI.setFirstAdopt(firstAdopt)
    assert(firstAdopt ~= nil)
    assert(type(firstAdopt) == "boolean")
    AdoptionStandUI.gui.Container.Right.Adopt.TextLabel.Text = if firstAdopt then "ADOPT" else "RE-ADOPT"
end

function AdoptionStandUI.setDescriptionTeam(descriptionTeam)
    local v1

    if descriptionTeam == Settings.EnumTeam.Criminal then
        v1 = "criminal"
    elseif descriptionTeam == Settings.EnumTeam.Police then
        v1 = "police"
    else
        error("Invalid teamId for `setDescriptionTeam`")
    end

    AdoptionStandUI.gui.Container.Right.Description.TextLabel.Text = ("This breed does more damage when playing on the %s team!"):format(v1)
end

function AdoptionStandUI.getName()
    local TextBox = AdoptionStandUI.gui.Container.Left.DogName.TextBox
    local Text = TextBox.Text

    if #Text == 0 then
        Text = TextBox.PlaceholderText:match("%w+")
    end

    if #Text == 0 then
        Text = nil
    end

    if Text then
        Text = Text:upper()
    end

    return Text
end

function AdoptionStandUI.setName(text)
    AdoptionStandUI.gui.Container.Left.DogName.TextBox.Text = text
end

function AdoptionStandUI._open()
    assert(AdoptionStandUI._maid == nil)

    local maid = Maid.new()

    AdoptionStandUI._maid = maid

    local gui = AdoptionStandUI.gui

    gui.Enabled = true
    maid:GiveTask(function()
        gui.Enabled = false
    end)

    local TextBox = gui.Container.Left.DogName.TextBox

    maid:GiveTask(TextBox:GetPropertyChangedSignal("Text"):Connect(function()
        local Text = TextBox.Text

        if #Text > 10 then
            Text = Text:sub(1, 10)
        end

        TextBox.Text = Text
    end))

    local v2 = t1[math.random(1, #t1)]
    local n1 = 0

    maid:GiveTask(Interval.every(0.5):Connect(function()
        n1 = n1 % 3 + 1
        TextBox.PlaceholderText = ("%s%s"):format(v2, ("."):rep(n1))
    end))
    maid:GiveTask(gui.Container.Close.MouseButton1Down:Connect(function()
        AdoptionStandUI.close()
    end))
end

function AdoptionStandUI._close()
    assert(AdoptionStandUI._maid ~= nil)

    local _maid = AdoptionStandUI._maid

    AdoptionStandUI._maid = nil
    _maid:Destroy()
end

function AdoptionStandUI.open()
    AdoptionStandUI._window:Open()
end

function AdoptionStandUI.close()
    AdoptionStandUI._window:Close()
end

function AdoptionStandUI.isOpen()
    return AdoptionStandUI._window:IsOpen()
end

function AdoptionStandUI.getOnClosedSignal()
    return AdoptionStandUI._window:GetOnClosedSignal()
end

function AdoptionStandUI.getOnClickAdoptSignal()
    return AdoptionStandUI.gui.Container.Right.Adopt.MouseButton1Down
end

return AdoptionStandUI
