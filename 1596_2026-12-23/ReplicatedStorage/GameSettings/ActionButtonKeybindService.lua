local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local InputUtils = require(ReplicatedStorage.ActionButton.UI.InputUtils)
local ActionButtonKeybindValidate = require(script.Parent.ActionButtonKeybindValidate)
local ActionButtonKeybindDefaults = require(script.Parent.ActionButtonKeybindDefaults)
local ActionButtonKeybindService = {}

ActionButtonKeybindService.onChanged = Signal.new()
ActionButtonKeybindService.onViewRequest = Signal.new()
ActionButtonKeybindService.onCancelListen = Signal.new()
ActionButtonKeybindService._event = nil
ActionButtonKeybindService._overrides = {}
ActionButtonKeybindService._originalKeyCodes = {}
ActionButtonKeybindService._appliedCustom = {}
ActionButtonKeybindService._persistToken = 0
ActionButtonKeybindService._loaded = false
ActionButtonKeybindService._listening = false
ActionButtonKeybindService._capturingInput = false

local function seedDefaultsFromScan()
    for _, button in ipairs(ActionButtonKeybindDefaults.buttons) do
        local name = button.name

        if ActionButtonKeybindService._originalKeyCodes[name] == nil then
            ActionButtonKeybindService._originalKeyCodes[name] = TableUtils.deepCopy(button.keyCodes)
        end
    end
end

local function keyCodeFromName(name)
    if typeof(name) ~= "string" then
        return nil
    end

    local ok, result = pcall(function()
        return Enum.KeyCode[name]
    end)

    return if ok and typeof(result) == "EnumItem" then result else nil
end

local function nameFromKeyCode(keyCode)
    return if typeof(keyCode) == "EnumItem" then keyCode.Name else nil
end

local function normalizeKeyCode(keyCode)
    if keyCode == Enum.KeyCode.RightShift then
        return Enum.KeyCode.LeftShift
    end

    if keyCode == Enum.KeyCode.RightControl then
        return Enum.KeyCode.LeftControl
    end

    if keyCode == Enum.KeyCode.RightAlt then
        return Enum.KeyCode.LeftAlt
    end

    return keyCode
end

local function appendExpandedKeyCodes(list, keyCode)
    if keyCode == Enum.KeyCode.LeftShift or keyCode == Enum.KeyCode.RightShift then
        table.insert(list, Enum.KeyCode.LeftShift)
        table.insert(list, Enum.KeyCode.RightShift)
    elseif keyCode == Enum.KeyCode.LeftControl or keyCode == Enum.KeyCode.RightControl then
        table.insert(list, Enum.KeyCode.LeftControl)
        table.insert(list, Enum.KeyCode.RightControl)
    elseif keyCode == Enum.KeyCode.LeftAlt or keyCode == Enum.KeyCode.RightAlt then
        table.insert(list, Enum.KeyCode.LeftAlt)
        table.insert(list, Enum.KeyCode.RightAlt)
    else
        table.insert(list, keyCode)
    end
end

local function isGamepadKeyCode(code)
    if typeof(code) == "string" then
        return ActionButtonKeybindValidate.isGamepadKeyCodeName(code)
    end

    return InputUtils.isGamepadKeyCode(code)
end

local function firstOfClass(originalKeyCode, p1)
    if not originalKeyCode then
        return nil
    end

    for _, value in ipairs(originalKeyCode) do
        if (if typeof(value) == "string" then ActionButtonKeybindValidate.isGamepadKeyCodeName(value) else InputUtils.isGamepadKeyCode(value)) == p1 then
            return value
        end
    end

    return nil
end

local function defaultPairFromOriginal(original)
    local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[original]

    if not originalKeyCode then
        return nil, nil
    end

    return firstOfClass(originalKeyCode, false), (firstOfClass(originalKeyCode, true))
end

local function overrideKeyCodesFromNames(override)
    if not override then
        return nil, nil
    end

    local v2, result2

    for _, value in ipairs(override) do
        local valueType = typeof(value)
        local result

        if valueType ~= "string" then
            result = nil
        else
            local ok, result2 = pcall(function()
                return Enum.KeyCode[value]
            end)

            result = if ok and typeof(result2) == "EnumItem" then result2 else nil
        end

        if result then
            if if typeof(result) == "string" then ActionButtonKeybindValidate.isGamepadKeyCodeName(result) else InputUtils.isGamepadKeyCode(result) then
                result2 = result
            elseif result == Enum.KeyCode.RightShift then
                v2 = Enum.KeyCode.LeftShift
            elseif result == Enum.KeyCode.RightControl then
                v2 = Enum.KeyCode.LeftControl
            else
                v2 = if result == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else result
            end
        end
    end

    return v2, result2
