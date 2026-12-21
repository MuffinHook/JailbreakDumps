local assign = require(script.Parent.assign)
local ComponentLifecyclePhase = require(script.Parent.ComponentLifecyclePhase)
local Type = require(script.Parent.Type)
local Symbol = require(script.Parent.Symbol)
local invalidSetStateMessages = require(script.Parent.invalidSetStateMessages)
local internalAssert = require(script.Parent.internalAssert)
local v1 = require(script.Parent.GlobalConfig).get()
local InternalData = Symbol.named("InternalData")
local t1 = {}

function t1.__tostring(self)
    return self.__componentName
end

local Component = {}

setmetatable(Component, t1)
Component[Type] = Type.StatefulComponentClass
Component.__index = Component
Component.__componentName = "Component"

function Component.extend(statefulComponentClass, p2)
    if v1.typeChecks then
        assert(Type.of(statefulComponentClass) == Type.StatefulComponentClass, "Invalid `self` argument to `extend`.")
        assert(typeof(p2) == "string", "Component class name must be a string")
    end

    local self = {}

    for key, value in pairs(statefulComponentClass) do
        if key ~= "extend" then
            self[key] = value
        end
    end

    self[Type] = Type.StatefulComponentClass
    self.__index = self
    self.__componentName = p2
    setmetatable(self, t1)

    return self
end

function Component.__getDerivedState(statefulComponentInstance, p3, p4)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__getDerivedState`"
        )
    end

    local componentClass = statefulComponentInstance[InternalData].componentClass

    if componentClass.getDerivedStateFromProps ~= nil then
        local derivedState = componentClass.getDerivedStateFromProps(p3, p4)

        if derivedState ~= nil then
            if v1.typeChecks then
                assert(typeof(derivedState) == "table", "getDerivedStateFromProps must return a table!")
            end

            return derivedState
        end
    end

    return nil
end

function Component.setState(statefulComponentInstance, state)
    if v1.typeChecks then
        assert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid `self` argument to `extend`."
        )
    end

    local v2 = statefulComponentInstance[InternalData]
    local lifecyclePhase = v2.lifecyclePhase

    if lifecyclePhase ~= ComponentLifecyclePhase.ShouldUpdate
        and lifecyclePhase ~= ComponentLifecyclePhase.WillUpdate
        and lifecyclePhase ~= ComponentLifecyclePhase.Render then
        if lifecyclePhase == ComponentLifecyclePhase.WillUnmount then
            return
        end

        local pendingState = v2.pendingState
        local v4

        if typeof(state) == "function" then
            v4 = state(pendingState or statefulComponentInstance.state, statefulComponentInstance.props)

            if v4 == nil then
                return
            end
        elseif typeof(state) == "table" then
            v4 = state
        else
            error("Invalid argument to setState, expected function or table", 2)
        end

        local v5 = if pendingState ~= nil then assign(pendingState, v4) else assign({}, statefulComponentInstance.state, v4)

        if lifecyclePhase == ComponentLifecyclePhase.Init then
            statefulComponentInstance.state = assign(
                v5,
                (statefulComponentInstance:__getDerivedState(statefulComponentInstance.props, v5))
            )

            return
        end

        if lifecyclePhase == ComponentLifecyclePhase.DidMount
            or lifecyclePhase == ComponentLifecyclePhase.DidUpdate
            or lifecyclePhase == ComponentLifecyclePhase.ReconcileChildren then
            v2.pendingState = assign(
                v5,
                (statefulComponentInstance:__getDerivedState(statefulComponentInstance.props, v5))
            )

            return
        end

        if lifecyclePhase == ComponentLifecyclePhase.Idle then
            statefulComponentInstance:__update(nil, v5)

            return
        end

        local v6 = invalidSetStateMessages.default:format((tostring(v2.componentClass)))

        error(v6, 2)

        return
    end

    local v3 = invalidSetStateMessages[v2.lifecyclePhase]:format((tostring(v2.componentClass)))

    error(v3, 2)

    local pendingState = v2.pendingState
    local v4

    if typeof(state) == "function" then
        v4 = state(pendingState or statefulComponentInstance.state, statefulComponentInstance.props)

        if v4 == nil then
            return
        end
    elseif typeof(state) == "table" then
        v4 = state
    else
        error("Invalid argument to setState, expected function or table", 2)
    end

    local v5 = if pendingState ~= nil then assign(pendingState, v4) else assign({}, statefulComponentInstance.state, v4)

    if lifecyclePhase == ComponentLifecyclePhase.Init then
        statefulComponentInstance.state = assign(
            v5,
            (statefulComponentInstance:__getDerivedState(statefulComponentInstance.props, v5))
        )
    elseif lifecyclePhase ~= ComponentLifecyclePhase.DidMount then
        if lifecyclePhase == ComponentLifecyclePhase.DidUpdate
            or lifecyclePhase == ComponentLifecyclePhase.ReconcileChildren then
            props = statefulComponentInstance.props
            v7 = v5
            derivedState = statefulComponentInstance:__getDerivedState(props, v7)
            v8 = derivedState
            v9 = assign
            v10 = v5
            v11 = v8
            v12 = v9(v10, v11)
            v2.pendingState = v12
        elseif lifecyclePhase == ComponentLifecyclePhase.Idle then
            statefulComponentInstance:__update(nil, v5)
        else
            local v6 = invalidSetStateMessages.default:format((tostring(v2.componentClass)))

            error(v6, 2)
        end
    else
        v2.pendingState = assign(v5, (statefulComponentInstance:__getDerivedState(statefulComponentInstance.props, v5)))
    end
end

function Component.getElementTraceback(self)
    return self[InternalData].virtualNode.currentElement.source
end

function Component.render(self)
    local v13 = ("The component %q is missing the `render` method.\n`render` must be defined when creating a Roact component!"):format((tostring(self[InternalData].componentClass)))

    error(v13, 0)
end

function Component.__getContext(statefulComponentInstance, p7)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__getContext`"
        )
        internalAssert(p7 ~= nil, "Context key cannot be nil")
    end

    return statefulComponentInstance[InternalData].virtualNode.context[p7]
