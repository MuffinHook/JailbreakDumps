local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Signal = require(ReplicatedStorage.Std.Signal)
local gameSettingType = require(script.Parent.gameSettingType)
local gameSettingCategory = require(script.Parent.gameSettingCategory)
local GameSettingsService = {}

GameSettingsService.onUpdate = Signal.new()
GameSettingsService._list = {}
GameSettingsService.onAdded = Signal.new()

function GameSettingsService.add(setting)
    assert(setting.name, "missing name")
    assert(setting.type, "missing gameSettingType")
    assert(setting.defaultValue ~= nil, "missing defaultValue")
    assert(setting.order, "missing order")

    if setting.visible == nil then
        setting.visible = true
    end

    if not setting.category then
        setting.category = gameSettingCategory.Interface
    end

    if not setting.onChanged then
        setting.onChanged = Signal.new()
    end

    if setting.type == gameSettingType.Checkbox then
        if not setting._value then
            setting._value = setting.defaultValue
        end
    elseif setting.type == gameSettingType.Slider then
        if not setting._value then
            setting._value, setting._updateValue = Roact.createBinding(setting.defaultValue)
        end
    elseif setting.type == gameSettingType.Button then
        setting._value = setting.defaultValue
    end

    setting.getValue = function(setting)
        return GameSettingsService.getValue(setting)
    end
    setting.setVisible = function(setting, visible)
        GameSettingsService.setVisible(setting, visible)
    end
    table.insert(GameSettingsService._list, setting)
    GameSettingsService.onUpdate:Fire()
    GameSettingsService.onAdded:Fire(setting)

    return function()
        for i = #GameSettingsService._list, 1, -1 do
            if GameSettingsService._list[i] == setting then
                table.remove(GameSettingsService._list, i)
                GameSettingsService.onUpdate:Fire()

                return true
            end
        end

        return false
    end
end

function GameSettingsService.getAll()
    return GameSettingsService._list
end

function GameSettingsService.getSettingByName(name)
    for _, value in ipairs(GameSettingsService._list) do
        if value.name == name then
            return value
        end
    end
end

function GameSettingsService.getValueByName(name)
    assert(name, "missing name")

    local setting = GameSettingsService.getSettingByName(name)

    return GameSettingsService.getValue(setting)
end

function GameSettingsService.getValue(setting)
    assert(setting, "missing setting")

    if setting.type == gameSettingType.Checkbox then
        return setting._value
    end

    if setting.type == gameSettingType.Slider then
        return setting._value:getValue()
    end

    if setting.type == gameSettingType.Button then
        return setting._value
    end
end

function GameSettingsService.setValueByName(name, value)
    assert(name, "missing name")

    local setting = GameSettingsService.getSettingByName(name)

    GameSettingsService.setValue(setting, value)
end

function GameSettingsService.setValue(setting, value)
    assert(setting, "missing setting")

    if setting.type == gameSettingType.Checkbox then
        setting._value = value
    elseif setting.type == gameSettingType.Slider then
        if setting.min ~= nil and setting.max ~= nil then
            value = math.clamp(value, setting.min, setting.max)
        end

        setting._updateValue(value)
    elseif setting.type == gameSettingType.Button then
        setting._value = value
    end

    setting.onChanged:Fire(value)
    GameSettingsService.onUpdate:Fire()
end

function GameSettingsService.setVisible(setting, visible)
    assert(setting, "missing setting")

    if setting.visible == visible then
        return
    end

    setting.visible = visible
    GameSettingsService.onUpdate:Fire()
end

return GameSettingsService
