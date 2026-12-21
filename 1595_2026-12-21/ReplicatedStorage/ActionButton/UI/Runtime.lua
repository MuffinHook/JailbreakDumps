local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local Utils = require(ReplicatedStorage.EzUi.Utils)
local createElement = Roact.createElement
local Maid = require(ReplicatedStorage.Std.Maid)
local InputUtils = require(script.Parent.InputUtils)
local InputUtils2 = require(ReplicatedStorage.Std.InputUtils)
local Radial = require(script.Parent.Radial)
local Grid = require(script.Parent.Grid)
local makeButton = require(script.Parent.makeButton)
local EditMode = require(script.Parent.EditMode)
local ActionButtonService = require(script.Parent.Parent.ActionButtonService)
local ActionButtonLayoutService = require(script.Parent.Parent.ActionButtonLayoutService)
local ActionButtonDefaults = require(script.Parent.Parent.ActionButtonDefaults)
local GameSettingsService = require(ReplicatedStorage.GameSettings.GameSettingsService)
local HotbarSystem = require(ReplicatedStorage.Hotbar.HotbarSystem)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)

local function isToggle(p1)
    local _inputTypePressed = p1._inputTypePressed

    if _inputTypePressed ~= Enum.UserInputType.Touch and _inputTypePressed ~= Enum.UserInputType.MouseButton1 then
        if _inputTypePressed == Enum.UserInputType.Gamepad1 and p1.gamepadIsToggle then
            return true
        end
    elseif p1.touchIsToggle or _inputTypePressed == Enum.UserInputType.Gamepad1 and p1.gamepadIsToggle then
        return true
    end

    return false
end

local function usesCustomLayout(p2)
    return ActionButtonLayoutService.isEnabled() and p2.name ~= nil and ActionButtonLayoutService.hasLayout(p2.name)
end

local Runtime = Roact.PureComponent:extend("Runtime")

Runtime.defaultProps = {
    gridPosition = UDim2.new(1, -10, 1, -70)
}

function Runtime.init(self)
    self._maid = Maid.new()
    self:_fetchInputType()
    self._maid:GiveTask(UserInputService.LastInputTypeChanged:Connect(function()
        self:_fetchInputType()
        self:_fetchState()
        task.delay(0, function()
            self:_updateViewType()
        end)
    end))
    self._maid:GiveTask(ActionButtonService.triggerUpdate:Connect(function()
        self:_fetchState()
    end))
    self._maid:GiveTask(ActionButtonLayoutService.onChanged:Connect(function()
        self:setState({
            customEnabled = ActionButtonLayoutService.isEnabled(),
            editing = ActionButtonLayoutService.isEditing(),
            layoutRevision = (self.state.layoutRevision or 0) + 1
        })
        self:_fetchState()
    end))
    self._editHotbarMaid = Maid.new()
    self._maid:GiveTask(self._editHotbarMaid)

    local function syncEditHotbar(p4)
        self._editHotbarMaid:DoCleaning()

        if p4 then
            self._editHotbarMaid:GiveTask(HotbarSystem.pushHide())
        end
    end

    self._maid:GiveTask(ActionButtonLayoutService.onEditModeChanged:Connect(function(editing)
        self:setState({
            editing = editing
        })
        self._editHotbarMaid:DoCleaning()

        if editing then
            self._editHotbarMaid:GiveTask(HotbarSystem.pushHide())
        end
    end))
    self:setState({
        layoutRevision = 0,
        customEnabled = ActionButtonLayoutService.isEnabled(),
        editing = ActionButtonLayoutService.isEditing()
    })

    local isEditing = ActionButtonLayoutService.isEditing()

    self._editHotbarMaid:DoCleaning()

    if isEditing then
        self._editHotbarMaid:GiveTask(HotbarSystem.pushHide())
    end

    self._maid:GiveTask(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        self:_updateViewType()
    end))
    self:_updateViewType()
    self:_fetchState()

    local function bindActionButtonHeight(actionButtonHeight)
        self:setState({
            actionButtonHeight = actionButtonHeight:getValue()
        })
        self._maid:GiveTask(actionButtonHeight.onChanged:Connect(function(actionButtonHeight)
            self:setState({
                actionButtonHeight = actionButtonHeight
            })
        end))
    end

    local actionButtonHeight = GameSettingsService.getSettingByName("actionButtonHeight")

    if actionButtonHeight then
        bindActionButtonHeight(actionButtonHeight)
    else
        self._maid:GiveTask(GameSettingsService.onAdded:Connect(function(actionButtonHeight)
            if actionButtonHeight.name == "actionButtonHeight" then
                bindActionButtonHeight(actionButtonHeight)
            end
        end))
    end
