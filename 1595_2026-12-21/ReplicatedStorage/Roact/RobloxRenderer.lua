local Binding = require(script.Parent.Binding)
local Children = require(script.Parent.PropMarkers.Children)
local ElementKind = require(script.Parent.ElementKind)
local SingleEventManager = require(script.Parent.SingleEventManager)
local getDefaultInstanceProperty = require(script.Parent.getDefaultInstanceProperty)
local Ref = require(script.Parent.PropMarkers.Ref)
local Type = require(script.Parent.Type)
local internalAssert = require(script.Parent.internalAssert)
local v1 = require(script.Parent.GlobalConfig).get()

local function identity(...)
    return ...
end

local function applyRef(prop, hostObject)
    if prop == nil then
        return
    end

    if typeof(prop) == "function" then
        prop(hostObject)
    elseif Type.of(prop) == Type.Binding then
        Binding.update(prop, hostObject)
    else
        error(("Invalid ref: Expected type Binding but got %s"):format((typeof(prop))))
    end
end

local function setRobloxInstanceProperty(instance, p1, p2)
    if p2 == nil then
        local ClassName = instance.ClassName
        local _, v2 = getDefaultInstanceProperty(ClassName, p1)

        p2 = v2
    end

    instance[p1] = p2
end

local function removeBinding(allBindings, p3)
    allBindings.bindings[p3]()
    allBindings.bindings[p3] = nil
end

local function attachBinding(allBindings, key, prop)
    local function updateBoundProperty(p4)
        local v3, v4 = xpcall(function()
            local hostObject = allBindings.hostObject
            local v5 = p4

            if v5 == nil then
                local ClassName = hostObject.ClassName
                local _, v6 = getDefaultInstanceProperty(ClassName, key)

                v5 = v6
            end

            hostObject[key] = v5
        end, identity)

        if not v3 then
            local source = allBindings.currentElement.source

            if source == nil then
                source = "<enable element tracebacks>"
            end

            local v7 = ("Error updating props:\n\t%s\nIn element:\n%s\n"):format(v4, source)

            error(v7, 0)
        end
    end

    if allBindings.bindings == nil then
        allBindings.bindings = {}
    end

    allBindings.bindings[key] = Binding.subscribe(prop, updateBoundProperty)
    updateBoundProperty(prop:getValue())
end

local function detachAllBindings(allBindings)
    if allBindings.bindings ~= nil then
        for _, value in pairs(allBindings.bindings) do
            value()
        end

        allBindings.bindings = nil
    end
end

local function applyProp(allBindings, key, prop, p5)
    if prop == p5 or key == Ref or key == Children then
        return
    end

    local v8 = Type.of(key)

    if v8 ~= Type.HostEvent and v8 ~= Type.HostChangeEvent then
        local v9 = Type.of(prop) == Type.Binding

        if Type.of(p5) == Type.Binding then
            allBindings.bindings[key]()
            allBindings.bindings[key] = nil
        end

        if v9 then
            attachBinding(allBindings, key, prop)
        else
            local hostObject = allBindings.hostObject
            local v10 = prop

            if v10 == nil then
                local ClassName = hostObject.ClassName
                local _, v11 = getDefaultInstanceProperty(ClassName, key)

                v10 = v11
            end

            hostObject[key] = v10
        end
    else
        if allBindings.eventManager == nil then
            allBindings.eventManager = SingleEventManager.new(allBindings.hostObject)
        end

        local name = key.name

        if v8 == Type.HostChangeEvent then
            allBindings.eventManager:connectPropertyChange(name, prop)
        else
            allBindings.eventManager:connectEvent(name, prop)
        end
    end
end

local function applyProps(allBindings, props)
    for key, prop in pairs(props) do
        applyProp(allBindings, key, prop, nil)
    end
end

local function updateProps(allBindings, props, props2)
    for key, prop in pairs(props2) do
        local prop2 = props[key]

        applyProp(allBindings, key, prop, prop2)
    end

    for key, prop in pairs(props) do
        if props2[key] == nil then
            applyProp(allBindings, key, nil, prop)
        end
    end
end

local RobloxRenderer = {}

function RobloxRenderer.isHostObject(object)
    return typeof(object) == "Instance"
end

function RobloxRenderer.mountHostNode(p6, allBindings)
    local currentElement = allBindings.currentElement
    local hostParent = allBindings.hostParent
    local hostKey = allBindings.hostKey

    if v1.internalTypeChecks then
        internalAssert(
            ElementKind.of(currentElement) == ElementKind.Host,
            "Element at given node is not a host Element"
        )
    end

    if v1.typeChecks then
        assert(currentElement.props.Name == nil, "Name can not be specified as a prop to a host component in Roact.")
        assert(
            currentElement.props.Parent == nil,
            "Parent can not be specified as a prop to a host component in Roact."
        )
    end

    local hostObject = Instance.new(currentElement.component)

    allBindings.hostObject = hostObject

    local v12, v13 = xpcall(function()
        applyProps(allBindings, currentElement.props)
    end, identity)

    if not v12 then
        local source = currentElement.source

        if source == nil then
            source = "<enable element tracebacks>"
        end

        local v14 = ("Error applying props:\n\t%s\nIn element:\n%s\n"):format(v13, source)

        error(v14, 0)
    end

    hostObject.Name = tostring(hostKey)

    local prop = currentElement.props[Children]

    if prop ~= nil then
        p6.updateVirtualNodeWithChildren(allBindings, allBindings.hostObject, prop)
    end

    hostObject.Parent = hostParent
    allBindings.hostObject = hostObject
    applyRef(currentElement.props[Ref], hostObject)

    if allBindings.eventManager ~= nil then
        allBindings.eventManager:resume()
    end
end

function RobloxRenderer.unmountHostNode(p7, p8)
    applyRef(p8.currentElement.props[Ref], nil)

    for _, child in pairs(p8.children) do
        p7.unmountVirtualNode(child)
    end

    if p8.bindings ~= nil then
        for _, value in pairs(p8.bindings) do
            value()
        end

        p8.bindings = nil
    end

    p8.hostObject:Destroy()
end

function RobloxRenderer.updateHostNode(p9, allBindings, p10)
    local props = allBindings.currentElement.props
    local props2 = p10.props

    if allBindings.eventManager ~= nil then
        allBindings.eventManager:suspend()
    end

    if props[Ref] ~= props2[Ref] then
        applyRef(props[Ref], nil)
        applyRef(props2[Ref], allBindings.hostObject)
    end

    local v15, v16 = xpcall(function()
        updateProps(allBindings, props, props2)
    end, identity)

    if not v15 then
        local source = p10.source

        if source == nil then
            source = "<enable element tracebacks>"
        end

        local v17 = ("Error updating props:\n\t%s\nIn element:\n%s\n"):format(v16, source)

        error(v17, 0)
    end

    local prop = p10.props[Children]

    if prop ~= nil or props[Children] ~= nil then
        p9.updateVirtualNodeWithChildren(allBindings, allBindings.hostObject, prop)
    end

    if allBindings.eventManager ~= nil then
        allBindings.eventManager:resume()
    end

    return allBindings
end

return RobloxRenderer
