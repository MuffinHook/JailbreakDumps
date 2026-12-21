local ActionButtonKeybindDefaults = require(script.Parent.ActionButtonKeybindDefaults)
local ActionButtonKeybindValidate = {}

ActionButtonKeybindValidate.SETTING_KEY = "actionButtonKeybinds"

function ActionButtonKeybindValidate.isGamepadKeyCodeName(name)
    if typeof(name) ~= "string" then
        return false
    end

    return name:find("Button") ~= nil or name:find("Thumbstick") ~= nil or name:find("DPad") ~= nil
end

local t1 = {}

t1.B = true
t1.C = true
t1.E = true
t1.F = true
t1.G = true
t1.H = true
t1.J = true
t1.K = true
t1.L = true
t1.M = true
t1.N = true
t1.P = true
t1.Q = true
t1.R = true
t1.T = true
t1.U = true
t1.V = true
t1.X = true
t1.Y = true
t1.Z = true
t1.Zero = true
t1.One = true
t1.Two = true
t1.Three = true
t1.Four = true
t1.Five = true
t1.Six = true
t1.Seven = true
t1.Eight = true
t1.Nine = true
t1.LeftShift = true
t1.RightShift = true
t1.LeftControl = true
t1.RightControl = true
t1.LeftAlt = true
t1.RightAlt = true
t1.Backspace = true

local t2 = {
    ButtonB = true,
    ButtonX = true,
    ButtonY = true,
    ButtonL1 = true,
    ButtonR1 = true,
    ButtonL2 = true,
    ButtonR2 = true,
    ButtonL3 = true,
    ButtonR3 = true,
    DPadUp = true,
    DPadDown = true,
    DPadLeft = true,
    DPadRight = true
}

function ActionButtonKeybindValidate.isAllowedKeyCodeName(name)
    if typeof(name) ~= "string" then
        return false
    end

    if ActionButtonKeybindValidate.isGamepadKeyCodeName(name) then
        return t2[name] == true
    end

    return t1[name] == true
end

local function validateEntry(p1, list)
    if typeof(p1) ~= "string" then
        return false, "name must be string"
    end

    if not ActionButtonKeybindDefaults.isKnownName(p1) then
        return false, "unknown button name"
    end

    if typeof(list) ~= "table" then
        return false, "entry must be table"
    end

    if list[1] == nil then
        return false, "entry must be non-empty array of KeyCode names"
    end

    local n1 = 0

    for key in pairs(list) do
        if typeof(key) ~= "number" then
            return false, "entry must be array"
        end

        n1 += 1
    end

    if n1 > 2 then
        return false, "too many keycodes"
    end

    if #list ~= n1 then
        return false, "entry array must be dense"
    end

    if #list < 1 or #list > 2 then
        return false, "entry must have 1 or 2 keycodes"
    end

    local v1 = false
    local v2 = false
    local t3 = {}

    for i, value in ipairs(list) do
        if typeof(value) ~= "string" then
            return false, "keycode must be string name"
        end

        if not ActionButtonKeybindValidate.isAllowedKeyCodeName(value) then
            return false, "keycode not allowlisted"
        end

        if ActionButtonKeybindValidate.isGamepadKeyCodeName(value) then
            if not ActionButtonKeybindDefaults.isGamepadAllowed(p1) then
                return false, "gamepad keycode not allowed for action"
            end

            if v2 then
                return false, "at most one gamepad keycode"
            end

            v2 = true
        else
            if not ActionButtonKeybindDefaults.isKeyboardAllowed(p1) then
                return false, "keyboard keycode not allowed for action"
            end

            if v1 then
                return false, "at most one keyboard keycode"
            end

            v1 = true
        end

        t3[i] = value
    end

    return true, t3
end

function ActionButtonKeybindValidate.validate(p2)
    if typeof(p2) ~= "table" then
        return nil, "keybinds must be table"
    end

    if p2[1] ~= nil then
        return nil, "keybinds must be map keyed by name"
    end

    local n2 = 0
    local t4 = {}

    for key, value in pairs(p2) do
        n2 += 1

        if n2 > 64 then
            return nil, "too many entries"
        end

        local v3, v4 = validateEntry(key, value)

        if not v3 then
            return nil, v4
        end

        t4[key] = v4
    end

    return t4
end

return ActionButtonKeybindValidate