end

function Runtime._updateViewType(self)
    self:setState({
        touchControls = InputUtils2.isTouch(),
        isSmallScreen = Utils.isSmallScreen()
    })
    self:_fetchState()
end

function Runtime._fetchInputType(self)
    local LastInputType = UserInputService:GetLastInputType()

    if LastInputType == Enum.UserInputType.Gamepad1
        or LastInputType == Enum.UserInputType.Keyboard
        or LastInputType == Enum.UserInputType.Touch then
        self:setState({
            inputType = LastInputType
        })
    end
end

function Runtime._fetchStateButton(self, seen, p8, groupKey, i)
    local v1: string = ("%s_%d_%s"):format(groupKey, i, "onReleased")
    local v2 = ("%s_%d_%s"):format(groupKey, i, "onPressed")
    local v3 = ("%s_%d_%s"):format(groupKey, i, "image")
    local v4 = ("%s_%d_%s"):format(groupKey, i, "keyCode")
    local v5 = ("%s_%d_%s"):format(groupKey, i, "button")

    seen[v4] = InputUtils.getBestKeyCode(p8.keyCodes, self.state.inputType) or Roact.None

    if p8.useEvery and not p8.progressBinding then
        p8.progressBinding, p8.updateProgressBinding = Roact.createBinding(0)
    end

    local function releaseState(...)
        local _inputTypePressed = p8._inputTypePressed

        if (if _inputTypePressed ~= Enum.UserInputType.Touch then _inputTypePressed == Enum.UserInputType.MouseButton1
            and p8.touchIsToggle
            or _inputTypePressed == Enum.UserInputType.Gamepad1 and p8.gamepadIsToggle else p8.touchIsToggle or _inputTypePressed == Enum.UserInputType.Gamepad1 and p8.gamepadIsToggle) or not p8._i then
            return
        end

        local v7 = ("%s_%d_%s"):format(p8._groupKey, p8._i, "pressed")

        if self.state[v7] then
            self:setState({
                [v7] = false
            })
            p8._pressed = false

            if p8.onReleased then
                p8.onReleased(...)
            end
        end
    end

    seen[v1] = releaseState
    p8._releaseState = releaseState

    local function pressState(...)
        local v8 = ("%s_%d_%s"):format(p8._groupKey, p8._i, "pressed")
        local _inputTypePressed = p8._inputTypePressed
        local pressed = not (if _inputTypePressed ~= Enum.UserInputType.Touch then _inputTypePressed == Enum.UserInputType.MouseButton1
            and p8.touchIsToggle
            or _inputTypePressed == Enum.UserInputType.Gamepad1 and p8.gamepadIsToggle else p8.touchIsToggle or _inputTypePressed == Enum.UserInputType.Gamepad1 and p8.gamepadIsToggle) or not self.state[v8]

        if not not self.state[v8] ~= pressed then
            self:setState({
                [v8] = pressed
            })
            p8._pressed = pressed

            if pressed then
                if p8.useEvery and p8._lastUsed and os.clock() - p8._lastUsed < p8.useEvery then
                    return
                end

                if p8.onPressed then
                    local onPressed = p8.onPressed(...)

                    if p8.useEvery then
                        assert(
                            typeof(onPressed) == "boolean",
                            "onPressed must return a boolean is there is also a useEvery so that useEvery knows whether to set it as used or not"
                        )
                    end

                    if onPressed == false then
                        return
                    end
                end

                if p8.useEvery then
                    p8._lastUsed = os.clock()
                    p8._maid.progress = RunService.Heartbeat:Connect(function()
                        local elapsed = os.clock() - p8._lastUsed

                        p8.updateProgressBinding(elapsed / p8.useEvery)
                    end)
                    p8._maid.removeProgress = task.delay(p8.useEvery, function()
                        p8._maid.progress = nil
                        p8.updateProgressBinding(0)
                    end)
                end
            elseif p8.onReleased then
                p8.onReleased(...)
            end
        end
    end

    seen[v2] = pressState
    p8._pressState = pressState
    seen[v3] = p8.image or Roact.None
    seen[v5] = p8

    local v6 = ("%s_%d_%s"):format(groupKey, i, "pressed")

    if p8._pressed then
        seen[v6] = true
    else
        seen[v6] = false
    end

    p8._groupKey = groupKey
    p8._i = i
end