end

local function stripDefaultOverrides(p2)
    local t1 = {}

    for key, value in pairs(p2) do
        local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[key]
        local keyCode, v5

        if not originalKeyCode then
            keyCode = nil
            v5 = nil
        else
            keyCode = firstOfClass(originalKeyCode, false)
            v5 = firstOfClass(originalKeyCode, true)
        end

        local v3

        if keyCode then
            if keyCode == Enum.KeyCode.RightShift then
                v3 = Enum.KeyCode.LeftShift
            elseif keyCode == Enum.KeyCode.RightControl then
                v3 = Enum.KeyCode.LeftControl
            else
                v3 = if keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else keyCode
            end

            if not v3 then
                v3 = nil
            end
        else
            v3 = nil
        end

        local v4 = v3
        local names = {}

        for _, name in ipairs(value) do
            local nameType = typeof(name)
            local result

            if nameType ~= "string" then
                result = nil
            else
                local ok, result2 = pcall(function()
                    return Enum.KeyCode[name]
                end)

                result = if ok and typeof(result2) == "EnumItem" then result2 else nil
            end

            if result then
                if if typeof(result) == "string" then ActionButtonKeybindValidate.isGamepadKeyCodeName(result) else InputUtils.isGamepadKeyCode(result) then
                    if not v5 or result ~= v5 then
                        table.insert(names, name)
                    end
                else
                    local v6 = result
                    local v7 = if v6 == Enum.KeyCode.RightShift then Enum.KeyCode.LeftShift
                        elseif v6 == Enum.KeyCode.RightControl then Enum.KeyCode.LeftControl
                        elseif v6 == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt
                        else v6
                    local Name = v7.Name

                    if not v4 or v7 ~= v4 then
                        table.insert(names, Name)
                    end
                end
            end
        end

        if #names > 0 then
            t1[key] = names
        end
    end

    return t1
end

local function buildRuntimeKeyCodes(keybindName)
    local override = ActionButtonKeybindService._overrides[keybindName]

    if not override then
        return nil
    end

    local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[keybindName]
    local v8, v11

    if not originalKeyCode then
        v8 = nil
        v11 = nil
    else
        v8 = firstOfClass(originalKeyCode, false)
        v11 = firstOfClass(originalKeyCode, true)
    end

    local v9, v12 = overrideKeyCodesFromNames(override)
    local keyCode = v9 or v8
    local v10 = v12 or v11
    local list = {}

    if keyCode then
        appendExpandedKeyCodes(
            list,
            if keyCode == Enum.KeyCode.RightShift then Enum.KeyCode.LeftShift
                elseif keyCode == Enum.KeyCode.RightControl then Enum.KeyCode.LeftControl
                elseif keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt
                else keyCode
        )
    end

    if v10 then
        table.insert(list, v10)
    end

    return list
end

local function keyCodesEqual(keyCodes, p3)
    if keyCodes == p3 then
        return true
    end

    if typeof(keyCodes) ~= "table" or typeof(p3) ~= "table" or #keyCodes ~= #p3 then
        return false
    end

    for i = 1, #keyCodes do
        if keyCodes[i] ~= p3[i] then
            return false
        end
    end

    return true
end

local function getKeybindName(keybind)
    return keybind.keybindName or keybind.name
end

local function applyToButton(keybind)
    local keybindName = keybind.keybindName or keybind.name

    if not keybindName or not ActionButtonKeybindDefaults.isKnownName(keybindName) then
        return
    end

    local runtimeKeyCodes = buildRuntimeKeyCodes(keybindName)

    if runtimeKeyCodes then
        if not keyCodesEqual(keybind.keyCodes, runtimeKeyCodes) then
            ActionButtonService.setButtonKeyCodes(keybind, TableUtils.deepCopy(runtimeKeyCodes))
        end

        ActionButtonKeybindService._appliedCustom[keybindName] = true
    elseif ActionButtonKeybindService._appliedCustom[keybindName] then
        local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[keybindName]

        if originalKeyCode and not keyCodesEqual(keybind.keyCodes, originalKeyCode) then
            ActionButtonService.setButtonKeyCodes(keybind, TableUtils.deepCopy(originalKeyCode))
        end

        ActionButtonKeybindService._appliedCustom[keybindName] = nil
    end
