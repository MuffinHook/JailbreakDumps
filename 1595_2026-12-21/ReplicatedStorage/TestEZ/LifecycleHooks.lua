local TestEnum = require(script.Parent.TestEnum)
local LifecycleHooks = {}

LifecycleHooks.__index = LifecycleHooks

function LifecycleHooks.new()
    local t1 = {
        _stack = {}
    }

    return (setmetatable(t1, LifecycleHooks))
end

function LifecycleHooks.getBeforeEachHooks(self)
    local BeforeEach = TestEnum.NodeType.BeforeEach
    local beforeEachHooks = {}

    for _, value in ipairs(self._stack) do
        for _, beforeEachHook in ipairs(value[BeforeEach]) do
            table.insert(beforeEachHooks, beforeEachHook)
        end
    end

    return beforeEachHooks
end

function LifecycleHooks.getAfterEachHooks(self)
    local AfterEach = TestEnum.NodeType.AfterEach
    local afterEachHooks = {}

    for _, value in ipairs(self._stack) do
        for _, afterEachHook in ipairs(value[AfterEach]) do
            table.insert(afterEachHooks, 1, afterEachHook)
        end
    end

    return afterEachHooks
end

function LifecycleHooks.popHooks(self)
    table.remove(self._stack, #self._stack)
end

function LifecycleHooks.pushHooksFrom(self, p5)
    assert(p5 ~= nil)
    table.insert(self._stack, {
        [TestEnum.NodeType.BeforeAll] = self:_getHooksOfType(p5.children, TestEnum.NodeType.BeforeAll),
        [TestEnum.NodeType.AfterAll] = self:_getHooksOfType(p5.children, TestEnum.NodeType.AfterAll),
        [TestEnum.NodeType.BeforeEach] = self:_getHooksOfType(p5.children, TestEnum.NodeType.BeforeEach),
        [TestEnum.NodeType.AfterEach] = self:_getHooksOfType(p5.children, TestEnum.NodeType.AfterEach)
    })
end

function LifecycleHooks.getBeforeAllHooks(self)
    return self._stack[#self._stack][TestEnum.NodeType.BeforeAll]
end

function LifecycleHooks.getAfterAllHooks(self)
    return self._stack[#self._stack][TestEnum.NodeType.AfterAll]
end

function LifecycleHooks._getHooksOfType(self, children, p9)
    local hooksOfType = {}

    for _, child in ipairs(children) do
        if child.type == p9 then
            table.insert(hooksOfType, child.callback)
        end
    end

    return hooksOfType
end

return LifecycleHooks