function Runtime._fetchState(self)
    for _, value in ipairs(ActionButtonService.active) do
        value._groupKey = nil
        value._i = nil
        value._releaseState = nil
        value._pressState = nil

        if not value._maid then
            value._maid = Maid.new()
        end
    end

    local seen = {}
    local v9 = ActionButtonLayoutService.isEnabled() and (self.state.touchControls or self.props.DEBUG_forceRadial)
    local v10 = ActionButtonService.getDataInner()
    local v11 = ActionButtonService.getDataOuter()
    local t1 = {}
    local v12 = ActionButtonDefaults.RESERVE_RADIAL_HOLES == true

    if v9 and not v12 then
        v10 = TableUtils.filter(v10, function(p10)
            if ActionButtonLayoutService.isEnabled()
                and p10.name ~= nil
                and ActionButtonLayoutService.hasLayout(p10.name) then
                table.insert(t1, p10)

                return false
            end

            return true
        end)
        v11 = TableUtils.filter(v11, function(p11)
            if ActionButtonLayoutService.isEnabled()
                and p11.name ~= nil
                and ActionButtonLayoutService.hasLayout(p11.name) then
                table.insert(t1, p11)

                return false
            end

            return true
        end)
    end

    seen.countInner = #v10

    for i, value in ipairs(v10) do
        if v9
            and v12
            and ActionButtonLayoutService.isEnabled()
            and value.name ~= nil
            and ActionButtonLayoutService.hasLayout(value.name) then
            seen[("%s_%d_hidden"):format("inner", i)] = true
            table.insert(t1, value)
        else
            seen[("%s_%d_hidden"):format("inner", i)] = Roact.None
            self:_fetchStateButton(seen, value, "inner", i)
        end
    end

    seen.countOuter = #v11

    for i, value in ipairs(v11) do
        if v9
            and v12
            and ActionButtonLayoutService.isEnabled()
            and value.name ~= nil
            and ActionButtonLayoutService.hasLayout(value.name) then
            seen[("%s_%d_hidden"):format("outer", i)] = true
            table.insert(t1, value)
        else
            seen[("%s_%d_hidden"):format("outer", i)] = Roact.None
            self:_fetchStateButton(seen, value, "outer", i)
        end
    end

    seen.countCustom = #t1

    for i, value in ipairs(t1) do
        self:_fetchStateButton(seen, value, "custom", i)

        local layout = ActionButtonLayoutService.getLayout(value.name)

        seen[("%s_%d_layout"):format("custom", i)] = layout
    end

    self:setState(seen)
end

function Runtime.didMount(self)
    local lastTime = 0

    self._maid:GiveTask(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then
            if input.KeyCode ~= Enum.KeyCode.ButtonA and input.KeyCode ~= Enum.KeyCode.ButtonR3 then
                return
            end

            if input.KeyCode == Enum.KeyCode.ButtonA then
                if GuiService.SelectedObject
                    or GuiService.MenuIsOpen
                    or os.clock() - lastTime < 0.1
                    or input.UserInputType ~= Enum.UserInputType.Keyboard
                        and input.UserInputType ~= Enum.UserInputType.Gamepad1 then
                    return
                end

                local KeyCode = input.KeyCode
                local t2 = {}

                for _, value in ipairs(ActionButtonService.active) do
                    if not value.disabled and value.keyCodes then
                        assert(typeof(value.keyCodes) == "table", "keyCodes was not a table")

                        if table.find(value.keyCodes, KeyCode) then
                            table.insert(t2, value)
                        end
                    end
                end

                if #t2 == 0 then
                    return
                end

                table.sort(t2, function(a, b)
                    return (a.priority or 1) > (b.priority or 1)
                end)

                for i = 1, #t2 do
                    local v13 = t2[i]

                    v13._keyCodePressed = KeyCode
                    v13._inputTypePressed = input.UserInputType

                    if v13._pressState then
                        v13._pressState(input.UserInputType)
                    end

                    if not v13.allowPassThrough then
                        break
                    end
                end

                return
            end
        end

        if input.UserInputType ~= Enum.UserInputType.Keyboard and input.UserInputType ~= Enum.UserInputType.Gamepad1 then
            return
        end

        KeyCode = input.KeyCode
        t2 = {}

        for _, value in ipairs(ActionButtonService.active) do
            if not value.disabled and value.keyCodes then
                assert(typeof(value.keyCodes) == "table", "keyCodes was not a table")

                if table.find(value.keyCodes, KeyCode) then
                    table.insert(t2, value)
                end
            end
        end

        if #t2 == 0 then
            return
        end

        sort = table.sort
        v14 = t2
        v15 = function(a, b)
            return (a.priority or 1) > (b.priority or 1)
        end
        sort(v14, v15)

        for i = 1, #t2 do
            local v13 = t2[i]

            v13._keyCodePressed = KeyCode
            v13._inputTypePressed = input.UserInputType

            if v13._pressState then
                v13._pressState(input.UserInputType)
            end

            if not v13.allowPassThrough then
                break
            end
        end
    end))
    self._maid:GiveTask(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Keyboard or input.UserInputType == Enum.UserInputType.Gamepad1 then
            local KeyCode = input.KeyCode

            for _, value in ipairs(ActionButtonService.active) do
                if value._keyCodePressed == KeyCode then
                    value._keyCodePressed = nil

                    if value._releaseState then
                        value._releaseState(input.UserInputType)
                    end
                end
            end
        end
    end))
    self._maid:GiveTask(GuiService.MenuClosed:Connect(function()
        lastTime = os.clock()
    end))
