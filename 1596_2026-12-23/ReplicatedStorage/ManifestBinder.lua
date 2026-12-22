local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local promiseBoundClass = require(script.promiseBoundClass)
local parsePath = require(script.parsePath)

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

local ManifestBinder = {}

ManifestBinder.__index = ManifestBinder

function ManifestBinder.new(p2, p3, p4)
    local self = {}

    setmetatable(self, ManifestBinder)
    self._tagName = p2 or error("Bad argument 'tagName', expected string")
    self._manifest = p3 or error("Bad argument `manifest`, expected table")
    self._constructor = p4 or error("Bad argument `constructor`, expected table or function")
    self._connections = {}
    self._rootInstToClass = {}
    self._rootInstToRootNode = {}
    self._rootInstToManifest = {}
    self._pendingRootInstSet = {}
    self._listeners = {}

    local n2 = 1

    for _ in pairs(p3) do
        n2 += 1
    end

    self._manifestSizeTarget = n2
    task.delay(5, function()
        if not self._loaded then
            warn(("ManifestBinder %q is not loaded. Call :Start() on it!"):format(self._tagName))
        end
    end)

    return self
end

function ManifestBinder.Start(self)
    if self._loaded then
        warn("ManifestBinder already loaded.")
    else
        self._loaded = true

        for _, value in ipairs(CollectionService:GetTagged(self._tagName)) do
            task.spawn(self._bindRoot, self, value)
        end

        table.insert(
            self._connections,
            CollectionService:GetInstanceAddedSignal(self._tagName):Connect(function(instance)
                self:_bindRoot(instance)
            end)
        )
        table.insert(
            self._connections,
            CollectionService:GetInstanceRemovedSignal(self._tagName):Connect(function(instance)
                self:_unbindRoot(instance)
            end)
        )
    end
end

function ManifestBinder._stopBoundFn(self, instance)
    local class = self._rootInstToClass[instance]

    if class then
        if self._classRemovingSignal then
            self._classRemovingSignal:Fire(class, instance)
        end

        local listener = self._listeners[instance]

        if listener then
            for key, _ in pairs(listener) do
                task.spawn(key, nil)
            end
        end

        if class.Destroy then
            class:Destroy()
        else
            warn(("[ManifestBinder._remove] - Class %q no longer has destroy, something destroyed it!"):format((tostring(self._tagName))))
        end

        self._rootInstToClass[instance] = nil
    end
end

function ManifestBinder._startBoundFn(self, instance, manifest)
    self:_stopBoundFn(instance)

    if self._pendingRootInstSet[instance] == true then
        warn("[ManifestBinder._startBoundFn] - Re-entered add. Still loading, probably caused by error in constructor.")

        return
    end

    self._pendingRootInstSet[instance] = true

    local class

    if typeof(self._constructor) == "function" then
        class = self._constructor(instance, manifest)
    elseif self._constructor.new then
        class = self._constructor.new(instance, manifest)
    else
        error("Invalid constructor, expected table or function")
    end

    if self._pendingRootInstSet[instance] ~= true then
        local FullName = instance:GetFullName()
        local v1 = type(self._constructor) == "table" and self._constructor.ClassName or self._constructor

        warn(("[ManifestBinder._startBoundFn] - Failed to load instance %q of %q, removed while loading!"):format(FullName, (tostring(v1))))

        return
    end

    self._pendingRootInstSet[instance] = nil

    if typeof(class) ~= "table" or typeof(class.Destroy) ~= "function" then
        warn(("[ManifestBinder._startBoundFn] - Bad class constructed for tag %q"):format(self._tagName))
    else
        self._rootInstToClass[instance] = class

        local listener = self._listeners[instance]

        if listener then
            for key, _ in pairs(listener) do
                task.spawn(key, class)
            end
        end

        if self._classAddedSignal then
            self._classAddedSignal:Fire(class, instance)
        end
    end
end

function ManifestBinder._bindRoot(self, instance)
    assert(self._rootInstToManifest[instance] == nil)

    local manifest = {}

    self._rootInstToManifest[instance] = manifest
    debug.profilebegin("initializeBoundTree")

    local node = {}

    node.alias = "root"
    node.instance = instance

    if next(self._manifest) then
        node.children = {}
        node.connections = {}
    end

    self._rootInstToRootNode[instance] = node

    for alias, value in pairs(self._manifest) do
        local v2 = parsePath(value)
        local current = node

        for i, v3 in ipairs(v2) do
            local isLast = i == #v2
            local child = current.children[v3] or {}

            if isLast then
                if child.alias ~= nil then
                    error("Multiple aliases assigned to one instance")
                end

                child.alias = alias
            else
                child.children = child.children or {}
                child.connections = child.connections or {}
            end

            current.children[v3] = child
            current = child
        end
    end

    debug.profileend()

    local function processNode(node)
        local parent = assert(node.instance)
        local children = node.children
        local alias = node.alias
        local v4 = not children

        if alias then
            manifest[alias] = parent
        end

        if not v4 then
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

        if v4 then
            local _manifestSizeTarget = self._manifestSizeTarget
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

    processNode(node)
end

function ManifestBinder._unbindRoot(self, instance)
    self:_stopBoundFn(instance)

    local rootNode = self._rootInstToRootNode[instance]

    if rootNode then
        unbindNodeDescend(rootNode, (assert(self._rootInstToManifest[instance])))
        self._rootInstToRootNode[instance] = nil
    end

    self._rootInstToManifest[instance] = nil
end

function ManifestBinder.GetAllSet(self)
    return self._rootInstToClass
end

function ManifestBinder.GetAll(self)
    local all = {}

    for _, class in pairs(self._rootInstToClass) do
        all[#all + 1] = class
    end

    return all
end

function ManifestBinder.GetTag(self)
    return self._tagName
end

function ManifestBinder.Get(self, p14)
    return self._rootInstToClass[p14]
end

function ManifestBinder.Promise(p15, p16)
    return promiseBoundClass(p15, p16)
end

function ManifestBinder.ObserveInstance(self, instance, p18)
    self._listeners[instance] = self._listeners[instance] or {}
    self._listeners[instance][p18] = true

    return function()
        if not self._listeners[instance] then
            return
        end

        self._listeners[instance][p18] = nil

        if not next(self._listeners[instance]) then
            self._listeners[instance] = nil
        end
    end
end

function ManifestBinder.GetClassAddedSignal(self)
    if self._classAddedSignal then
        return self._classAddedSignal
    end

    self._classAddedSignal = Signal.new()
    table.insert(self._connections, self._classAddedSignal)

    return self._classAddedSignal
end

function ManifestBinder.GetClassRemovingSignal(self)
    if self._classRemovingSignal then
        return self._classRemovingSignal
    end

    self._classRemovingSignal = Signal.new()
    table.insert(self._connections, self._classRemovingSignal)

    return self._classRemovingSignal
end

function ManifestBinder.Destroy(self)
    debug.profilebegin("ManifestBinder:Destroy")

    local instance = next(self._rootInstToClass)

    while instance ~= nil do
        self:_stopBoundFn(instance)
        assert(self._rootInstToClass[instance] == nil, "Failed to remove")
        instance = next(self._rootInstToClass)
    end

    local _rootInstToClass = self._rootInstToClass

    table.clear(_rootInstToClass)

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

return ManifestBinder