end

local v1 = false

local function applyAllActive()
    if v1 then
        return
    end

    v1 = true

    for _, keybind in ipairs(ActionButtonService.active) do
        applyToButton(keybind)
    end

    v1 = false
end

local function scanLiveDefaults()
    for _, value in ipairs(ActionButtonService.active) do
        local keybindName = value.keybindName or value.name

        if keybindName
            and ActionButtonKeybindDefaults.isKnownName(keybindName)
            and value.keyCodes
            and ActionButtonKeybindService._originalKeyCodes[keybindName] == nil then
            ActionButtonKeybindService._originalKeyCodes[keybindName] = TableUtils.deepCopy(value.keyCodes)
        end
    end
end

local function persistOverrides()
    local _event = ActionButtonKeybindService._event

    if not _event then
        return
    end

    ActionButtonKeybindService._persistToken += 1

    local _persistToken = ActionButtonKeybindService._persistToken
    local overrides = stripDefaultOverrides(TableUtils.deepCopy(ActionButtonKeybindService._overrides))

    ActionButtonKeybindService._overrides = overrides
    task.delay(0.25, function()
        if _persistToken ~= ActionButtonKeybindService._persistToken then
            return
        end

        local t2 = ActionButtonKeybindValidate.validate(overrides)

        if not t2 then
            if next(overrides) ~= nil then
                return
            end

            t2 = {}
        end

        -- decoded: "oxzjoa4v"
        _event:FireServer(
            "o" .. "" .. ("ifzxyw"):sub(3, 4):reverse():reverse():reverse() .. "" .. "" .. ("ng0z4aojrla"):sub(5, 8):reverse():reverse():reverse():reverse():reverse() .. "" .. "v",
            ActionButtonKeybindValidate.SETTING_KEY,
            t2
        )
    end)
end

function ActionButtonKeybindService.init(p4)
    ActionButtonKeybindService._event = p4 and p4.Event

    if ActionButtonKeybindService._listening then
        return
    end

    ActionButtonKeybindService._listening = true
    seedDefaultsFromScan()
    scanLiveDefaults()

    if not v1 then
        v1 = true

        for _, keybind in ipairs(ActionButtonService.active) do
            applyToButton(keybind)
        end

        v1 = false
    end

    ActionButtonService.triggerUpdate:Connect(function()
        scanLiveDefaults()

        if not v1 then
            v1 = true

            for _, keybind in ipairs(ActionButtonService.active) do
                applyToButton(keybind)
            end

            v1 = false
        end

        ActionButtonKeybindService.onChanged:Fire()
    end)
end

function ActionButtonKeybindService.requestOpenView()
    ActionButtonKeybindService.onViewRequest:Fire(true)
end

function ActionButtonKeybindService.requestCloseView()
    ActionButtonKeybindService.cancelListen()
    ActionButtonKeybindService.onViewRequest:Fire(false)
end

function ActionButtonKeybindService.cancelListen()
    ActionButtonKeybindService.setCapturingInput(false)
    ActionButtonKeybindService.onCancelListen:Fire()
end

function ActionButtonKeybindService.setCapturingInput(capturingInput)
    ActionButtonKeybindService._capturingInput = capturingInput == true
end

function ActionButtonKeybindService.isCapturingInput()
    return ActionButtonKeybindService._capturingInput == true
end

function ActionButtonKeybindService.getOverrides()
    return ActionButtonKeybindService._overrides
end

function ActionButtonKeybindService.getOriginalKeyCodes(p5)
    return ActionButtonKeybindService._originalKeyCodes[p5]
end

function ActionButtonKeybindService.getDefaultKeyCodeForInput(p6, p7)
    local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[p6]
    local keyCode, v14

    if not originalKeyCode then
        keyCode = nil
        v14 = nil
    else
        keyCode = firstOfClass(originalKeyCode, false)
        v14 = firstOfClass(originalKeyCode, true)
    end

    if p7 then
        return v14
    end

    local v13

    if keyCode then
        if keyCode == Enum.KeyCode.RightShift then
            v13 = Enum.KeyCode.LeftShift
        elseif keyCode == Enum.KeyCode.RightControl then
            v13 = Enum.KeyCode.LeftControl
        else
            v13 = if keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else keyCode
        end

        if not v13 then
            v13 = nil
        end
    else
        v13 = nil
    end

    return v13
