local ActionButtonKeybindDefaults = {}

ActionButtonKeybindDefaults.ITEM_SLOT_COUNT = 10

local t1 = {
    Enum.KeyCode.One,
    Enum.KeyCode.Two,
    Enum.KeyCode.Three,
    Enum.KeyCode.Four,
    Enum.KeyCode.Five,
    Enum.KeyCode.Six,
    Enum.KeyCode.Seven,
    Enum.KeyCode.Eight,
    Enum.KeyCode.Nine,
    Enum.KeyCode.Zero
}

function ActionButtonKeybindDefaults.getItemSlotName(i)
    return "item" .. i
end

ActionButtonKeybindDefaults.buttons = {
    {
        name = "sprint",
        keyCodes = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonB }
    },
    {
        name = "crawl",
        keyCodes = { Enum.KeyCode.C, Enum.KeyCode.Z, Enum.KeyCode.DPadDown }
    },
    {
        name = "punch",
        keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonR2 }
    },
    {
        name = "radio",
        keyCodes = { Enum.KeyCode.J, Enum.KeyCode.DPadLeft }
    },
    {
        name = "holdE",
        keyCodes = { Enum.KeyCode.E, Enum.KeyCode.ButtonY }
    },
    {
        name = "reload",
        keyCodes = { Enum.KeyCode.R, Enum.KeyCode.ButtonX }
    },
    {
        name = "scope",
        keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 }
    },
    {
        name = "handbrake",
        keyCodes = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonX }
    },
    {
        name = "flip",
        keyCodes = { Enum.KeyCode.V, Enum.KeyCode.ButtonR1 }
    },
    {
        name = "nitro",
        keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL1 }
    },
    {
        name = "headlights",
        keyCodes = { Enum.KeyCode.L, Enum.KeyCode.ButtonY }
    },
    {
        name = "horn",
        keyCodes = { Enum.KeyCode.H, Enum.KeyCode.ButtonL3 }
    },
    {
        name = "specialAction",
        keyCodes = { Enum.KeyCode.G, Enum.KeyCode.DPadDown }
    },
    {
        name = "heliUp",
        keyCodes = { Enum.KeyCode.E, Enum.KeyCode.ButtonR2 }
    },
    {
        name = "heliDown",
        keyCodes = { Enum.KeyCode.Q, Enum.KeyCode.ButtonL2 }
    },
    {
        name = "missile",
        keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonX }
    },
    {
        name = "bomb",
        keyCodes = { Enum.KeyCode.B, Enum.KeyCode.ButtonB }
    },
    {
        name = "rope",
        keyCodes = { Enum.KeyCode.G, Enum.KeyCode.ButtonY }
    },
    {
        name = "sirens",
        keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonB }
    },
    {
        name = "insideCam",
        keyCodes = { Enum.KeyCode.C, Enum.KeyCode.ButtonR3 }
    },
    {
        name = "garage",
        keyboardAllowed = false,
        keyCodes = { Enum.KeyCode.DPadUp }
    },
    {
        name = "map",
        keyCodes = { Enum.KeyCode.M, Enum.KeyCode.DPadRight }
    },
    {
        name = "drop",
        keyCodes = { Enum.KeyCode.Backspace }
    }
}

for i = 1, ActionButtonKeybindDefaults.ITEM_SLOT_COUNT do
    table.insert(ActionButtonKeybindDefaults.buttons, {
        gamepadAllowed = false,
        name = ActionButtonKeybindDefaults.getItemSlotName(i),
        title = "Item " .. i,
        keyCodes = { t1[i] }
    })
end

ActionButtonKeybindDefaults.byName = {}

for order, button in ipairs(ActionButtonKeybindDefaults.buttons) do
    button.order = order
    ActionButtonKeybindDefaults.byName[button.name] = button
end

function ActionButtonKeybindDefaults.isKnownName(name)
    return ActionButtonKeybindDefaults.byName[name] ~= nil
end

function ActionButtonKeybindDefaults.isKeyboardAllowed(keyboard)
    local v1 = ActionButtonKeybindDefaults.byName[keyboard]

    if not v1 then
        return false
    end

    return v1.keyboardAllowed ~= false
end

function ActionButtonKeybindDefaults.isGamepadAllowed(gamepad)
    local v2 = ActionButtonKeybindDefaults.byName[gamepad]

    if not v2 then
        return false
    end

    return v2.gamepadAllowed ~= false
end

return ActionButtonKeybindDefaults
