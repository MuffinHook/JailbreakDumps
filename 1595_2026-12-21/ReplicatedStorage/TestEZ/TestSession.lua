local TestEnum = require(script.Parent.TestEnum)
local TestResults = require(script.Parent.TestResults)
local Context = require(script.Parent.Context)
local ExpectationContext = require(script.Parent.ExpectationContext)
local TestSession = {}

TestSession.__index = TestSession

function TestSession.new(p1)
    local self = {
        hasFocusNodes = false,
        results = TestResults.new(p1),
        nodeStack = {},
        contextStack = {},
        expectationContextStack = {}
    }

    setmetatable(self, TestSession)

    return self
end

function TestSession.calculateTotals(self)
    local results = self.results

    results.successCount = 0
    results.failureCount = 0
    results.skippedCount = 0
    results:visitAllNodes(function(p3)
        local status = p3.status

        if p3.planNode.type == TestEnum.NodeType.It then
            if status == TestEnum.TestStatus.Success then
                results.successCount += 1
            elseif status == TestEnum.TestStatus.Failure then
                results.failureCount += 1
            elseif status == TestEnum.TestStatus.Skipped then
                results.skippedCount += 1
            end
        end
    end)
end

function TestSession.gatherErrors(self)
    local results = self.results

    results.errors = {}
    results:visitAllNodes(function(p5)
        if #p5.errors > 0 then
            for _, error in ipairs(p5.errors) do
                table.insert(results.errors, error)
            end
        end
    end)
end

function TestSession.finalize(self)
    if #self.nodeStack ~= 0 then
        error("Cannot finalize TestResults with nodes still on the stack!", 2)
    end

    self:calculateTotals()
    self:gatherErrors()

    return self.results
end

function TestSession.pushNode(self, p8)
    local node = TestResults.createNode(p8)

    table.insert((self.nodeStack[#self.nodeStack] or self.results).children, node)
    table.insert(self.nodeStack, node)

    local v1 = self.contextStack[#self.contextStack]
    local context = Context.new(v1)

    table.insert(self.contextStack, context)

    local v2 = self.expectationContextStack[#self.expectationContextStack]
    local expectationContext = ExpectationContext.new(v2)

    table.insert(self.expectationContextStack, expectationContext)
end

function TestSession.popNode(self)
    assert(#self.nodeStack > 0, "Tried to pop from an empty node stack!")
    table.remove(self.nodeStack, #self.nodeStack)
    table.remove(self.contextStack, #self.contextStack)
    table.remove(self.expectationContextStack, #self.expectationContextStack)
end

function TestSession.getContext(self)
    assert(#self.contextStack > 0, "Tried to get context from an empty stack!")

    return self.contextStack[#self.contextStack]
end

function TestSession.getExpectationContext(self)
    assert(#self.expectationContextStack > 0, "Tried to get expectationContext from an empty stack!")

    return self.expectationContextStack[#self.expectationContextStack]
end

function TestSession.shouldSkip(self)
    if self.hasFocusNodes then
        for i = #self.nodeStack, 1, -1 do
            local v3 = self.nodeStack[i]

            if v3.planNode.modifier == TestEnum.NodeModifier.Skip then
                return true
            end

            if v3.planNode.modifier == TestEnum.NodeModifier.Focus then
                return false
            end
        end

        return true
    end

    for i = #self.nodeStack, 1, -1 do
        if self.nodeStack[i].planNode.modifier == TestEnum.NodeModifier.Skip then
            return true
        end
    end

    return false
end

function TestSession.setSuccess(self)
    assert(#self.nodeStack > 0, "Attempting to set success status on empty stack")
    self.nodeStack[#self.nodeStack].status = TestEnum.TestStatus.Success
end

function TestSession.setSkipped(self)
    assert(#self.nodeStack > 0, "Attempting to set skipped status on empty stack")
    self.nodeStack[#self.nodeStack].status = TestEnum.TestStatus.Skipped
end

function TestSession.setError(self, p16)
    assert(#self.nodeStack > 0, "Attempting to set error status on empty stack")

    local v4 = self.nodeStack[#self.nodeStack]

    v4.status = TestEnum.TestStatus.Failure
    table.insert(v4.errors, p16)
end

function TestSession.addDummyError(self, phrase, p18)
    self:pushNode({
        type = TestEnum.NodeType.It,
        phrase = phrase
    })
    self:setError(p18)
    self:popNode()
    self.nodeStack[#self.nodeStack].status = TestEnum.TestStatus.Failure
end

function TestSession.setStatusFromChildren(self)
    assert(#self.nodeStack > 0, "Attempting to set status from children on empty stack")

    local v5 = self.nodeStack[#self.nodeStack]
    local Success = TestEnum.TestStatus.Success
    local v6 = true

    for _, child in ipairs(v5.children) do
        if child.status ~= TestEnum.TestStatus.Skipped then
            v6 = false

            if child.status == TestEnum.TestStatus.Failure then
                Success = TestEnum.TestStatus.Failure
            end
        end
    end

    if v6 then
        Success = TestEnum.TestStatus.Skipped
    end

    v5.status = Success
end

return TestSession
