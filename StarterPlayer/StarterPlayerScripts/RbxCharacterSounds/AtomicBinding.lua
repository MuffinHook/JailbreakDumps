local function parsePath(path)
    local parts = string.split(path, "/")

    for i = #parts, 1, -1 do
        if parts[i] == "" then
            table.remove(parts, i)
        end
    end

    return parts
end

local function isManifestResolved(manifest, p2)
    local n1 = 0

    for _ in pairs(manifest) do
        n1 += 1
    end

    assert(n1 <= p2, n1)

    return n1 == p2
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

function AtomicBinding.new(paths, boundFn)
    local dtorMap = {}
    local connections = {}
    local rootInstToRootNode = {}
    local rootInstToManifest = {}
    local parsedManifest = {}
    local n2 = 1

    for key, path in pairs(paths) do
        parsedManifest[key] = parsePath(path)
        n2 += 1
    end

    return (setmetatable({
        _boundFn = boundFn,
        _parsedManifest = parsedManifest,
        _manifestSizeTarget = n2,
        _dtorMap = dtorMap,
        _connections = connections,
        _rootInstToRootNode = rootInstToRootNode,
        _rootInstToManifest = rootInstToManifest
    }, AtomicBinding))
end

function AtomicBinding._startBoundFn(self, instance, manifest)
    local _boundFn = self._boundFn
    local _dtorMap = self._dtorMap
    local dtor = _dtorMap[instance]

    if dtor then
        dtor()
        _dtorMap[instance] = nil
    end

    local dtor2 = _boundFn(manifest)

    if dtor2 then
        _dtorMap[instance] = dtor2
    end
end

function AtomicBinding._stopBoundFn(self, p5)
    local _dtorMap = self._dtorMap
    local dtor = _dtorMap[p5]

    if dtor then
        dtor()
        _dtorMap[p5] = nil
    end
end

function AtomicBinding.bindRoot(self, instance)
    debug.profilebegin("AtomicBinding:BindRoot")

    local _parsedManifest = self._parsedManifest
    local _rootInstToRootNode = self._rootInstToRootNode
    local _rootInstToManifest = self._rootInstToManifest
    local _manifestSizeTarget = self._manifestSizeTarget

    assert(_rootInstToManifest[instance] == nil)

    local manifest = {}

    _rootInstToManifest[instance] = manifest
    debug.profilebegin("BuildTree")

    local node = {}

    node.alias = "root"
    node.instance = instance

    if next(_parsedManifest) then
        node.children = {}
        node.connections = {}
    end

    _rootInstToRootNode[instance] = node

    for alias, value in pairs(_parsedManifest) do
        local current = node

        for i, v1 in ipairs(value) do
            local isLast = i == #value
            local child = current.children[v1] or {}

            if isLast then
                if child.alias ~= nil then
                    error("Multiple aliases assigned to one instance")
                end

                child.alias = alias
            else
                child.children = child.children or {}
                child.connections = child.connections or {}
            end

            current.children[v1] = child
            current = child
        end
    end

    debug.profileend()

    local function processNode(node)
        local parent = assert(node.instance)
        local children = node.children
        local alias = node.alias
        local v2 = not children

        if alias then
            manifest[alias] = parent
        end

        if not v2 then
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
                local child = children[Name]

                if not child or child.instance ~= instance2 then
                    return
                end

                self:_stopBoundFn(instance)
                unbindNodeDescend(child, manifest)
                assert(child.instance == nil)

                local child2 = parent:FindFirstChild(Name)

                if child2 then
                    local node = children[child2.Name]

                    if node then
                        if node.instance ~= nil then
                            return
                        end

                        node.instance = child2
                        processNode(node)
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

        if v2 then
            local n3 = 0

            for _ in pairs(manifest) do
                n3 += 1
            end

            assert(n3 <= _manifestSizeTarget, n3)

            if n3 == _manifestSizeTarget then
                self:_startBoundFn(instance, manifest)
            end
        end
    end

    debug.profilebegin("ResolveTree")
    processNode(node)
    debug.profileend()
    debug.profileend()
end

function AtomicBinding.unbindRoot(self, root)
    local _rootInstToRootNode = self._rootInstToRootNode
    local _rootInstToManifest = self._rootInstToManifest

    self:_stopBoundFn(root)

    local rootNode = _rootInstToRootNode[root]

    if rootNode then
        unbindNodeDescend(rootNode, (assert(_rootInstToManifest[root])))
        _rootInstToRootNode[root] = nil
    end

    _rootInstToManifest[root] = nil
end

function AtomicBinding.destroy(self)
    debug.profilebegin("AtomicBinding:destroy")

    for _, dtor in pairs(self._dtorMap) do
        dtor:destroy()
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
