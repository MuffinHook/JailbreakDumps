require(script.Parent.Types)

return function(p1)
    local internal = {
        _version = " 2.5.0 ",
        _started = false,
        _shutdown = false,
        _cycleTick = 0,
        _deltaTime = 0,
        _globalRefreshRequested = false,
        _refreshCounter = 0,
        _refreshLevel = 1,
        _refreshStack = table.create(16),
        _widgets = {},
        _stackIndex = 1,
        _rootInstance = nil
    }

    internal._rootWidget = {
        ID = "R",
        type = "Root",
        ZIndex = 0,
        ZOffset = 0,
        Instance = internal._rootInstance
    }
    internal._lastWidget = internal._rootWidget
    internal._rootConfig = {}
    internal._config = internal._rootConfig
    internal._IDStack = { "R" }
    internal._usedIDs = {}
    internal._pushedIds = {}
    internal._newID = false
    internal._nextWidgetId = nil
    internal._states = {}
    internal._postCycleCallbacks = {}
    internal._connectedFunctions = {}
    internal._connections = {}
    internal._initFunctions = {}
    internal._fullErrorTracebacks = game:GetService("RunService"):IsStudio()
    internal._cycleCoroutine = coroutine.create(function()
        while internal._started do
            for _, connectedFunction in internal._connectedFunctions do
                debug.profilebegin("Iris/Connection")

                local ok, result = pcall(connectedFunction)

                debug.profileend()

                if not ok then
                    internal._stackIndex = 1
                    coroutine.yield(false, result)
                end
            end

            coroutine.yield(true)
        end
    end)

    local stateClass = {}

    stateClass.__index = stateClass

    function stateClass.get(self)
        return self.value
    end

    function stateClass.set(self: table, value, p4: boolean?)
        if value == self.value and p4 ~= true then
            return self.value
        end

        self.value = value
        self.lastChangeTick = p1.Internal._cycleTick

        for _, connectedWidget in self.ConnectedWidgets do
            if connectedWidget.lastCycleTick ~= -1 then
                internal._widgets[connectedWidget.type].UpdateState(connectedWidget)
            end
        end

        for _, connectedFunction in self.ConnectedFunctions do
            connectedFunction(value)
        end

        return self.value
    end

    function stateClass.onChange(self: table, connectedFunction: (...any) -> ...any)
        local v1 = #self.ConnectedFunctions + 1

        self.ConnectedFunctions[v1] = connectedFunction

        return function()
            self.ConnectedFunctions[v1] = nil
        end
    end

    function stateClass.changed(self)
        return self.lastChangeTick + 1 == internal._cycleTick
    end

    internal.StateClass = stateClass

    function internal._cycle(deltaTime: number)
        if p1.Disabled then
            return
        end

        internal._rootWidget.lastCycleTick = internal._cycleTick

        if internal._rootInstance == nil or internal._rootInstance.Parent == nil then
            p1.ForceRefresh()
        end

        for _, value in internal._lastVDOM do
            if value.lastCycleTick ~= internal._cycleTick and value.lastCycleTick ~= -1 then
                internal._DiscardWidget(value)
            end
        end

        setmetatable(internal._lastVDOM, {
            __mode = "kv"
        })
        internal._lastVDOM = internal._VDOM
        internal._VDOM = internal._generateEmptyVDOM()
        task.spawn(function()
            for _, postCycleCallback in internal._postCycleCallbacks do
                postCycleCallback()
            end
        end)

        if internal._globalRefreshRequested then
            internal._generateSelectionImageObject()
            internal._globalRefreshRequested = false

            for _, value in internal._lastVDOM do
                internal._DiscardWidget(value)
            end

            internal._generateRootInstance()
            internal._lastVDOM = internal._generateEmptyVDOM()
        end

        internal._cycleTick += 1
        internal._deltaTime = deltaTime

        local _usedIDs = internal._usedIDs

        table.clear(_usedIDs)

        if (internal.parentInstance:IsA("GuiBase2d") or internal.parentInstance:IsA("BasePlayerGui")) == false then
            error("The Iris parent instance will not display any GUIs.")
        end

        if internal._fullErrorTracebacks then
            for _, connectedFunction in internal._connectedFunctions do
                connectedFunction()
            end
        else
            local v2 = coroutine.status(internal._cycleCoroutine)

            if v2 == "suspended" then
                local _, v3, v4 = coroutine.resume(internal._cycleCoroutine)

                if v3 == false then
                    error(v4, 0)
                end
            elseif v2 == "running" then
                error("Iris cycleCoroutine took to long to yield. Connected functions should not yield.")
            else
                error("unrecoverable state")
            end
        end

        if internal._stackIndex ~= 1 then
            internal._stackIndex = 1
            error("Too few calls to Iris.End().", 0)
        end

        if #internal._pushedIds ~= 0 then
            error("Too few calls to Iris.PopId().", 0)
        end
    end

    function internal._NoOp()
    end

    function internal.WidgetConstructor(p7: string, p8)
        local t1 = {
            All = {
                Required = { "Generate", "Discard", "Update", "Args", "Events", "hasChildren", "hasState" },
                Optional = {}
            },
            IfState = {
                Required = { "GenerateState", "UpdateState" },
                Optional = {}
            },
            IfChildren = {
                Required = { "ChildAdded" },
                Optional = { "ChildDiscarded" }
            }
        }
        local widget = {}

        for _, value in t1.All.Required do
            assert(p8[value] ~= nil, `field {value} is missing from widget {p7}, it is required for all widgets`)
            widget[value] = p8[value]
        end

        for _, value in t1.All.Optional do
            if p8[value] == nil then
                widget[value] = internal._NoOp
            else
                widget[value] = p8[value]
            end
        end

        if p8.hasState then
            for _, value in t1.IfState.Required do
                assert(
                    p8[value] ~= nil,
                    `field {value} is missing from widget {p7}, it is required for all widgets with state`
                )
                widget[value] = p8[value]
            end

            for _, value in t1.IfState.Optional do
                if p8[value] == nil then
                    widget[value] = internal._NoOp
                else
                    widget[value] = p8[value]
                end
            end
        end

        if p8.hasChildren then
            for _, value in t1.IfChildren.Required do
                assert(
                    p8[value] ~= nil,
                    `field {value} is missing from widget {p7}, it is required for all widgets with children`
                )
                widget[value] = p8[value]
            end

            for _, value in t1.IfChildren.Optional do
                if p8[value] == nil then
                    widget[value] = internal._NoOp
                else
                    widget[value] = p8[value]
                end
            end
        end

        internal._widgets[p7] = widget
        p1.Args[p7] = widget.Args

        local argNames = {}

        for key, arg in widget.Args do
            argNames[arg] = key
        end

        widget.ArgNames = argNames

        for key, _ in widget.Events do
            if p1.Events[key] == nil then
                p1.Events[key] = function()
                    return internal._EventCall(internal._lastWidget, key)
                end
            end
        end
    end

    function internal._Insert(p9: string, t2, state)
        local id = internal._getID(3)
        local widget = internal._widgets[p9]

        if internal._VDOM[id] then
            return internal._ContinueWidget(id, p9)
        end

        local providedArguments = {}

        if t2 ~= nil then
            if type(t2) ~= "table" then
                t2 = { t2 }
            end

            for key, providedArgument in t2 do
                assert(
                    key > 0,
                    `Widget Arguments must be a positive number, not {key} of type {typeof(key)} for {providedArgument}.`
                )
                providedArguments[widget.ArgNames[key]] = providedArgument
            end
        end

        table.freeze(providedArguments)

        local connectedWidget = internal._lastVDOM[id]

        if connectedWidget and p9 == connectedWidget.type and internal._refreshCounter > 0 then
            internal._DiscardWidget(connectedWidget)
            connectedWidget = nil
        end

        local lastWidget = if connectedWidget == nil then internal._GenNewWidget(p9, providedArguments, state, id) else connectedWidget
        local parentWidget = lastWidget.parentWidget

        if lastWidget.type ~= "Window" and lastWidget.type ~= "Tooltip" then
            if lastWidget.ZIndex ~= parentWidget.ZOffset then
                parentWidget.ZUpdate = true
            end

            if parentWidget.ZUpdate then
                lastWidget.ZIndex = parentWidget.ZOffset

                if lastWidget.Instance then
                    lastWidget.Instance.ZIndex = lastWidget.ZIndex
                    lastWidget.Instance.LayoutOrder = lastWidget.ZIndex
                end
            end
        end

        if parentWidget.type == "Table" then
            parentWidget._rowCycles[parentWidget._rowIndex] = internal._cycleTick
        end

        if internal._deepCompare(lastWidget.providedArguments, providedArguments) == false then
            lastWidget.arguments = internal._deepCopy(providedArguments)
            lastWidget.providedArguments = providedArguments
            widget.Update(lastWidget)
        end

        lastWidget.lastCycleTick = internal._cycleTick
        parentWidget.ZOffset += 1

        if widget.hasChildren then
            lastWidget.ZOffset = 0
            lastWidget.ZUpdate = false
            internal._stackIndex += 1
            internal._IDStack[internal._stackIndex] = lastWidget.ID
        end

        internal._VDOM[id] = lastWidget
        internal._lastWidget = lastWidget

        return lastWidget
    end

    function internal._GenNewWidget(p10: string, providedArguments, state, id)
        local v5 = internal._IDStack[internal._stackIndex]
        local v6 = internal._VDOM[v5]
        local widget = internal._widgets[p10]
        local connectedWidget = {}

        setmetatable(connectedWidget, connectedWidget)
        connectedWidget.ID = id
        connectedWidget.type = p10
        connectedWidget.parentWidget = v6
        connectedWidget.trackedEvents = {}
        connectedWidget.ZIndex = v6.ZOffset
        connectedWidget.Instance = widget.Generate(connectedWidget)

        local parentWidget = connectedWidget.parentWidget

        if internal._config.Parent then
            connectedWidget.Instance.Parent = internal._config.Parent
        else
            connectedWidget.Instance.Parent = internal._widgets[parentWidget.type].ChildAdded(parentWidget, connectedWidget)
        end

        connectedWidget.providedArguments = providedArguments
        connectedWidget.arguments = internal._deepCopy(providedArguments)
        widget.Update(connectedWidget)

        local stateMT

        if widget.hasState then
            if state then
                for stateName, value in state do
                    if type(value) ~= "table" or getmetatable(value) ~= internal.StateClass then
                        state[stateName] = internal._widgetState(connectedWidget, stateName, value)
                    end

                    state[stateName].lastChangeTick = internal._cycleTick
                end

                connectedWidget.state = state

                for _, value in state do
                    value.ConnectedWidgets[connectedWidget.ID] = connectedWidget
                end
            else
                connectedWidget.state = {}
            end

            widget.GenerateState(connectedWidget)
            widget.UpdateState(connectedWidget)
            connectedWidget.stateMT = {}
            setmetatable(connectedWidget.state, connectedWidget.stateMT)
            connectedWidget.__index = connectedWidget.state
            stateMT = connectedWidget.stateMT
        else
            stateMT = connectedWidget
        end

        function stateMT.__index(_, key)
            return function()
                return internal._EventCall(connectedWidget, key)
            end
        end

        return connectedWidget
    end

    function internal._ContinueWidget(id, p12: string)
        local widget = internal._widgets[p12]
        local lastWidget = internal._VDOM[id]

        if widget.hasChildren then
            internal._stackIndex += 1
            internal._IDStack[internal._stackIndex] = lastWidget.ID
        end

        internal._lastWidget = lastWidget

        return lastWidget
    end

    function internal._DiscardWidget(connectedWidget)
        local parentWidget = connectedWidget.parentWidget

        if parentWidget then
            internal._widgets[parentWidget.type].ChildDiscarded(parentWidget, connectedWidget)
        end

        internal._widgets[connectedWidget.type].Discard(connectedWidget)
        connectedWidget.lastCycleTick = -1
    end

    function internal._widgetState(connectedWidget, stateName: string, value)
        local id = connectedWidget.ID .. stateName

        if internal._states[id] then
            internal._states[id].ConnectedWidgets[connectedWidget.ID] = connectedWidget
            internal._states[id].lastChangeTick = internal._cycleTick

            return internal._states[id]
        end

        local state = {
            ID = id,
            value = value,
            lastChangeTick = internal._cycleTick,
            ConnectedWidgets = {
                [connectedWidget.ID] = connectedWidget
            },
            ConnectedFunctions = {}
        }

        setmetatable(state, internal.StateClass)
        internal._states[id] = state

        return state
    end

    function internal._EventCall(connectedWidget, key: string)
        local event = internal._widgets[connectedWidget.type].Events[key]

        assert(event ~= nil, `widget {connectedWidget.type} has no event of name {key}`)

        if connectedWidget.trackedEvents[key] == nil then
            event.Init(connectedWidget)
            connectedWidget.trackedEvents[key] = true
        end

        return event.Get(connectedWidget)
    end

    function internal._GetParentWidget()
        return internal._VDOM[internal._IDStack[internal._stackIndex]]
    end

    function internal._generateEmptyVDOM()
        return {
            R = internal._rootWidget
        }
    end

    function internal._generateRootInstance()
        internal._rootInstance = internal._widgets.Root.Generate(internal._widgets.Root)
        internal._rootInstance.Parent = internal.parentInstance
        internal._rootWidget.Instance = internal._rootInstance
    end

    function internal._generateSelectionImageObject()
        if internal.SelectionImageObject then
            internal.SelectionImageObject:Destroy()
        end

        local Frame = Instance.new("Frame")

        Frame.Position = UDim2.fromOffset(-1, -1)
        Frame.Size = UDim2.new(1, 2, 1, 2)
        Frame.BackgroundColor3 = internal._config.SelectionImageObjectColor
        Frame.BackgroundTransparency = internal._config.SelectionImageObjectTransparency
        Frame.BorderSizePixel = 0
        internal._utility.UIStroke(
            Frame,
            1,
            internal._config.SelectionImageObjectBorderColor,
            internal._config.SelectionImageObjectBorderTransparency
        )
        internal._utility.UICorner(Frame, 2)
        internal.SelectionImageObject = Frame
    end

    function internal._getID(p13: number)
        if internal._nextWidgetId then
            local _nextWidgetId = internal._nextWidgetId

            internal._nextWidgetId = nil

            return _nextWidgetId
        end

        local v7 = 1 + (p13 or 1)
        local v8 = ""
        local v9 = debug.info(v7, "l")

        while v9 ~= -1 and v9 ~= nil do
            v8 ..= "+" .. v9
            v7 += 1
            v9 = debug.info(v7, "l")
        end

        local v10 = internal._usedIDs[v8]

        if v10 then
            internal._usedIDs[v8] += 1
            v10 += 1
        else
            internal._usedIDs[v8] = 1
            v10 = 1
        end

        if #internal._pushedIds == 0 then
            return v8 .. ":" .. v10
        end

        if internal._newID then
            internal._newID = false

            return v8 .. "::" .. table.concat(internal._pushedIds, "\\")
        end

        return v8 .. ":" .. v10 .. ":" .. table.concat(internal._pushedIds, "\\")
    end

    function internal._deepCompare(providedArguments: table, p14: table)
        for key, providedArgument in providedArguments do
            local v11 = p14[key]

            if type(providedArgument) == "table" then
                if not v11 or type(v11) ~= "table" or internal._deepCompare(providedArgument, v11) == false then
                    return false
                end
            elseif type(providedArgument) ~= type(v11) or providedArgument ~= v11 then
                return false
            end
        end

        return true
    end

    function internal._deepCopy(providedArguments: table)
        local newProvidedArguments = table.clone(providedArguments)

        for key, providedArgument in providedArguments do
            if type(providedArgument) == "table" then
                newProvidedArguments[key] = internal._deepCopy(providedArgument)
            end
        end

        return newProvidedArguments
    end

    internal._lastVDOM = internal._generateEmptyVDOM()
    internal._VDOM = internal._generateEmptyVDOM()
    p1.Internal = internal
    p1._config = internal._config

    return internal
end
