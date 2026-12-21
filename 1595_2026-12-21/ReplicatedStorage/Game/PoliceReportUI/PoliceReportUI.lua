local LocalPlayer = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local Math = require(ReplicatedStorage.Module.Math)
local PoliceReportUI = {}

function PoliceReportUI.Init()
    local PoliceReportGui = ReplicatedStorage.StarterGui:FindFirstChild("PoliceReportGui")

    PoliceReportGui.Parent = LocalPlayer.PlayerGui
    PoliceReportUI.Gui = PoliceReportGui
end

function PoliceReportUI.Display(list)
    if PoliceReportUI.IsOpen() then
        PoliceReportUI.Hide()
    end

    local Gui = PoliceReportUI.Gui
    local maid = Maid.new()

    PoliceReportUI.Maid = maid

    local n1 = 0
    local List = Gui.Container.Top.List

    for layoutOrder, value in ipairs(list) do
        local text = assert(value.Title)
        local amount = assert(value.Amount)

        assert(type(amount) == "number")

        local SubTitle = value.SubTitle
        local clone = List.Preset:Clone()

        clone.LayoutOrder = layoutOrder
        clone.Parent = List
        clone.Title.Text = text
        clone.Amount.Text = Math.FormatMoney(amount)

        if SubTitle ~= nil then
            clone.SubTitle.Text = SubTitle
        end

        clone.SubTitle.Visible = SubTitle ~= nil
        clone.Visible = true
        maid:GiveTask(clone)
        n1 += amount
    end

    Gui.Container.Bottom.Container.Sum.Text = ("+%s"):format(Math.FormatMoney(n1))
    maid:GiveTask(Gui.Container.Close.MouseButton1Down:Connect(function()
        PoliceReportUI.Hide()
    end))
    Gui.Enabled = true
    delay(5, function()
        if maid == PoliceReportUI.Maid then
            PoliceReportUI.Hide()
        end
    end)
end

function PoliceReportUI.Hide()
    local Gui = PoliceReportUI.Gui

    if PoliceReportUI.IsOpen() then
        PoliceReportUI.Maid:Destroy()
        PoliceReportUI.Maid = nil
        Gui.Enabled = false
    end
end

function PoliceReportUI.IsOpen()
    return PoliceReportUI.Maid ~= nil
end

return PoliceReportUI
