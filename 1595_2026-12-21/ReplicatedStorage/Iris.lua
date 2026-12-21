require(script.Types)
local Iris = {}
local v1 = require(script.Internal)(Iris)

Iris.Disabled = false
Iris.Args = {}
Iris.Events = {}

function Iris.Init(PlayerGui, p1, p2: boolean)
    assert(v1._shutdown == false, "Iris.Init() cannot be called once shutdown.")
    assert(v1._started == false or p2 == true, "Iris.Init() can only be called once.")

    if v1._started then
        return Iris
    end

    if PlayerGui == nil then
        PlayerGui = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    end

    if p1 == nil then
        p1 = game:GetService("RunService").Heartbeat
    end

    v1.parentInstance = PlayerGui
    v1._started = true
    v1._generateRootInstance()
    v1._generateSelectionImageObject()

    for _, initFunction in v1._initFunctions do
        initFunction()
    end

    task.spawn(function()
        if typeof(p1) == "function" then
            while v1._started do
                local v2 = p1()

                v1._cycle(v2)
            end
        elseif p1 ~= nil and p1 ~= false then
            v1._eventConnection = p1:Connect(function(...)
                v1._cycle(...)
            end)
        end
    end)

    return Iris
end

function Iris.Shutdown()
    v1._started = false
    v1._shutdown = true

    if v1._eventConnection then
        v1._eventConnection:Disconnect()
    end

    v1._eventConnection = nil

    if v1._rootWidget then
        if v1._rootWidget.Instance then
            v1._widgets.Root.Discard(v1._rootWidget)
        end

        v1._rootInstance = nil
    end

    if v1.SelectionImageObject then
        v1.SelectionImageObject:Destroy()
    end

    for _, connection in v1._connections do
        connection:Disconnect()
    end
end

function Iris.Connect(_: table, connectedFunction: (...any) -> ...any)
    if v1._started == false then
        warn("Iris:Connect() was called before calling Iris.Init(); always initialise Iris first.")
    end

    local v3 = #v1._connectedFunctions + 1

    v1._connectedFunctions[v3] = connectedFunction

    return function()
        v1._connectedFunctions[v3] = nil
    end
end

function Iris.Append(p4)
    local ParentWidget = v1._GetParentWidget()

    p4.Parent = if v1._config.Parent then v1._config.Parent else v1._widgets[ParentWidget.type].ChildAdded(ParentWidget, {
        type = "userInstance"
    })
end

function Iris.End()
    if v1._stackIndex == 1 then
        error("Too many calls to Iris.End().", 2)
    end

    v1._IDStack[v1._stackIndex] = nil
    v1._stackIndex -= 1
end

function Iris.ForceRefresh()
    v1._globalRefreshRequested = true
end

function Iris.UpdateGlobalConfig(p5: table)
    for key, value in p5 do
        v1._rootConfig[key] = value
    end

    Iris.ForceRefresh()
end

function Iris.PushConfig(p6: table)
    local v4 = Iris.State(-1)

    if v4.value == -1 then
        v4:set(p6)
    elseif v1._deepCompare(v4:get(), p6) == false then
        v4:set(p6)
        v1._refreshStack[v1._refreshLevel] = true
        v1._refreshCounter += 1
    end

    v1._refreshLevel += 1
    v1._config = setmetatable(p6, {
        __index = v1._config
    })
end

function Iris.PopConfig()
    v1._refreshLevel -= 1

    if v1._refreshStack[v1._refreshLevel] == true then
        v1._refreshCounter -= 1
        v1._refreshStack[v1._refreshLevel] = nil
    end

    v1._config = getmetatable(v1._config).__index
end

Iris.TemplateConfig = require(script.config)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.colorDark)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.sizeDefault)
Iris.UpdateGlobalConfig(Iris.TemplateConfig.utilityDefault)
v1._globalRefreshRequested = false

function Iris.PushId(p7)
    assert(typeof(p7) == "string", "The ID argument to Iris.PushId() to be a string.")
    v1._newID = true
    table.insert(v1._pushedIds, p7)
end

function Iris.PopId()
    if #v1._pushedIds ~= 0 then
        table.remove(v1._pushedIds)
    end
end

function Iris.SetNextWidgetID(nextWidgetId)
    v1._nextWidgetId = nextWidgetId
end

function Iris.State(value)
    local id = v1._getID(2)

    if v1._states[id] then
        return v1._states[id]
    end

    local state = {
        ID = id,
        value = value,
        lastChangeTick = Iris.Internal._cycleTick,
        ConnectedWidgets = {},
        ConnectedFunctions = {}
    }

    setmetatable(state, v1.StateClass)
    v1._states[id] = state

    return state
end

function Iris.WeakState(value)
    local id = v1._getID(2)

    if v1._states[id] then
        if next(v1._states[id].ConnectedWidgets) == nil then
            v1._states[id] = nil
        else
            return v1._states[id]
        end
    end

    local state = {
        ID = id,
        value = value,
        lastChangeTick = Iris.Internal._cycleTick,
        ConnectedWidgets = {},
        ConnectedFunctions = {}
    }

    setmetatable(state, v1.StateClass)
    v1._states[id] = state

    return state
end

function Iris.VariableState(value, p8: (...any) -> ...any)
    local id = v1._getID(2)
    local state = v1._states[id]

    if state then
        if value ~= state.value then
            state:set(value)
        end

        return state
    end

    local state2 = {
        ID = id,
        value = value,
        lastChangeTick = Iris.Internal._cycleTick,
        ConnectedWidgets = {},
        ConnectedFunctions = {}
    }

    setmetatable(state2, v1.StateClass)
    v1._states[id] = state2
    state2:onChange(p8)

    return state2
end

function Iris.TableState(p9: table, p10, p11: ((...any) -> ...any)?)
    local value = p9[p10]
    local id = v1._getID(2)
    local state = v1._states[id]

    if state then
        if value ~= state.value then
            state:set(value)
        end

        return state
    end

    local state2 = {
        ID = id,
        value = value,
        lastChangeTick = Iris.Internal._cycleTick,
        ConnectedWidgets = {},
        ConnectedFunctions = {}
    }

    setmetatable(state2, v1.StateClass)
    v1._states[id] = state2
    state2:onChange(function()
        if p11 == nil or p11(state2.value) then
            p9[p10] = state2.value
        end
    end)

    return state2
end

function Iris.ComputedState(p12, callback: (...any) -> ...any)
    local id = v1._getID(2)

    if v1._states[id] then
        return v1._states[id]
    end

    local state = {
        ID = id,
        value = callback(p12.value),
        lastChangeTick = Iris.Internal._cycleTick,
        ConnectedWidgets = {},
        ConnectedFunctions = {}
    }

    setmetatable(state, v1.StateClass)
    v1._states[id] = state
    p12:onChange(function(p13)
        state:set(callback(p13))
    end)

    return state
end

Iris.ShowDemoWindow = require(script.demoWindow)(Iris)
require(script.widgets)(v1)
require(script.API)(Iris)

return Iris
