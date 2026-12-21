local TestEnum = require(script.Parent.TestEnum)
local t1 = {
    [TestEnum.TestStatus.Success] = "+",
    [TestEnum.TestStatus.Failure] = "-",
    [TestEnum.TestStatus.Skipped] = "~"
}
local TestResults = {}

TestResults.__index = TestResults

function TestResults.new(planNode)
    local self = {
        successCount = 0,
        failureCount = 0,
        skippedCount = 0,
        planNode = planNode,
        children = {},
        errors = {}
    }

    setmetatable(self, TestResults)

    return self
end

function TestResults.createNode(planNode)
    return {
        status = nil,
        planNode = planNode,
        children = {},
        errors = {}
    }
end

function TestResults.visitAllNodes(self, p2, p3)
    p3 = p3 or self

    for _, child in ipairs(p3.children) do
        p2(child)
        self:visitAllNodes(p2, child)
    end
end

function TestResults.visualize(self, p5, p6)
    p5 = p5 or self
    p6 = p6 or 0

    local t2 = {}

    for _, child in ipairs(p5.children) do
        if child.planNode.type == TestEnum.NodeType.It then
            local v1 = t1[child.status] or "?"
            local v2 = ("%s[%s] %s"):format((" "):rep(3 * p6), v1, child.planNode.phrase)

            if child.messages and #child.messages > 0 then
                v2 ..= "\n " .. (" "):rep(3 * p6) .. table.concat(child.messages, "\n " .. (" "):rep(3 * p6))
            end

            table.insert(t2, v2)
        else
            local v3 = ("%s%s"):format((" "):rep(3 * p6), child.planNode.phrase or "")

            if child.status then
                v3 ..= (" (%s)"):format(child.status)
            end

            table.insert(t2, v3)

            if #child.children > 0 then
                table.insert(t2, (self:visualize(child, p6 + 1)))
            end
        end
    end

    return table.concat(t2, "\n")
end

return TestResults
