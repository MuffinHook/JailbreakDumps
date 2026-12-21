local TestEnum = require(script.Parent.TestEnum)
local TestSession = require(script.Parent.TestSession)
local LifecycleHooks = require(script.Parent.LifecycleHooks)
local TestRunner = {
    environment = {}
}

local function wrapExpectContextWithPublicApi(p1)
    return (setmetatable({
        extend = function(...)
            p1:extend(...)
        end
    }, {
        __call = function(_, ...)
            return p1:startExpectationChain(...)
        end
    }))
end

function TestRunner.runPlan(p3)
    local testSession = TestSession.new(p3)
    local lifecycleHooks = LifecycleHooks.new()

    testSession.hasFocusNodes = #p3:findNodes(function(p4)
        return p4.modifier == TestEnum.NodeModifier.Focus
    end) > 0
    TestRunner.runPlanNode(testSession, p3, lifecycleHooks)

    return testSession:finalize()
end

function TestRunner.runPlanNode(p5, p6, p7)
    local function runCallback(p8, p9)
        local v2 = true
        local v3

        _G.__TESTEZ_RUNNING_TEST__ = true
        p9 = p9 or ""

        local v4 = getfenv(p8)

        for key, value in pairs(TestRunner.environment) do
            v4[key] = value
        end

        function v4.fail(p10)
            if p10 == nil then
                p10 = "fail() was called."
            end

            v2 = false
            v3 = p9 .. debug.traceback(tostring(p10), 2)
        end

        v4.expect = wrapExpectContextWithPublicApi(p5:getExpectationContext())

        local context = p5:getContext()
        local v5, v6 = xpcall(function()
            p8(context)
        end, function(p11)
            return p9 .. debug.traceback(tostring(p11), 2)
        end)

        if not v5 then
            v2 = false
            v3 = v6
        end

        _G.__TESTEZ_RUNNING_TEST__ = nil

        return v2, v3
    end

    local function runNode(child)
        for _, value in ipairs(p7:getBeforeEachHooks()) do
            local v8, v9 = runCallback(value, "beforeEach hook: ")

            if not v8 then
                return false, v9
            end
        end

        local v7, v10 = runCallback(child.callback)

        for _, value in ipairs(p7:getAfterEachHooks()) do
            local v11, v12 = runCallback(value, "afterEach hook: ")

            if not v11 then
                if not v7 then
                    return false, v10 .. "\nWhile cleaning up the failed test another error was found:\n" .. v12
                end

                return false, v12
            end
        end

        if not v7 then
            return false, v10
        end

        return true, nil
    end

    p7:pushHooksFrom(p6)

    local v1 = false

    for _, value in ipairs(p7:getBeforeAllHooks()) do
        local v13, v14 = runCallback(value, "beforeAll hook: ")

        if not v13 then
            p5:addDummyError("beforeAll", v14)
            v1 = true
        end
    end

    if not v1 then
        for _, child in ipairs(p6.children) do
            if child.type == TestEnum.NodeType.It then
                p5:pushNode(child)

                if p5:shouldSkip() then
                    p5:setSkipped()
                else
                    local v15, v16 = runNode(child)

                    if v15 then
                        p5:setSuccess()
                    else
                        p5:setError(v16)
                    end
                end

                p5:popNode()
            elseif child.type == TestEnum.NodeType.Describe then
                p5:pushNode(child)
                TestRunner.runPlanNode(p5, child, p7)

                if child.loadError then
                    local v17 = "Error during planning: " .. child.loadError

                    p5:setError(v17)
                else
                    p5:setStatusFromChildren()
                end

                p5:popNode()
            end
        end
    end

    for _, value2 in ipairs(p7:getAfterAllHooks()) do
        local v18, v19 = runCallback(value2, "afterAll hook: ")

        if not v18 then
            p5:addDummyError("afterAll", v19)
        end
    end

    p7:popHooks()
end

return TestRunner
