local Type = require(script.Parent.Type)
local ElementKind = require(script.Parent.ElementKind)
local ElementUtils = require(script.Parent.ElementUtils)
local Children = require(script.Parent.PropMarkers.Children)
local Symbol = require(script.Parent.Symbol)
local internalAssert = require(script.Parent.internalAssert)
local v1 = require(script.Parent.GlobalConfig).get()
local InternalData = Symbol.named("InternalData")

local function createReconciler(p1)
    local reconciler, mountVirtualNode, updateVirtualNode, unmountVirtualNode

    local function replaceVirtualNode(p2, p3)
        local hostParent = p2.hostParent
        local hostKey = p2.hostKey
        local depth = p2.depth
        local parent = p2.parent
        local originalContext = p2.originalContext or p2.context
        local parentLegacyContext = p2.parentLegacyContext

        if not p2.wasUnmounted then
            unmountVirtualNode(p2)
        end

        local virtualNode = mountVirtualNode(p3, hostParent, hostKey, originalContext, parentLegacyContext)

        if virtualNode ~= nil then
            virtualNode.depth = depth
            virtualNode.parent = parent
        end

        return virtualNode
    end

    local function updateChildren(parent, hostParent, elements)
        if v1.internalTypeChecks then
            internalAssert(Type.of(parent) == Type.VirtualNode, "Expected arg #1 to be of type VirtualNode")
        end

        parent.updateChildrenCount += 1

        local updateChildrenCount = parent.updateChildrenCount
        local seen = {}

        for key, child in pairs(parent.children) do
            local virtualNode = updateVirtualNode(child, (ElementUtils.getElementByKey(elements, key)))

            if parent.updateChildrenCount ~= updateChildrenCount then
                if virtualNode and virtualNode ~= parent.children[key] then
                    unmountVirtualNode(virtualNode)
                end

                return
            end

            if virtualNode ~= nil then
                parent.children[key] = virtualNode
            else
                seen[key] = true
            end
        end

        for key in pairs(seen) do
            parent.children[key] = nil
        end

        for v2, v3 in ElementUtils.iterateElements(elements) do
            local hostKey = v2

            if v2 == ElementUtils.UseParentKey then
                hostKey = parent.hostKey
            end

            if parent.children[v2] == nil then
                local virtualNode = mountVirtualNode(v3, hostParent, hostKey, parent.context, parent.legacyContext)

                if parent.updateChildrenCount ~= updateChildrenCount then
                    if virtualNode then
                        unmountVirtualNode(virtualNode)
                    end

                    return
                end

                if virtualNode ~= nil then
                    virtualNode.depth = parent.depth + 1
                    virtualNode.parent = parent
                    parent.children[v2] = virtualNode
                end
            end
        end
    end

    local function updateVirtualNodeWithChildren(parent, hostParent, elements)
        updateChildren(parent, hostParent, elements)
    end

    local function updateVirtualNodeWithRenderResult(parent, hostParent, elements)
        if Type.of(elements) == Type.Element or elements == nil or typeof(elements) == "boolean" then
            updateChildren(parent, hostParent, elements)
        else
            error(
                ("%s\n%s"):format(
                    "Component returned invalid children:",
                    parent.currentElement.source or "<enable element tracebacks>"
                ),
                0
            )
        end
    end

    function unmountVirtualNode(virtualNode)
        if v1.internalTypeChecks then
            internalAssert(Type.of(virtualNode) == Type.VirtualNode, "Expected arg #1 to be of type VirtualNode")
        end

        virtualNode.wasUnmounted = true

        local v4 = ElementKind.of(virtualNode.currentElement)

        if v4 == ElementKind.Host then
            p1.unmountHostNode(reconciler, virtualNode)
        elseif v4 == ElementKind.Function then
            for _, child in pairs(virtualNode.children) do
                unmountVirtualNode(child)
            end
        elseif v4 == ElementKind.Stateful then
            virtualNode.instance:__unmount()
        elseif v4 == ElementKind.Portal then
            for _, child in pairs(virtualNode.children) do
                unmountVirtualNode(child)
            end
        elseif v4 == ElementKind.Fragment then
            for _, child in pairs(virtualNode.children) do
                unmountVirtualNode(child)
            end
        else
            error(("Unknown ElementKind %q"):format((tostring(v4))), 2)
        end
    end

    local function updateFunctionVirtualNode(parent, p4)
        local elements = p4.component(p4.props)

        updateVirtualNodeWithRenderResult(parent, parent.hostParent, elements)

        return parent
    end

    local function updatePortalVirtualNode(p5, p6)
        local target = p5.currentElement.props.target
        local target2 = p6.props.target

        assert(p1.isHostObject(target2), "Expected target to be host object")

        if target2 ~= target then
            local hostParent = p5.hostParent
            local hostKey = p5.hostKey
            local depth = p5.depth
            local parent = p5.parent
            local originalContext = p5.originalContext or p5.context
            local parentLegacyContext = p5.parentLegacyContext

            if not p5.wasUnmounted then
                unmountVirtualNode(p5)
            end

            local virtualNode = mountVirtualNode(p6, hostParent, hostKey, originalContext, parentLegacyContext)

            if virtualNode ~= nil then
                virtualNode.depth = depth
                virtualNode.parent = parent
            end

            return virtualNode
        end

        local prop = p6.props[Children]

        updateChildren(p5, target2, prop)

        return p5
    end

    local function updateFragmentVirtualNode(parent, p7)
        local hostParent = parent.hostParent
        local elements = p7.elements

        updateChildren(parent, hostParent, elements)

        return parent
    end

    function updateVirtualNode(virtualNode, currentElement, p8: table?)
        if v1.internalTypeChecks then
            internalAssert(Type.of(virtualNode) == Type.VirtualNode, "Expected arg #1 to be of type VirtualNode")
        end

        if v1.typeChecks then
            assert(
                Type.of(currentElement) == Type.Element or typeof(currentElement) == "boolean" or currentElement == nil,
                "Expected arg #2 to be of type Element, boolean, or nil"
            )
        end

        if virtualNode.currentElement == currentElement and p8 == nil then
            return virtualNode
        end

        if typeof(currentElement) == "boolean" or currentElement == nil then
            unmountVirtualNode(virtualNode)

            return nil
        end

        if virtualNode.currentElement.component ~= currentElement.component then
            local hostParent = virtualNode.hostParent
            local hostKey = virtualNode.hostKey
            local depth = virtualNode.depth
            local parent = virtualNode.parent
            local originalContext = virtualNode.originalContext or virtualNode.context
            local parentLegacyContext = virtualNode.parentLegacyContext

            if not virtualNode.wasUnmounted then
                unmountVirtualNode(virtualNode)
            end

            local virtualNode = mountVirtualNode(
                currentElement,
                hostParent,
                hostKey,
                originalContext,
                parentLegacyContext
            )

            if virtualNode ~= nil then
                virtualNode.depth = depth
                virtualNode.parent = parent
            end

            return virtualNode
        end

        local v5 = ElementKind.of(currentElement)
        local v6 = true

        if v5 == ElementKind.Host then
            virtualNode = p1.updateHostNode(reconciler, virtualNode, currentElement)
        elseif v5 == ElementKind.Function then
            local elements = currentElement.component(currentElement.props)

            updateVirtualNodeWithRenderResult(virtualNode, virtualNode.hostParent, elements)
        elseif v5 == ElementKind.Stateful then
            v6 = virtualNode.instance:__update(currentElement, p8)
        elseif v5 == ElementKind.Portal then
            local v7 = virtualNode
            local target = v7.currentElement.props.target
            local target2 = currentElement.props.target

            assert(p1.isHostObject(target2), "Expected target to be host object")

            if target2 ~= target then
                local hostParent = v7.hostParent
                local hostKey = v7.hostKey
                local depth = v7.depth
                local parent = v7.parent
                local originalContext = v7.originalContext or v7.context
                local parentLegacyContext = v7.parentLegacyContext

                if not v7.wasUnmounted then
                    unmountVirtualNode(v7)
                end

                virtualNode = mountVirtualNode(
                    currentElement,
                    hostParent,
                    hostKey,
                    originalContext,
                    parentLegacyContext
                )

                if virtualNode ~= nil then
                    virtualNode.depth = depth
                    virtualNode.parent = parent
                end
            else
                local prop = currentElement.props[Children]

                updateChildren(v7, target2, prop)
                virtualNode = v7
            end
        elseif v5 == ElementKind.Fragment then
            local hostParent = virtualNode.hostParent
            local elements = currentElement.elements

            updateChildren(virtualNode, hostParent, elements)
        else
            error(("Unknown ElementKind %q"):format((tostring(v5))), 2)
        end

        if not v6 then
            return virtualNode
        end

        virtualNode.currentElement = currentElement

        return virtualNode
    end

    local function createVirtualNode(currentElement, hostParent, hostKey, p9, p10)
        if v1.internalTypeChecks then
            internalAssert(p1.isHostObject(hostParent) or hostParent == nil, "Expected arg #2 to be a host object")
            internalAssert(typeof(p9) == "table" or p9 == nil, "Expected arg #4 to be of type table or nil")
            internalAssert(typeof(p10) == "table" or p10 == nil, "Expected arg #5 to be of type table or nil")
        end

        if v1.typeChecks then
            assert(hostKey ~= nil, "Expected arg #3 to be non-nil")
            assert(
                Type.of(currentElement) == Type.Element or typeof(currentElement) == "boolean",
                "Expected arg #1 to be of type Element or boolean"
            )
        end

        local virtualNode = {
            [Type] = Type.VirtualNode,
            currentElement = currentElement,
            depth = 1,
            parent = nil,
            children = {},
            hostParent = hostParent,
            hostKey = hostKey,
            updateChildrenCount = 0,
            wasUnmounted = false,
            legacyContext = p10,
            parentLegacyContext = p10
        }

        virtualNode.context = p9 or {}
        virtualNode.originalContext = nil

        return virtualNode
    end

    local function mountFunctionVirtualNode(functionVirtualNode)
        local currentElement = functionVirtualNode.currentElement
        local elements = currentElement.component(currentElement.props)

        updateVirtualNodeWithRenderResult(functionVirtualNode, functionVirtualNode.hostParent, elements)
    end

    local function mountPortalVirtualNode(parent)
        local currentElement = parent.currentElement
        local target = currentElement.props.target
        local prop = currentElement.props[Children]

        assert(p1.isHostObject(target), "Expected target to be host object")
        updateChildren(parent, target, prop)
    end

    local function mountFragmentVirtualNode(parent)
        local elements = parent.currentElement.elements
        local hostParent = parent.hostParent

        updateChildren(parent, hostParent, elements)
    end

    function mountVirtualNode(p11, hostParent, hostKey, p12, p13)
        if v1.internalTypeChecks then
            internalAssert(p1.isHostObject(hostParent) or hostParent == nil, "Expected arg #2 to be a host object")
            internalAssert(typeof(p13) == "table" or p13 == nil, "Expected arg #5 to be of type table or nil")
        end

        if v1.typeChecks then
            assert(hostKey ~= nil, "Expected arg #3 to be non-nil")
            assert(
                Type.of(p11) == Type.Element or typeof(p11) == "boolean",
                "Expected arg #1 to be of type Element or boolean"
            )
        end

        if typeof(p11) == "boolean" then
            return nil
        end

        local v8 = ElementKind.of(p11)
        local virtualNode = createVirtualNode(p11, hostParent, hostKey, p12, p13)

        if v8 == ElementKind.Host then
            p1.mountHostNode(reconciler, virtualNode)

            return virtualNode
        end

        if v8 == ElementKind.Function then
            local currentElement = virtualNode.currentElement
            local elements = currentElement.component(currentElement.props)

            updateVirtualNodeWithRenderResult(virtualNode, virtualNode.hostParent, elements)

            return virtualNode
        end

        if v8 == ElementKind.Stateful then
            p11.component:__mount(reconciler, virtualNode)

            return virtualNode
        end

        if v8 == ElementKind.Portal then
            local currentElement = virtualNode.currentElement
            local target = currentElement.props.target
            local prop = currentElement.props[Children]

            assert(p1.isHostObject(target), "Expected target to be host object")
            updateChildren(virtualNode, target, prop)

            return virtualNode
        end

        if v8 == ElementKind.Fragment then
            local elements = virtualNode.currentElement.elements
            local hostParent = virtualNode.hostParent

            updateChildren(virtualNode, hostParent, elements)
        else
            error(("Unknown ElementKind %q"):format((tostring(v8))), 2)
        end

        return virtualNode
    end

    reconciler = {
        mountVirtualTree = function(element, hostParent, hostKey)
            if v1.typeChecks then
                assert(Type.of(element) == Type.Element, "Expected arg #1 to be of type Element")
                assert(p1.isHostObject(hostParent) or hostParent == nil, "Expected arg #2 to be a host object")
            end

            if hostKey == nil then
                hostKey = "RoactTree"
            end

            local virtualTree = {
                [Type] = Type.VirtualTree,
                [InternalData] = {
                    rootNode = nil,
                    mounted = true
                }
            }

            virtualTree[InternalData].rootNode = mountVirtualNode(element, hostParent, hostKey)

            return virtualTree
        end,
        unmountVirtualTree = function(virtualTree)
            local v9 = virtualTree[InternalData]

            if v1.typeChecks then
                assert(Type.of(virtualTree) == Type.VirtualTree, "Expected arg #1 to be a Roact handle")
                assert(v9.mounted, "Cannot unmounted a Roact tree that has already been unmounted")
            end

            v9.mounted = false

            if v9.rootNode ~= nil then
                unmountVirtualNode(v9.rootNode)
            end
        end,
        updateVirtualTree = function(virtualTree, element)
            local v10 = virtualTree[InternalData]

            if v1.typeChecks then
                assert(Type.of(virtualTree) == Type.VirtualTree, "Expected arg #1 to be a Roact handle")
                assert(Type.of(element) == Type.Element, "Expected arg #2 to be a Roact Element")
            end

            v10.rootNode = updateVirtualNode(v10.rootNode, element)

            return virtualTree
        end,
        createVirtualNode = createVirtualNode,
        mountVirtualNode = mountVirtualNode,
        unmountVirtualNode = unmountVirtualNode,
        updateVirtualNode = updateVirtualNode,
        updateVirtualNodeWithChildren = updateVirtualNodeWithChildren,
        updateVirtualNodeWithRenderResult = updateVirtualNodeWithRenderResult
    }

    return reconciler
end

return createReconciler
