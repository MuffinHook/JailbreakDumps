local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Promise = require(ReplicatedStorage.Std.Promise)
local Signal = require(ReplicatedStorage.Std.Signal)
local Players = game:GetService("Players")
local CmdrPermission = require(script.Parent.CmdrPermission)
local CmdrGuiUtils = require(ReplicatedStorage.CmdrExt.CmdrGuiUtils)
local v1, CmdrClient
local loaded = false
local signal = Signal.new()

local function setupClickableAutocomplete(value)
    local Window = require(ReplicatedStorage.CmdrClient.CmdrInterface.Window)

    local function applyAutocomplete()
        Window:BeginInput({
            Position = Vector3.new(0, 0, 0),
            KeyCode = Enum.KeyCode.Tab,
            UserInputType = Enum.UserInputType.Keyboard
        }, false)
    end

    local Autocomplete = value:WaitForChild("Autocomplete")

    local function hookSuggestionButton(child)
        if child:IsA("TextButton") then
            child.Activated:Connect(function()
                local AutoComplete = Window.AutoComplete

                for selectedItem, item in AutoComplete.Items do
                    if item.gui == child then
                        AutoComplete.SelectedItem = selectedItem
                        Window:BeginInput({
                            Position = Vector3.new(0, 0, 0),
                            KeyCode = Enum.KeyCode.Tab,
                            UserInputType = Enum.UserInputType.Keyboard
                        }, false)

                        return
                    end
                end
            end)
        end
    end

    for _, child in Autocomplete:GetChildren() do
        if child:IsA("TextButton") then
            child.Activated:Connect(function()
                local AutoComplete = Window.AutoComplete

                for selectedItem, item in AutoComplete.Items do
                    if item.gui == child then
                        AutoComplete.SelectedItem = selectedItem
                        Window:BeginInput({
                            Position = Vector3.new(0, 0, 0),
                            KeyCode = Enum.KeyCode.Tab,
                            UserInputType = Enum.UserInputType.Keyboard
                        }, false)

                        return
                    end
                end
            end)
        end
    end

    Autocomplete.ChildAdded:Connect(hookSuggestionButton)
end

local CmdrExtSystem = {}

function CmdrExtSystem.init()
    v1 = CmdrGuiUtils.frame(Players.LocalPlayer)

    local ObjectValue = Instance.new("ObjectValue")

    ObjectValue.Name = "CmdrFrameValue"
    ObjectValue.Value = v1
    ObjectValue.Parent = Players.LocalPlayer

    local ScreenGui = Instance.new("ScreenGui")

    ScreenGui.ResetOnSpawn = false
    ScreenGui.DisplayOrder = 1000
    ScreenGui.Parent = Players.LocalPlayer.PlayerGui
    CmdrGuiUtils.autocomplete(ScreenGui)
    task.spawn(CmdrExtSystem._load, ScreenGui)
end

function CmdrExtSystem._load(value)
    local ObjectValue = Instance.new("ObjectValue")

    ObjectValue.Name = "CmdrAutocompleteGuiValue"
    ObjectValue.Value = value
    ObjectValue.Parent = Players.LocalPlayer
    CmdrClient = require(ReplicatedStorage:WaitForChild("CmdrClient"))
    CmdrClient:SetActivationKeys({})
    CmdrClient:SetHideOnLostFocus(false)
    CmdrClient:SetPlaceName("jb")
    signal:Fire()
    loaded = true
    setupClickableAutocomplete(value)

    local TextBox = v1.Entry.TextBox

    TextBox:GetPropertyChangedSignal("Text"):Connect(function()
        local v2 = TextBox.Text:gsub("^%s+", "")
        local v3 = CmdrClient.Dispatcher:Evaluate(v2, Players.LocalPlayer, true)

        if v3 and not v2:sub(#v3.Name + 1, #v3.Name + 1):match("%s") then
            v3 = nil
        end

        if v3 and v3.Group and not CmdrPermission.groupAllowed(Players.LocalPlayer, v3.Group) then
            TextBox.Text = ""
        end
    end)
end

function CmdrExtSystem.promiseCmdr()
    if loaded then
        return Promise.resolve(CmdrClient, v1)
    end

    return Promise.fromEvent(signal):andThen(function()
        return CmdrClient, v1
    end)
end

function CmdrExtSystem.mount()
end

function CmdrExtSystem.processEntry(entry)
    CmdrExtSystem.promiseCmdr():andThen(function()
        require(ReplicatedStorage.CmdrClient.CmdrInterface.Window).ProcessEntry(entry)
    end)
end

return CmdrExtSystem
