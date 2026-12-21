local TestPlanner = require(script.Parent.TestPlanner)
local TestRunner = require(script.Parent.TestRunner)
local TextReporter = require(script.Parent.Reporters.TextReporter)
local TestBootstrap = {}

local function stripSpecSuffix(str)
    return (str:gsub("%.spec$", ""))
end

local function isSpecScript(instance)
    return instance:IsA("ModuleScript") and instance.Name:match("%.spec$")
end

local function getPath(instance, p1)
    p1 = p1 or game

    local path = {}
    local current = instance

    if current.Name == "init.spec" then
        current = current.Parent
    end

    while current ~= nil and current ~= p1 do
        table.insert(path, (current.Name:gsub("%.spec$", "")))
        current = current.Parent
    end

    table.insert(path, (p1.Name:gsub("%.spec$", "")))

    return path
end

local function toStringPath(list)
    local v1 = ""
    local v2 = true

    for _, v3 in ipairs(list) do
        if v2 then
            v1 = v3
            v2 = false
        else
            v1 = v3 .. " " .. v1
        end
    end

    return v1
end

function TestBootstrap.getModulesImpl(self, p3, list, instance)
    list = list or {}
    instance = instance or p3

    if instance:IsA("ModuleScript") and instance.Name:match("%.spec$") then
        local method = require(instance)
        local path = getPath(instance, p3)
        local v4 = ""
        local v5 = true

        for _, v6 in ipairs(path) do
            if v5 then
                v4 = v6
                v5 = false
            else
                v4 = v6 .. " " .. v4
            end
        end

        table.insert(list, {
            method = method,
            path = path,
            pathStringForSorting = v4:lower()
        })
    end
end

function TestBootstrap.getModules(self, instance)
    local list = {}

    self:getModulesImpl(instance, list)

    for _, descendant in ipairs(instance:GetDescendants()) do
        self:getModulesImpl(instance, list, descendant)
    end

    return list
end

function TestBootstrap.run(self, instances, p6, p7)
    p6 = p6 or TextReporter
    p7 = p7 or {}

    local showTimingInfo = p7.showTimingInfo or false
    local testNamePattern = p7.testNamePattern
    local extraEnvironment = p7.extraEnvironment or {}

    if type(instances) ~= "table" then
        error(("Bad argument #1 to TestBootstrap:run. Expected table, got %s"):format((typeof(instances))), 2)
    end

    local v7 = tick()
    local allModules = {}

    for _, instance in ipairs(instances) do
        local modules = self:getModules(instance)

        for _, module in ipairs(modules) do
            table.insert(allModules, module)
        end
    end

    local v8 = tick()
    local plan = TestPlanner.createPlan(allModules, testNamePattern, extraEnvironment)
    local v9 = tick()
    local v10 = TestRunner.runPlan(plan)
    local v11 = tick()

    p6.report(v10)

    local v12 = tick()

    if showTimingInfo then
        local t1 = {
            ("Took %f seconds to locate test modules"):format(v8 - v7),
            ("Took %f seconds to create test plan"):format(v9 - v8),
            ("Took %f seconds to run tests"):format(v11 - v9),
            ("Took %f seconds to report tests"):format(v12 - v11)
        }

        print(table.concat(t1, "\n"))
    end

    return v10
end

return TestBootstrap
