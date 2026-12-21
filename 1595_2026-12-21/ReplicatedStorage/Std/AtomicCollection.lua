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

local function unbindNodeDescend(node, p2)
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

    if p2 and node.alias then
        p2[node.alias] = nil
    end

    local children = node.children

    if children then
        for _, child in pairs(children) do
            unbindNodeDescend(child, p2)
        end
    end
end

local function bindRoot(instance, paths, callback)
    local n2 = 1

    for _ in pairs(paths) do
        n2 += 1
    end

    local t1 = {}
    local v1

    local function stopBoundFn()
        local v2 = v1

        if v2 then
            v1 = nil

            if typeof(v2) == "function" then
                v2()
            elseif typeof(task) == "RBXScriptConnection" then
                v2:Disconnect()
            elseif v2.Destroy then
                v2:Destroy()
            else
                warn("Unknown dtor return value")
            end
        end
    end

    local function startBoundFn()
        stopBoundFn()

        local v3 = callback(t1)

        if v3 then
            v1 = v3
        end
    end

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
        local v4 = not children

        if alias then
            t1[alias] = parent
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

            local function processDeleteChild(instance)
                local Name = instance.Name
                local node = children[Name]

                if not node or node.instance ~= instance then
                    return
                end

                stopBoundFn()
                unbindNodeDescend(node, t1)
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

        if v4 then
            local v5 = t1
            local v6 = n2
            local n3 = 0

            for _ in pairs(v5) do
                n3 += 1
            end

            assert(n3 <= v6, n3)

            if n3 == v6 then
                stopBoundFn()

                local v7 = callback(t1)

                if v7 then
                    v1 = v7
                end
            end
        end
    end

    debug.profilebegin("resolveBoundTree")
    processNode(node)
    debug.profileend()

    return function()
        stopBoundFn()

        if node then
            unbindNodeDescend(node, t1)
            node = nil
        end

        t1 = nil
    end
end

return bindRoot
