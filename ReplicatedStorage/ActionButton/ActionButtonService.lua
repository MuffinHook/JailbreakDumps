local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local ActionButtonService = {}

ActionButtonService.triggerUpdate = Signal.new()
ActionButtonService.active = {}
ActionButtonService.enabled = true

local seen = {}

function ActionButtonService.registerNoSinkTouch(noSinkTouch)
    seen[noSinkTouch] = true
end

function ActionButtonService.unregisterNoSinkTouch(noSinkTouchInput)
    seen[noSinkTouchInput] = nil
end

function ActionButtonService.isNoSinkTouch(touch)
    return seen[touch] == true
end

function ActionButtonService.add(p1)
    table.insert(ActionButtonService.active, p1)
    ActionButtonService.triggerUpdate:Fire()

    return function()
        local index = table.find(ActionButtonService.active, p1)

        if not index then
            error("Could not find ActionButton, already removed?")
        end

        table.remove(ActionButtonService.active, index)

        if p1._noSinkTouchInput then
            ActionButtonService.unregisterNoSinkTouch(p1._noSinkTouchInput)
            p1._noSinkTouchInput = nil
        end

        if p1._pressed then
            p1._pressed = nil

            if p1.onReleased then
                p1.onReleased()
            end
        end

        ActionButtonService.triggerUpdate:Fire()
    end
end

function ActionButtonService.pushHide()
    ActionButtonService.enabled = false
    ActionButtonService.triggerUpdate:Fire()

    return function()
        ActionButtonService.enabled = true
        ActionButtonService.triggerUpdate:Fire()
    end
end

function ActionButtonService.hide()
    ActionButtonService.enabled = false
    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.show()
    ActionButtonService.enabled = true
    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.setButtonPrimary(button, primary)
    button.primary = primary
    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.setButtonPriority(button, priority)
    button.priority = priority
    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.setButtonKeyCodes(button, keyCodes)
    button.keyCodes = keyCodes
    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.addButtonKeyCode(button, keyCode)
    if not table.find(button.keyCodes, keyCode) then
        table.insert(button.keyCodes, keyCode)
        ActionButtonService.triggerUpdate:Fire()
    end
end

function ActionButtonService.removeButtonKeyCode(button, keyCode)
    local index = table.find(button.keyCodes, keyCode)

    if index then
        table.remove(button.keyCodes, index)
        ActionButtonService.triggerUpdate:Fire()
    end
end

function ActionButtonService.setButtonEnabled(p2, buttonEnabled)
    p2.disabled = not buttonEnabled

    if p2._pressed then
        p2._pressed = nil

        if p2.onReleased then
            p2.onReleased()
        end
    end

    ActionButtonService.triggerUpdate:Fire()
end

function ActionButtonService.getDataInner()
    local filtered = TableUtils.filter(ActionButtonService.active, function(p3)
        return not p3.disabled and p3.primary
    end)

    table.sort(filtered, function(a, b)
        return (a.priority or 1) > (b.priority or 1)
    end)

    return filtered
end

function ActionButtonService.getDataOuter()
    local filtered = TableUtils.filter(ActionButtonService.active, function(p4)
        return not p4.disabled and not p4.primary
    end)

    table.sort(filtered, function(a, b)
        return (a.priority or 1) > (b.priority or 1)
    end)

    return filtered
end

return ActionButtonService
