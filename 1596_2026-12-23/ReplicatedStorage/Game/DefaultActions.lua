local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local ActionButtonLayoutService = require(ReplicatedStorage.ActionButton.ActionButtonLayoutService)
local PlayerModuleService = require(ReplicatedStorage.PlayerModule.PlayerModuleService)
local VehicleUtils = require(ReplicatedStorage.Vehicle.VehicleUtils)
local InventoryItemBinder = require(ReplicatedStorage.Inventory.InventoryItemBinder)
local InventoryItemSystem = require(ReplicatedStorage.Inventory.InventoryItemSystem)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local gameSettingType = require(ReplicatedStorage.GameSettings.gameSettingType)
local gameSettingCategory = require(ReplicatedStorage.GameSettings.gameSettingCategory)
local ActionButtonKeybindService = require(ReplicatedStorage.GameSettings.ActionButtonKeybindService)
local Confirmation = require(ReplicatedStorage.Module.Confirmation)
local InputUtils = require(ReplicatedStorage.Std.InputUtils)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local DefaultActions = {}

DefaultActions.onJumpPressed = Signal.new()
DefaultActions.onJumpReleased = Signal.new()
DefaultActions.jumpButton = {
    name = "jump",
    primary = true,
    priority = 1000,
    saturateTo = 0,
    image = "rbxassetid://7858404863",
    keyCodes = { Enum.KeyCode.Space, Enum.KeyCode.ButtonA }
}
DefaultActions.sprintButton = {
    name = "sprint",
    priority = 900,
    image = "rbxassetid://4939735995",
    touchIsToggle = true,
    gamepadIsToggle = true,
    keyCodes = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonB }
}
DefaultActions.crawlButton = {
    name = "crawl",
    priority = 950,
    image = "rbxassetid://4939759147",
    allowPassThrough = true,
    keyCodes = { Enum.KeyCode.C, Enum.KeyCode.DPadDown }
}
DefaultActions.punchButton = {
    name = "punch",
    priority = 975,
    image = "rbxassetid://4939740172",
    keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonR2 }
}
DefaultActions.radioButton = {
    name = "radio",
    priority = 650,
    image = "rbxassetid://4970993126",
    keyCodes = { Enum.KeyCode.J, Enum.KeyCode.DPadLeft }
}
DefaultActions.actionButtonHeightSetting = {
    name = "actionButtonHeight",
    title = "Action Buttons Height",
    defaultValue = 0,
    order = 55,
    min = 0,
    max = 50,
    step = 5,
    visible = false,
    type = gameSettingType.Slider,
    category = gameSettingCategory.Controls,
    textMap = function(p1)
        return ("%d%%"):format(p1)
    end
}
GameSettingsService.add(DefaultActions.actionButtonHeightSetting)
DefaultActions.verticalHotbarSetting = {
    name = "verticalHotbar",
    title = "Vertical Hotbar",
    defaultValue = false,
    order = 56,
    visible = false,
    type = gameSettingType.Checkbox,
    category = gameSettingCategory.Controls
}
GameSettingsService.add(DefaultActions.verticalHotbarSetting)
DefaultActions.customActionButtonsSetting = {
    name = "customActionButtons",
    title = "Custom Action Buttons",
    defaultValue = false,
    order = 57,
    visible = false,
    type = gameSettingType.Checkbox,
    category = gameSettingCategory.Controls
}
GameSettingsService.add(DefaultActions.customActionButtonsSetting)
DefaultActions.editActionButtonsSetting = {
    name = "editActionButtons",
    title = "Edit Action Buttons",
    defaultValue = false,
    order = 58,
    visible = false,
    noSave = true,
    type = gameSettingType.Button,
    category = gameSettingCategory.Controls,
    onClick = function()
        ActionButtonLayoutService.enterEditMode()
    end
}
GameSettingsService.add(DefaultActions.editActionButtonsSetting)

local confirmation

DefaultActions.resetActionButtonsSetting = {
    name = "resetActionButtons",
    title = "Reset Action Buttons",
    defaultValue = false,
    order = 59,
    visible = false,
    noSave = true,
    type = gameSettingType.Button,
    category = gameSettingCategory.Controls,
    onClick = function()
        if confirmation ~= nil then
            confirmation:Destroy()
            confirmation = nil
        end

        confirmation = Confirmation.new("Reset all custom action button positions?")
        confirmation.OnYes:Once(function()
            ActionButtonLayoutService.clearAll()
            GameSettingsService.setValue(DefaultActions.customActionButtonsSetting, false)
        end)
    end
}
GameSettingsService.add(DefaultActions.resetActionButtonsSetting)
DefaultActions.customizeKeybindsSetting = {
    name = "customizeKeybinds",
    title = "Customize Keybinds",
    defaultValue = false,
    order = 60,
    visible = false,
    noSave = true,
    type = gameSettingType.Button,
    category = gameSettingCategory.Controls,
    onClick = function()
        ActionButtonKeybindService.requestOpenView()
    end
}
GameSettingsService.add(DefaultActions.customizeKeybindsSetting)

local t1 = { DefaultActions.actionButtonHeightSetting, DefaultActions.verticalHotbarSetting }
local t2 = {
    DefaultActions.customActionButtonsSetting,
    DefaultActions.editActionButtonsSetting,
    DefaultActions.resetActionButtonsSetting
}
local t3 = { DefaultActions.customizeKeybindsSetting }