end

function ActionButtonKeybindService.getEffectiveKeyCodeForInput(p8, p9)
    local override = ActionButtonKeybindService._overrides[p8]

    if override then
        local keyCode, v15 = overrideKeyCodesFromNames(override)

        if p9 then
            if v15 then
                return v15, true
            end
        elseif keyCode then
            return if keyCode == Enum.KeyCode.RightShift then Enum.KeyCode.LeftShift
                elseif keyCode == Enum.KeyCode.RightControl then Enum.KeyCode.LeftControl
                elseif keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt
                else keyCode, true
        end
    end

    return ActionButtonKeybindService.getDefaultKeyCodeForInput(p8, p9), false
end

function ActionButtonKeybindService.isOverrideForInput(input, p10)
    local _, v16 = ActionButtonKeybindService.getEffectiveKeyCodeForInput(input, p10)

    return v16
end

function ActionButtonKeybindService.matchesInput(p11, keyCode)
    if ActionButtonKeybindService.isCapturingInput()
        or not ActionButtonKeybindDefaults.isKnownName(p11)
        or typeof(keyCode) ~= "EnumItem" then
        return false
    end

    local v17 = if typeof(keyCode) == "string" then ActionButtonKeybindValidate.isGamepadKeyCodeName(keyCode) else InputUtils.isGamepadKeyCode(keyCode)

    if v17 then
        if not ActionButtonKeybindDefaults.isGamepadAllowed(p11) then
            return false
        end
    elseif not ActionButtonKeybindDefaults.isKeyboardAllowed(p11) then
        return false
    end

    local effectiveKeyCode = ActionButtonKeybindService.getEffectiveKeyCodeForInput(p11, v17)

    if not effectiveKeyCode then
        return false
    end

    return (if keyCode == Enum.KeyCode.RightShift then Enum.KeyCode.LeftShift
        elseif keyCode == Enum.KeyCode.RightControl then Enum.KeyCode.LeftControl
        elseif keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt
        else keyCode) == (if effectiveKeyCode == Enum.KeyCode.RightShift then Enum.KeyCode.LeftShift
        elseif effectiveKeyCode == Enum.KeyCode.RightControl then Enum.KeyCode.LeftControl
        elseif effectiveKeyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt
        else effectiveKeyCode)
end

function ActionButtonKeybindService.setKeybind(p12, p13)
    assert(ActionButtonKeybindDefaults.isKnownName(p12), "unknown action button name")

    if p13 == nil then
        error("setKeybind requires keyCode or use clearKeybindForInput")
    end

    local keyCode = p13

    if keyCode == Enum.KeyCode.RightShift then
        p13 = Enum.KeyCode.LeftShift
    elseif keyCode == Enum.KeyCode.RightControl then
        p13 = Enum.KeyCode.LeftControl
    else
        p13 = if keyCode == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else keyCode
    end

    local v18 = if typeof(p13) == "string" then ActionButtonKeybindValidate.isGamepadKeyCodeName(p13) else InputUtils.isGamepadKeyCode(p13)

    if v18 then
        if not ActionButtonKeybindDefaults.isGamepadAllowed(p12) then
            error("gamepad keycode not allowed for action")
        end
    elseif not ActionButtonKeybindDefaults.isKeyboardAllowed(p12) then
        error("keyboard keycode not allowed for action")
    end

    local Name = if typeof(p13) ~= "EnumItem" then nil else p13.Name

    assert(Name, "invalid keyCode")
    assert(ActionButtonKeybindValidate.isAllowedKeyCodeName(Name), "keycode not allowlisted")

    local originalKeyCode = ActionButtonKeybindService._originalKeyCodes[p12]
    local v19, v24

    if not originalKeyCode then
        v19 = nil
        v24 = nil
    else
        v19 = firstOfClass(originalKeyCode, false)
        v24 = firstOfClass(originalKeyCode, true)
    end

    local v20

    if v19 then
        if v19 == Enum.KeyCode.RightShift then
            v20 = Enum.KeyCode.LeftShift
        elseif v19 == Enum.KeyCode.RightControl then
            v20 = Enum.KeyCode.LeftControl
        else
            v20 = if v19 == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else v19
        end

        if not v20 then
            v20 = nil
        end
    else
        v20 = nil
    end

    local v21 = v20
    local v22 = v18 and v24 and p13 == v24 or not v18 and v21 and p13 == v21
    local override = ActionButtonKeybindService._overrides[p12]
    local v23, v25

    if override then
        local v26, v29 = overrideKeyCodesFromNames(override)
        local v27

        if v26 then
            if v26 == Enum.KeyCode.RightShift then
                v27 = Enum.KeyCode.LeftShift
            elseif v26 == Enum.KeyCode.RightControl then
                v27 = Enum.KeyCode.LeftControl
            else
                v27 = if v26 == Enum.KeyCode.RightAlt then Enum.KeyCode.LeftAlt else v26
            end

            if not v27 then
                v27 = nil
            end
        else
            v27 = nil
        end

        local v28 = v27

        v23 = v28 and v28.Name or nil
        v25 = v29 and v29.Name or nil
    end

    if v18 then
        v25 = if v22 then nil else Name
    else
        v23 = if v22 then nil else Name
    end

    local t3 = {}

    if v23 then
        table.insert(t3, v23)
    end

    if v25 then
        table.insert(t3, v25)
    end

    if #t3 == 0 then
        ActionButtonKeybindService._overrides[p12] = nil
    else
        local v30, v31 = ActionButtonKeybindValidate.validate({
            [p12] = t3
        })

        if not v30 then
            error(v31 or "invalid keybind")
        end

        ActionButtonKeybindService._overrides[p12] = v30[p12]
    end

    if not v1 then
        v1 = true

        for _, keybind in ipairs(ActionButtonService.active) do
            applyToButton(keybind)
        end

        v1 = false
    end

    ActionButtonKeybindService.onChanged:Fire()
    persistOverrides()