end

function Component.__addContext(statefulComponentInstance, p8, p9)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__addContext`"
        )
    end

    local virtualNode = statefulComponentInstance[InternalData].virtualNode

    if virtualNode.originalContext == nil then
        virtualNode.originalContext = virtualNode.context
    end

    local context = virtualNode.context

    virtualNode.context = assign({}, context, {
        [p8] = p9
    })
end

function Component.__validateProps(self, props)
    if not v1.propValidation then
        return
    end

    local validateProps = self[InternalData].componentClass.validateProps

    if validateProps == nil then
        return
    end

    if typeof(validateProps) ~= "function" then
        error(("validateProps must be a function, but it is a %s.\nCheck the definition of the component %q."):format(
            typeof(validateProps),
            self.__componentName
        ))
    end

    local v14, v15 = validateProps(props)

    if not v14 then
        v15 = v15 or "<Validator function did not supply a message>"
        error(
            ("Property validation failed in %s: %s\n\n%s"):format(
                self.__componentName,
                tostring(v15),
                self:getElementTraceback() or "<enable element tracebacks>"
            ),
            0
        )
    end
end

function Component.__mount(statefulComponentClass, reconciler, virtualNode)
    if v1.internalTypeChecks then
        internalAssert(Type.of(statefulComponentClass) == Type.StatefulComponentClass, "Invalid use of `__mount`")
        internalAssert(Type.of(virtualNode) == Type.VirtualNode, "Expected arg #2 to be of type VirtualNode")
    end

    local currentElement = virtualNode.currentElement
    local hostParent = virtualNode.hostParent
    local t2 = {
        pendingState = nil,
        reconciler = reconciler,
        virtualNode = virtualNode,
        componentClass = statefulComponentClass,
        lifecyclePhase = ComponentLifecyclePhase.Init
    }
    local instance = {
        [Type] = Type.StatefulComponentInstance,
        [InternalData] = t2
    }

    setmetatable(instance, statefulComponentClass)
    virtualNode.instance = instance

    local props = currentElement.props

    if statefulComponentClass.defaultProps ~= nil then
        props = assign({}, statefulComponentClass.defaultProps, props)
    end

    instance:__validateProps(props)
    instance.props = props
    instance._context = assign({}, virtualNode.legacyContext)
    instance.state = assign({}, instance:__getDerivedState(instance.props, {}))

    if instance.init ~= nil then
        instance:init(instance.props)
        assign(instance.state, instance:__getDerivedState(instance.props, instance.state))
    end

    virtualNode.legacyContext = instance._context
    t2.lifecyclePhase = ComponentLifecyclePhase.Render

    local v16 = instance:render()

    t2.lifecyclePhase = ComponentLifecyclePhase.ReconcileChildren
    reconciler.updateVirtualNodeWithRenderResult(virtualNode, hostParent, v16)

    if instance.didMount ~= nil then
        t2.lifecyclePhase = ComponentLifecyclePhase.DidMount
        instance:didMount()
    end

    if t2.pendingState ~= nil then
        instance:__update(nil, nil)
    end

    t2.lifecyclePhase = ComponentLifecyclePhase.Idle
end

function Component.__unmount(statefulComponentInstance)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__unmount`"
        )
    end

    local v17 = statefulComponentInstance[InternalData]
    local virtualNode = v17.virtualNode
    local reconciler = v17.reconciler

    if statefulComponentInstance.willUnmount ~= nil then
        v17.lifecyclePhase = ComponentLifecyclePhase.WillUnmount
        statefulComponentInstance:willUnmount()
    end

    for _, child in pairs(virtualNode.children) do
        reconciler.unmountVirtualNode(child)
    end