end

function Runtime._copyStateButton(self, p14, p15, p16)
    local v16: string = ("%s_%d_%s"):format(p15, p16, "onReleased")
    local v17 = ("%s_%d_%s"):format(p15, p16, "onPressed")
    local v18 = ("%s_%d_%s"):format(p15, p16, "image")
    local v19 = ("%s_%d_%s"):format(p15, p16, "pressed")
    local v20 = ("%s_%d_%s"):format(p15, p16, "keyCode")
    local v21 = ("%s_%d_%s"):format(p15, p16, "button")
    local v22 = ("%s_%d_hidden"):format(p15, p16)

    p14[v16] = self.state[v16]
    p14[v17] = self.state[v17]
    p14[v18] = self.state[v18]
    p14[v19] = self.state[v19]
    p14[v20] = self.state[v20]
    p14[v21] = self.state[v21]
    p14[v22] = self.state[v22]
end

function Runtime._renderCustomButtons(self)
    local children = {}
    local countCustom = self.state.countCustom or 0
    local ViewportSize = workspace.CurrentCamera.ViewportSize
    local v23 = math.min(ViewportSize.X, ViewportSize.Y)

    for i = 1, countCustom do
        local v24 = self.state[("%s_%d_layout"):format("custom", i)]

        if v24 then
            local t3 = {}

            self:_copyStateButton(t3, "custom", i)

            local v25: string = v24.size * v23
            local udim2 = UDim2.fromOffset(v25, v25)
            local v26 = UDim2.fromScale(v24.x, v24.y)

            children[("custom_%d"):format(i)] = makeButton(t3, "custom", i, i + 50, udim2, v26)
        end
    end

    return createElement("Frame", {
        BackgroundTransparency = 1,
        ZIndex = 50,
        Size = UDim2.fromScale(1, 1)
    }, children)
end

function Runtime.render(self)
    if self.state.editing then
        return createElement(EditMode)
    end

    if not ActionButtonService.enabled then
        return nil
    end

    local t4 = {}

    if self.state.countInner then
        for i = 1, self.state.countInner do
            self:_copyStateButton(t4, "inner", i)
        end
    end

    if self.state.countOuter then
        for i = 1, self.state.countOuter do
            self:_copyStateButton(t4, "outer", i)
        end
    end

    if not self.props.DEBUG_forceRadial and not self.state.touchControls then
        return createElement(
            Grid,
            Dictionary.merge({
                anchorPoint = Vector2.new(1, 1),
                size = UDim2.new(0.07, 0, 0.5, 0),
                position = self.props.gridPosition,
                countInner = self.state.countInner,
                countOuter = self.state.countOuter,
                enabled = self.props.enabled,
                color = self.props.color
            }, t4)
        )
    end

    local v27 = if not self.state.isSmallScreen then math.clamp(self.state.actionButtonHeight or 0, 0, 100) / 100 else 0
    local isSmallScreen = self.state.isSmallScreen
    local size, position

    if isSmallScreen then
        size = UDim2.new(0.6, 0, 0.6, 0)
        position = UDim2.new(1, 10, 1 - v27, -10)
    else
        size = UDim2.new(0.4, 0, 0.4, 0)
        position = UDim2.new(1, 10, 1 - v27, 10)
    end

    local element = createElement(
        Radial,
        Dictionary.merge({
            anchorPoint = Vector2.new(1, 1),
            size = size,
            position = position,
            countInner = self.state.countInner,
            countOuter = self.state.countOuter,
            enabled = self.props.enabled,
            color = self.props.color
        }, t4)
    )

    if (self.state.countCustom or 0) > 0 then
        return createElement("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1)
        }, {
            Radial = element,
            Custom = self:_renderCustomButtons()
        })
    end

    return element
end

function Runtime.willUnmount(self)
    self._maid:Destroy()
end

return Runtime
