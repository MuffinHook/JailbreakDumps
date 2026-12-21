local TestEnum = require(script.Parent.TestEnum)
local Expectation = require(script.Parent.Expectation)

local function newEnvironment(p1, extraEnvironment)
    local environment = {}

    if extraEnvironment then
        if type(extraEnvironment) ~= "table" then
            error(("Bad argument #2 to newEnvironment. Expected table, got %s"):format((typeof(extraEnvironment))), 2)
        end

        for key, value in pairs(extraEnvironment) do
            environment[key] = value
        end
    end

    local function addChild(p2, callback, p3, p4)
        local v1 = p1:addChild(p2, p3, p4)

        v1.callback = callback

        if p3 == TestEnum.NodeType.Describe then
            v1:expand()
        end

        return v1
    end

    function environment.describeFOCUS(p5, callback)
        addChild(p5, callback, TestEnum.NodeType.Describe, TestEnum.NodeModifier.Focus)
    end

    function environment.describeSKIP(p6, callback)
        addChild(p6, callback, TestEnum.NodeType.Describe, TestEnum.NodeModifier.Skip)
    end

    function environment.describe(p7, callback, _)
        addChild(p7, callback, TestEnum.NodeType.Describe, TestEnum.NodeModifier.None)
    end

    function environment.itFOCUS(p9, callback)
        addChild(p9, callback, TestEnum.NodeType.It, TestEnum.NodeModifier.Focus)
    end

    function environment.itSKIP(p10, callback)
        addChild(p10, callback, TestEnum.NodeType.It, TestEnum.NodeModifier.Skip)
    end

    function environment.itFIXME(p11, callback)
        local v2 = addChild(p11, callback, TestEnum.NodeType.It, TestEnum.NodeModifier.Skip)

        warn("FIXME: broken test", v2:getFullName())
    end

    function environment.it(p12, callback, _)
        addChild(p12, callback, TestEnum.NodeType.It, TestEnum.NodeModifier.None)
    end

    local n1 = 0
    local t2 = {
        [TestEnum.NodeType.BeforeAll] = "beforeAll",
        [TestEnum.NodeType.AfterAll] = "afterAll",
        [TestEnum.NodeType.BeforeEach] = "beforeEach",
        [TestEnum.NodeType.AfterEach] = "afterEach"
    }

    for key, value in pairs(t2) do
        environment[value] = function(callback)
            addChild(value .. "_" .. tostring(n1), callback, key, TestEnum.NodeModifier.None)
            n1 += 1
        end
    end

    function environment.FIXME(p14)
        warn("FIXME: broken test", p1:getFullName(), p14 or "")
        p1.modifier = TestEnum.NodeModifier.Skip
    end

    function environment.FOCUS()
        p1.modifier = TestEnum.NodeModifier.Focus
    end

    function environment.SKIP()
        p1.modifier = TestEnum.NodeModifier.Skip
    end

    function environment.HACK_NO_XPCALL()
        warn("HACK_NO_XPCALL is deprecated. It is now safe to yield in an xpcall, so this is no longer necessary. It can be safely deleted.")
    end

    environment.fit = environment.itFOCUS
    environment.xit = environment.itSKIP
    environment.fdescribe = environment.describeFOCUS
    environment.xdescribe = environment.describeSKIP
    environment.expect = setmetatable({
        extend = function(...)
            error("Cannot call \"expect.extend\" from within a \"describe\" node.")
        end
    }, {
        __call = function(_, ...)
            return Expectation.new(...)
        end
    })

    return environment
end

local t1 = {}

t1.__index = t1

function t1.new(plan, phrase, p16, modifier)
    modifier = modifier or TestEnum.NodeModifier.None

    local t3 = {
        callback = nil,
        parent = nil,
        plan = plan,
        phrase = phrase,
        type = p16,
        modifier = modifier,
        children = {}
    }

    t3.environment = newEnvironment(t3, plan.extraEnvironment)

    return (setmetatable(t3, t1))
end

local function getModifier(p17, testNamePattern, modifier)
    if not testNamePattern or modifier ~= nil and modifier ~= TestEnum.NodeModifier.None then
        return modifier
    end

    if p17:match(testNamePattern) then
        return TestEnum.NodeModifier.Focus
    end

    return TestEnum.NodeModifier.Skip
end

function t1.addChild(parent, phrase, p18, modifier)
    if p18 == TestEnum.NodeType.It then
        for _, child in pairs(parent.children) do
            if child.phrase == phrase then
                error("Duplicate it block found: " .. child:getFullName())
            end
        end
    end

    local v3 = parent:getFullName() .. " " .. phrase

    modifier = getModifier(v3, parent.plan.testNamePattern, modifier)

    local child = t1.new(parent.plan, phrase, p18, modifier)

    child.parent = parent
    table.insert(parent.children, child)

    return child
end

function t1.getFullName(self)
    if self.parent then
        local fullName = self.parent:getFullName()

        if fullName then
            return fullName .. " " .. self.phrase
        end
    end

    return self.phrase
end

function t1.expand(self)
    local v4 = getfenv(self.callback)
    local v5 = setmetatable({}, {
        __index = v4
    })

    for key, value in pairs(self.environment) do
        v5[key] = value
    end

    v5.script = v4.script
    setfenv(self.callback, v5)

    local callback = self.callback
    local v6, loadError = xpcall(callback, function(p21)
        return debug.traceback(tostring(p21), 2)
    end)

    if not v6 then
        self.loadError = loadError
    end
end

local TestPlan = {}

TestPlan.__index = TestPlan

function TestPlan.new(testNamePattern, extraEnvironment)
    local t4 = {
        children = {},
        testNamePattern = testNamePattern,
        extraEnvironment = extraEnvironment
    }

    return (setmetatable(t4, TestPlan))
end

function TestPlan.addChild(self, p23, p24, modifier)
    modifier = getModifier(p23, self.testNamePattern, modifier)

    local child = t1.new(self, p23, p24, modifier)

    table.insert(self.children, child)

    return child
end

function TestPlan.addRoot(p25, list, callback)
    local current = p25

    for i = #list, 1, -1 do
        local child

        for _, child2 in ipairs(current.children) do
            if child2.phrase == list[i] then
                child = child2
                break
            end
        end

        if child == nil then
            child = current:addChild(list[i], TestEnum.NodeType.Describe)
        end

        current = child
    end

    current.callback = callback
    current:expand()
end

function TestPlan.visitAllNodes(self, p27, p28, p29)
    p28 = p28 or self
    p29 = p29 or 0

    for _, child in ipairs(p28.children) do
        p27(child, p29)
        self:visitAllNodes(p27, child, p29 + 1)
    end
end

function TestPlan.visualize(self)
    local t5 = {}

    self:visitAllNodes(function(p31, p32)
        table.insert(t5, (" "):rep(3 * p32) .. p31.phrase)
    end)

    return table.concat(t5, "\n")
end

function TestPlan.findNodes(self, callback)
    local nodes = {}

    self:visitAllNodes(function(p34)
        if callback(p34) then
            table.insert(nodes, p34)
        end
    end)

    return nodes
end

return TestPlan