end

function Component.__update(statefulComponentInstance, p11, p12)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__update`"
        )
        internalAssert(Type.of(p11) == Type.Element or p11 == nil, "Expected arg #1 to be of type Element or nil")
        internalAssert(typeof(p12) == "table" or p12 == nil, "Expected arg #2 to be of type table or nil")
    end

    local v18 = statefulComponentInstance[InternalData]
    local componentClass = v18.componentClass
    local props = statefulComponentInstance.props

    if p11 ~= nil then
        props = p11.props

        if componentClass.defaultProps ~= nil then
            props = assign({}, componentClass.defaultProps, props)
        end

        statefulComponentInstance:__validateProps(props)
    end

    local n1 = 0

    repeat
        local pendingState

        if v18.pendingState ~= nil then
            pendingState = v18.pendingState
            v18.pendingState = nil
        end

        local pendingState2

        if p12 ~= nil or props ~= statefulComponentInstance.props then
            pendingState2 = if pendingState == nil then p12 or statefulComponentInstance.state else assign(pendingState, p12)

            local derivedState = statefulComponentInstance:__getDerivedState(props, pendingState2)

            if derivedState ~= nil then
                pendingState2 = assign({}, pendingState2, derivedState)
            end

            p12 = nil
        else
            pendingState2 = pendingState
        end

        if not statefulComponentInstance:__resolveUpdate(props, pendingState2) then
            return false
        end

        n1 += 1

        if n1 > 100 then
            error(
                ("The component %q has reached the setState update recursion limit.\nWhen using `setState` in `didUpdate`, make sure that it won't repeat infinitely!"):format((tostring(v18.componentClass))),
                3
            )
        end
    until v18.pendingState == nil

    return true
end

function Component.__resolveUpdate(statefulComponentInstance, statefulComponentInstanceProps, statefulComponentInstanceState)
    if v1.internalTypeChecks then
        internalAssert(
            Type.of(statefulComponentInstance) == Type.StatefulComponentInstance,
            "Invalid use of `__resolveUpdate`"
        )
    end

    local v19 = statefulComponentInstance[InternalData]
    local virtualNode = v19.virtualNode
    local reconciler = v19.reconciler
    local props = statefulComponentInstance.props
    local state = statefulComponentInstance.state

    if statefulComponentInstanceProps == nil then
        statefulComponentInstanceProps = props
    end

    if statefulComponentInstanceState == nil then
        statefulComponentInstanceState = state
    end

    if statefulComponentInstance.shouldUpdate ~= nil then
        v19.lifecyclePhase = ComponentLifecyclePhase.ShouldUpdate

        if not statefulComponentInstance:shouldUpdate(statefulComponentInstanceProps, statefulComponentInstanceState) then
            v19.lifecyclePhase = ComponentLifecyclePhase.Idle

            return false
        end
    end

    if statefulComponentInstance.willUpdate ~= nil then
        v19.lifecyclePhase = ComponentLifecyclePhase.WillUpdate
        statefulComponentInstance:willUpdate(statefulComponentInstanceProps, statefulComponentInstanceState)
    end

    v19.lifecyclePhase = ComponentLifecyclePhase.Render
    statefulComponentInstance.props = statefulComponentInstanceProps
    statefulComponentInstance.state = statefulComponentInstanceState

    local v20 = virtualNode.instance:render()

    v19.lifecyclePhase = ComponentLifecyclePhase.ReconcileChildren
    reconciler.updateVirtualNodeWithRenderResult(virtualNode, virtualNode.hostParent, v20)

    if statefulComponentInstance.didUpdate ~= nil then
        v19.lifecyclePhase = ComponentLifecyclePhase.DidUpdate
        statefulComponentInstance:didUpdate(props, state)
    end

    v19.lifecyclePhase = ComponentLifecyclePhase.Idle

    return true
end

return Component