function DefaultActions.init(p2)
    local jumpButton = DefaultActions.jumpButton

    function jumpButton.onPressed(userInputType)
        if userInputType ~= Enum.UserInputType.Keyboard and userInputType ~= Enum.UserInputType.Gamepad1 then
            PlayerModuleService.setIsJumping(true)
        end

        DefaultActions.onJumpPressed:Fire()
    end

    local jumpButton2 = DefaultActions.jumpButton

    function jumpButton2.onReleased()
        PlayerModuleService.setIsJumping(false)
        DefaultActions.onJumpReleased:Fire()
    end

    ActionButtonService.add(DefaultActions.jumpButton)

    local sprintButton = DefaultActions.sprintButton

    function sprintButton.onPressed()
        p2.setSprinting(true)
    end

    local sprintButton2 = DefaultActions.sprintButton

    function sprintButton2.onReleased()
        p2.setSprinting(false)
    end

    ActionButtonService.add(DefaultActions.sprintButton)

    local crawlButton = DefaultActions.crawlButton

    function crawlButton.onPressed()
        p2.attemptToggleCrawling()
    end

    ActionButtonService.add(DefaultActions.crawlButton)

    local punchButton = DefaultActions.punchButton

    function punchButton.onPressed()
        p2.attemptPunch()
    end

    ActionButtonService.add(DefaultActions.punchButton)

    local RadioController = require(ReplicatedStorage.Radio.RadioController)
    local radioButton = DefaultActions.radioButton

    function radioButton.onPressed()
        RadioController.toggle()
    end

    ActionButtonService.add(DefaultActions.radioButton)

    local function updatePunchVisibility(p3)
        local v3 = VehicleUtils.GetLocalVehiclePacket() ~= nil
        local v4 = InventoryItemSystem.getEquippedFor(Players.LocalPlayer)[1]

        ActionButtonService.setButtonEnabled(DefaultActions.punchButton, not v3 and not v4)

        if p3 then
            ActionButtonService.setButtonPrimary(DefaultActions.jumpButton, not v3)
        end

        DefaultActions.jumpButton.allowTouchSlide = v4 ~= nil
    end

    VehicleUtils.OnVehicleEntered:Connect(updatePunchVisibility)
    VehicleUtils.OnVehicleExited:Connect(updatePunchVisibility)

    local function handleItem(inventoryItem)
        inventoryItem._maid:GiveTask(inventoryItem:GetEquippedSignal():Connect(function()
            if inventoryItem:GetOwner() == Players.LocalPlayer then
                updatePunchVisibility()
            end
        end))

        if inventoryItem:GetOwner() == Players.LocalPlayer then
            inventoryItem._maid:GiveTask(function()
                updatePunchVisibility()
            end)
        end
    end

    for _, inventoryItem in InventoryItemBinder:GetAll() do
        handleItem(inventoryItem)
    end

    InventoryItemBinder:GetClassAddedSignal():Connect(handleItem)
    updatePunchVisibility()

    local function updateTabletOnlySettingsVisibility()
        local v5 = InputUtils.isTouch() and not Utils.isSmallScreen()

        for _, value in t1 do
            value:setVisible(v5)
        end
    end

    updateTabletOnlySettingsVisibility()
    InputUtils.onInputTypeChanged:Connect(updateTabletOnlySettingsVisibility)
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateTabletOnlySettingsVisibility)

    local function updateTouchOnlySettingsVisibility()
        local v6 = ActionButtonLayoutService.isFeatureEnabled() and InputUtils.isTouch()

        for _, value in t2 do
            value:setVisible(v6)
        end
    end

    local v1 = ActionButtonLayoutService.isFeatureEnabled() and InputUtils.isTouch()

    for _, value in t2 do
        value:setVisible(v1)
    end

    InputUtils.onInputTypeChanged:Connect(updateTouchOnlySettingsVisibility)

    local function updateKeybindSettingsVisibility()
        local v7 = InputUtils.isKeyboard() or InputUtils.isGamepad()

        for _, value in t3 do
            value:setVisible(v7)
        end
    end

    local v2 = InputUtils.isKeyboard() or InputUtils.isGamepad()

    for _, value2 in t3 do
        value2:setVisible(v2)
    end

    InputUtils.onInputTypeChanged:Connect(updateKeybindSettingsVisibility)

    local function syncCustomEnabled(p4)
        ActionButtonLayoutService.setEnabled(p4)
    end

    local value2 = DefaultActions.customActionButtonsSetting:getValue()

    ActionButtonLayoutService.setEnabled(value2)
    DefaultActions.customActionButtonsSetting.onChanged:Connect(syncCustomEnabled)
    ActionButtonLayoutService.onChanged:Connect(function()
        local isEnabled = ActionButtonLayoutService.isEnabled()

        if DefaultActions.customActionButtonsSetting:getValue() ~= isEnabled then
            DefaultActions.customActionButtonsSetting._value = isEnabled
            DefaultActions.customActionButtonsSetting.onChanged:Fire(isEnabled)
            GameSettingsService.onUpdate:Fire()
        end
    end)
end

return DefaultActions