end

function ActionButtonKeybindService.clearKeybindForInput(p14, p15)
    assert(ActionButtonKeybindDefaults.isKnownName(p14), "unknown action button name")

    local override = ActionButtonKeybindService._overrides[p14]

    if not override then
        ActionButtonKeybindService.onChanged:Fire()

        return
    end

    local v32, v33 = overrideKeyCodesFromNames(override)
    local Name = v32 and v32.Name or nil
    local Name2 = v33 and v33.Name or nil

    if p15 then
        Name2 = nil
    else
        Name = nil
    end

    local override2 = {}

    if Name then
        table.insert(override2, Name)
    end

    if Name2 then
        table.insert(override2, Name2)
    end

    if #override2 == 0 then
        ActionButtonKeybindService._overrides[p14] = nil
    else
        ActionButtonKeybindService._overrides[p14] = override2
    end

    if not v1 then
        v1 = true

        for _, keybind in ipairs(ActionButtonService.active) do
            applyToButton(keybind)
        end

        v1 = false
    end

    ActionButtonKeybindService.onChanged:Fire()
    persistOverrides()
end

function ActionButtonKeybindService.clearAll()
    local _overrides = ActionButtonKeybindService._overrides

    table.clear(_overrides)

    if not v1 then
        v1 = true

        for _, keybind in ipairs(ActionButtonService.active) do
            applyToButton(keybind)
        end

        v1 = false
    end

    ActionButtonKeybindService.onChanged:Fire()
    persistOverrides()
end

function ActionButtonKeybindService.applyFromSettings(settings)
    seedDefaultsFromScan()

    if settings == nil then
        ActionButtonKeybindService._overrides = {}
        ActionButtonKeybindService._loaded = true

        if not v1 then
            v1 = true

            for _, keybind in ipairs(ActionButtonService.active) do
                applyToButton(keybind)
            end

            v1 = false
        end
    else
        local overrides = ActionButtonKeybindValidate.validate(settings)

        if not overrides then
            warn("[ActionButtonKeybind] Ignoring invalid saved keybinds")

            return
        end

        ActionButtonKeybindService._overrides = overrides
        ActionButtonKeybindService._loaded = true
        scanLiveDefaults()
        ActionButtonKeybindService._overrides = stripDefaultOverrides(ActionButtonKeybindService._overrides)

        if not v1 then
            v1 = true

            for _, keybind in ipairs(ActionButtonService.active) do
                applyToButton(keybind)
            end

            v1 = false
        end
    end

    ActionButtonKeybindService.onChanged:Fire()
end

seedDefaultsFromScan()

return ActionButtonKeybindService
