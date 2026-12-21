local Octree = {}

Octree.__index = Octree
Octree.ClassName = "Octree"

local t1 = {}

t1.__index = t1

local function Node_new(center: vector, halfSize: number, depth: number)
    return (setmetatable({
        itemCount = 0,
        children = nil,
        center = center,
        halfSize = halfSize,
        depth = depth,
        items = {}
    }, t1))
end

local function Node_getOctant(p1, p2: vector)
    local center = p1.center
    local X = p2.X
    local v1 = if center.X <= X then 4 else 0
    local Y = p2.Y
    local v2 = v1 + (if center.Y <= Y then 2 else 0)
    local Z = p2.Z

    return v2 + (if center.Z <= Z then 1 else 0) + 1
end

local t2 = {
    Vector3.new(-1, -1, -1),
    Vector3.new(-1, -1, 1),
    Vector3.new(-1, 1, -1),
    Vector3.new(-1, 1, 1),
    Vector3.new(1, -1, -1),
    Vector3.new(1, -1, 1),
    Vector3.new(1, 1, -1),
    Vector3.new(1, 1, 1)
}

local function Node_subdivide(node)
    local halfSize = node.halfSize * 0.5
    local center = node.center
    local children = table.create(8)

    for i = 1, 8 do
        children[i] = Node_new(center + t2[i] * halfSize, halfSize, node.depth + 1)
    end

    node.children = children
end

local function Node_containsPoint(p3, p4: vector)
    local center = p3.center
    local halfSize = p3.halfSize

    return math.abs(p4.X - center.X) <= halfSize
        and math.abs(p4.Y - center.Y) <= halfSize
        and math.abs(p4.Z - center.Z) <= halfSize
end

local function Node_intersectsSphere(p5, p6: vector, p7: number)
    local center = p5.center
    local halfSize = p5.halfSize
    local v3 = math.max(0, math.abs(p6.X - center.X) - halfSize)
    local v4 = math.max(0, math.abs(p6.Y - center.Y) - halfSize)
    local v5 = math.max(0, math.abs(p6.Z - center.Z) - halfSize)

    return v3 * v3 + v4 * v4 + v5 * v5 <= p7 * p7
end

function Octree.new(p8: vector?, p9: number?, p10: number?, p11: number?)
    local self = setmetatable({}, Octree)

    self._maxDepth = p10 or 7
    self._splitThreshold = p11 or 8
    self._root = Node_new(p8 or Vector3.new(0, 50, 0), p9 or 4096, 0)
    self._itemToNode = {}
    self._itemToPos = {}

    return self
end

function Octree:Insert(item, pos: vector)
    if self._itemToNode[item] then
        self:Update(item, pos)
    else
        self._itemToPos[item] = pos
        self:_insertIntoNode(self._root, item, pos)
    end
end

function Octree:_insertIntoNode(node, item, p14: vector)
    if node.children then
        local center = node.center
        local X = p14.X
        local v6 = if center.X <= X then 4 else 0
        local Y = p14.Y
        local v7 = v6 + (if center.Y <= Y then 2 else 0)
        local Z = p14.Z
        local v8 = v7 + (if center.Z <= Z then 1 else 0) + 1

        self:_insertIntoNode(node.children[v8], item, p14)
    else
        node.items[item] = true
        node.itemCount += 1
        self._itemToNode[item] = node

        if node.itemCount > self._splitThreshold and node.depth < self._maxDepth then
            Node_subdivide(node)

            local items = node.items

            node.items = {}
            node.itemCount = 0

            for item in items do
                local pos = self._itemToPos[item]
                local center = node.center
                local X = pos.X
                local v9 = if center.X <= X then 4 else 0
                local Y = pos.Y
                local v10 = v9 + (if center.Y <= Y then 2 else 0)
                local Z = pos.Z
                local v11 = v10 + (if center.Z <= Z then 1 else 0) + 1
                local child = node.children[v11]

                child.items[item] = true
                child.itemCount += 1
                self._itemToNode[item] = child
            end
        end
    end
end

function Octree:Remove(item)
    local node = self._itemToNode[item]

    if not node then
        return
    end

    node.items[item] = nil
    node.itemCount -= 1
    self._itemToNode[item] = nil
    self._itemToPos[item] = nil
end

function Octree:Update(item, pos: vector)
    local node = self._itemToNode[item]

    if not node then
        return false
    end

    self._itemToPos[item] = pos

    local center = node.center
    local halfSize = node.halfSize

    if math.abs(pos.X - center.X) <= halfSize
        and math.abs(pos.Y - center.Y) <= halfSize
        and math.abs(pos.Z - center.Z) <= halfSize then
        return false
    end

    node.items[item] = nil
    node.itemCount -= 1
    self._itemToNode[item] = nil
    self:_insertIntoNode(self._root, item, pos)

    return true
end

function Octree:QueryRadius(p18: vector, p19: number)
    local list = {}
    local v12 = p19 * p19

    self:_queryNode(self._root, p18, p19, v12, list)

    return list
end

function Octree:_queryNode(p21, p22: vector, p23: number, p24: number, list: table)
    if not Node_intersectsSphere(p21, p22, p23) then
        return
    end

    if p21.children then
        for i = 1, 8 do
            self:_queryNode(p21.children[i], p22, p23, p24, list)
        end
    else
        for key in p21.items do
            local pos = self._itemToPos[key]

            if pos then
                local v13 = pos - p22

                if v13.X * v13.X + v13.Y * v13.Y + v13.Z * v13.Z <= p24 then
                    table.insert(list, key)
                end
            end
        end
    end
end

function Octree:Destroy()
    self._root = nil
    self._itemToNode = nil
    self._itemToPos = nil
end

return Octree
