local DirectedGraph = {}

DirectedGraph.__index = DirectedGraph

function DirectedGraph.new()
    local self = {}

    setmetatable(self, DirectedGraph)
    self.MapNodeNode = {}
    self.ListNode = {}

    return self
end

function DirectedGraph.GetNeighbors(self, node)
    assert(self.MapNodeNode[node] ~= nil)

    local neighbors = {}

    for key in pairs(self.MapNodeNode[node]) do
        table.insert(neighbors, key)
    end

    return neighbors
end

function DirectedGraph.GetUndirectedNeighbors(self, node)
    assert(self.MapNodeNode[node] ~= nil)

    local undirectedNeighbors = {}

    for key in pairs(self.MapNodeNode[node]) do
        table.insert(undirectedNeighbors, key)
    end

    for key, value in pairs(self.MapNodeNode) do
        if value[node] then
            table.insert(undirectedNeighbors, key)
        end
    end

    return undirectedNeighbors
end

function DirectedGraph.AddNode(self, node)
    if self.MapNodeNode[node] ~= nil then
        return
    end

    self.MapNodeNode[node] = {}
    table.insert(self.ListNode, node)
end

function DirectedGraph.AddEdge(self, node, key)
    if self.MapNodeNode[node] == nil then
        self:AddNode(node)
    end

    if self.MapNodeNode[key] == nil then
        self:AddNode(key)
    end

    if self.MapNodeNode[node][key] ~= nil then
        error(("Edge already exists from `%s` to `%s`"):format(node, key))
    end

    self.MapNodeNode[node][key] = true
end

function DirectedGraph.HasEdge(self, node, p6)
    return self.MapNodeNode[node] ~= nil and self.MapNodeNode[node][p6] == true
end

function DirectedGraph.Inverse(self)
    local v1 = getmetatable(self).new()

    for _, node in ipairs(self.ListNode) do
        v1:AddNode(node)
    end

    for key, value in pairs(self.MapNodeNode) do
        for node in pairs(value) do
            v1:AddEdge(node, key)
        end
    end

    return v1
end

return DirectedGraph
