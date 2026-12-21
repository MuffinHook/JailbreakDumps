local CollectionService = game:GetService("CollectionService")

local function parsePath(path)
    local parts = string.split(path, "/")

    for i = #parts, 1, -1 do
        if parts[i] == "" then
            table.remove(parts, i)
        end
    end

    return parts
end

local function isManifestResolved(manifest, p1)
    local n1 = 0

    for _ in pairs(manifest) do
        n1 += 1
    end

    assert(n1 <= p1, n1)

    return n1 == p1
end

local function unbindNodeDescend(node, manifest)
    if node.instance == nil then
        return
    end

    node.instance = nil

    local connections = node.connections

    if connections then
        for _, connection in ipairs(connections) do
            connection:Disconnect()
        end

        table.clear(connections)
    end

    if manifest and node.alias then
        manifest[node.alias] = nil
    end

    local children = node.children

    if children then
        for _, child in pairs(children) do
            unbindNodeDescend(child, manifest)
        end
    end
end

local AtomicBinding = {}

AtomicBinding.__index = AtomicBinding

function AtomicBinding.new(tag, paths, callback)
    debug.profilebegin("AtomicBinding.new")

    local connections = {}
    local dtorMap = {}
    local rootInstToRootNode = {}
    local rootInstToManifest = {}
    local n2 = 1

    for _ in pairs(paths) do
        n2 += 1
    end

    local function stopBoundFn(p2)
        local dtor = dtorMap[p2]

        if dtor then
            dtor:Destroy()
            dtorMap[p2] = nil
        end
    end

    local function startBoundFn(p3, p4)
        local dtor = dtorMap[p3]

        if dtor then
            dtor:Destroy()
            dtorMap[p3] = nil
        end

        local dtor2 = callback(p4)

        if dtor2 then
            dtorMap[p3] = dtor2
        end
    end

    local function bindRoot(instance)
        assert(rootInstToManifest[instance] == nil)

        local manifest = {}

        rootInstToManifest[instance] = manifest
        debug.profilebegin("initializeBoundTree")

        local node = {}

        node.alias = "root"
        node.instance = instance

        if next(paths) then
            node.children = {}
            node.connections = {}
        end

        for alias, path in pairs(paths) do
            local parts = parsePath(path)
            local current = node

            for i, part in ipairs(parts) do
                local isLast = i == #parts
                local child = current.children[part] or {}

                if isLast then
                    if child.alias ~= nil then
                        error("Multiple aliases assigned to one instance")
                    end

                    child.alias = alias
                else
                    child.children = child.children or {}
                    child.connections = child.connections or {}
                end

                current.children[part] = child
                current = child
            end
        end

        debug.profileend()

        local function processNode(node)
            local parent = assert(node.instance)
            local children = node.children
            local alias = node.alias
            local v1 = not children

            if alias then
                manifest[alias] = parent
            end

            if not v1 then
                local function processAddChild(instance)
                    local child = children[instance.Name]

                    if not child or child.instance ~= nil then
                        return
                    end

                    child.instance = instance
                    processNode(child)
                end

                local function processDeleteChild(instance2)
                    local Name = instance2.Name
                    local node = children[Name]

                    if not node or node.instance ~= instance2 then
                        return
                    end

                    local dtor = dtorMap[instance]

                    if dtor then
                        dtor:Destroy()
                        dtorMap[instance] = nil
                    end

                    unbindNodeDescend(node, manifest)
                    assert(node.instance == nil)

                    local child = parent:FindFirstChild(Name)

                    if child then
                        local child2 = children[child.Name]

                        if child2 then
                            if child2.instance ~= nil then
                                return
                            end

                            child2.instance = child
                            processNode(child2)
                        end
                    end
                end

                for _, child in ipairs(parent:GetChildren()) do
                    local child2 = children[child.Name]

                    if child2 and child2.instance == nil then
                        child2.instance = child
                        processNode(child2)
                    end
                end

                table.insert(node.connections, parent.ChildAdded:Connect(processAddChild))
                table.insert(node.connections, parent.ChildRemoved:Connect(processDeleteChild))
            end

            if v1 then
                local v2 = n2
                local n3 = 0

                for _ in pairs(manifest) do
                    n3 += 1
                end

                assert(n3 <= v2, n3)

                if n3 == v2 then
                    local dtor = dtorMap[instance]

                    if dtor then
                        dtor:Destroy()
                        dtorMap[instance] = nil
                    end

                    local dtor2 = callback(manifest)

                    if dtor2 then
                        dtorMap[instance] = dtor2
                    end
                end
            end
        end

        debug.profilebegin("resolveBoundTree")
        processNode(node)
        debug.profileend()
    end

    local function unbindRoot(root)
        local dtor = dtorMap[root]

        if dtor then
            dtor:Destroy()
            dtorMap[root] = nil
        end

        local node = rootInstToRootNode[root]

        if node then
            unbindNodeDescend(node, (assert(rootInstToManifest[root])))
            rootInstToRootNode[root] = nil
        end

        rootInstToManifest[root] = nil
    end

    for _, value in ipairs(CollectionService:GetTagged(tag)) do
        task.spawn(bindRoot, value)
    end

    table.insert(connections, CollectionService:GetInstanceAddedSignal(tag):Connect(bindRoot))
    table.insert(connections, CollectionService:GetInstanceRemovedSignal(tag):Connect(unbindRoot))

    return (setmetatable({
        _dtorMap = dtorMap,
        _connections = connections,
        _rootInstToRootNode = rootInstToRootNode,
        _rootInstToManifest = rootInstToManifest
    }, AtomicBinding))
end

function AtomicBinding.Destroy(self)
    debug.profilebegin("AtomicBinding:Destroy")

    for _, dtor in pairs(self._dtorMap) do
        dtor:Destroy()
    end

    local _dtorMap = self._dtorMap

    table.clear(_dtorMap)

    for _, connection in ipairs(self._connections) do
        connection:Disconnect()
    end

    local _connections = self._connections

    table.clear(_connections)

    local _rootInstToManifest = self._rootInstToManifest

    for key, rootNode in pairs(self._rootInstToRootNode) do
        unbindNodeDescend(rootNode, (assert(_rootInstToManifest[key])))
    end

    local _rootInstToManifest2 = self._rootInstToManifest

    table.clear(_rootInstToManifest2)

    local _rootInstToRootNode = self._rootInstToRootNode

    table.clear(_rootInstToRootNode)
    debug.profileend()
end

return AtomicBinding
