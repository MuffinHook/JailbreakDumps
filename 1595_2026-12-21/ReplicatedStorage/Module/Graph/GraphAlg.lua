local GraphAlg = {}

function GraphAlg.dfs(p1, node, condition, getUndirectedNeighbors)
    assert(p1 ~= nil, "missing Graph G")
    assert(node ~= nil, "missing start vertex v")
    assert(typeof(condition) == "nil" or typeof(condition) == "function", "invalid condition")
    getUndirectedNeighbors = getUndirectedNeighbors or p1.GetNeighbors

    local seen = {}

    local function _dfs(p2)
        seen[p2] = true

        for _, undirectedNeighbor in ipairs(getUndirectedNeighbors(p1, p2)) do
            if not seen[undirectedNeighbor] and (condition == nil or condition(undirectedNeighbor)) then
                _dfs(undirectedNeighbor)
            end
        end
    end

    _dfs(node)

    return seen
end

function GraphAlg.bfsSearch(p3, p4, callback)
    local seen = {
        [p4] = true
    }
    local neighbors = {}

    table.insert(neighbors, p4)

    while #neighbors > 0 do
        local neighbor = table.remove(neighbors)

        if callback(neighbor) then
            return neighbor
        end

        for _, neighbor in ipairs(p3:GetNeighbors(neighbor)) do
            if not seen[neighbor] then
                seen[neighbor] = true
                table.insert(neighbors, neighbor)
            end
        end
    end
end

function GraphAlg.weaklyConnectedComponents(p5)
    assert(p5 ~= nil, "missing Graph G")

    local seen = {}
    local t1 = {}

    for _, node in ipairs(p5.ListNode) do
        if not seen[node] then
            seen[node] = true

            local v1 = GraphAlg.dfs(p5, node, nil, p5.GetUndirectedNeighbors)
            local v2 = getmetatable(p5).new()

            for key in pairs(v1) do
                seen[key] = true
                v2:AddNode(key)

                for v3 in pairs(p5.MapNodeNode[key]) do
                    if v1[v3] then
                        v2:AddEdge(key, v3)
                    end
                end
            end

            table.insert(t1, v2)
        end
    end

    return t1
end

return GraphAlg
