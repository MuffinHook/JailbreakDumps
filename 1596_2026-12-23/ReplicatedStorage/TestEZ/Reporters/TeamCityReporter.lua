local TestService = game:GetService("TestService")
local TestEnum = require(script.Parent.Parent.TestEnum)
local TeamCityReporter = {}

local function teamCityEscape(p1)
    p1 = string.gsub(p1, "([]|'[])", "|%1")
    p1 = string.gsub(p1, "\r", "|r")
    p1 = string.gsub(p1, "\n", "|n")

    return p1
end

local function teamCityEnterSuite(phrase)
    local v1 = string.gsub(phrase, "([]|'[])", "|%1")
    local v2 = string.gsub(v1, "\r", "|r")

    return string.format("##teamcity[testSuiteStarted name='%s']", (string.gsub(v2, "\n", "|n")))
end

local function teamCityLeaveSuite(phrase)
    local v3 = string.gsub(phrase, "([]|'[])", "|%1")
    local v4 = string.gsub(v3, "\r", "|r")

    return string.format("##teamcity[testSuiteFinished name='%s']", (string.gsub(v4, "\n", "|n")))
end

local function teamCityEnterCase(phrase)
    local v5 = string.gsub(phrase, "([]|'[])", "|%1")
    local v6 = string.gsub(v5, "\r", "|r")

    return string.format("##teamcity[testStarted name='%s']", (string.gsub(v6, "\n", "|n")))
end

local function teamCityLeaveCase(phrase)
    local v7 = string.gsub(phrase, "([]|'[])", "|%1")
    local v8 = string.gsub(v7, "\r", "|r")

    return string.format("##teamcity[testFinished name='%s']", (string.gsub(v8, "\n", "|n")))
end

local function teamCityFailCase(phrase, p2)
    local v9 = string.gsub(phrase, "([]|'[])", "|%1")
    local v10 = string.gsub(v9, "\r", "|r")
    local v11 = string.gsub(v10, "\n", "|n")
    local v12 = string.gsub(p2, "([]|'[])", "|%1")
    local v13 = string.gsub(v12, "\r", "|r")

    return string.format("##teamcity[testFailed name='%s' message='%s']", v11, (string.gsub(v13, "\n", "|n")))
end

local function reportNode(p3, list, p4)
    list = list or {}
    p4 = p4 or 0

    if p3.status == TestEnum.TestStatus.Skipped then
        return list
    end

    if p3.planNode.type == TestEnum.NodeType.Describe then
        table.insert(list, teamCityEnterSuite(p3.planNode.phrase))

        for _, child in ipairs(p3.children) do
            reportNode(child, list, p4 + 1)
        end

        table.insert(list, teamCityLeaveSuite(p3.planNode.phrase))
    else
        table.insert(list, teamCityEnterCase(p3.planNode.phrase))

        if p3.status == TestEnum.TestStatus.Failure then
            table.insert(list, teamCityFailCase(p3.planNode.phrase, table.concat(p3.errors, "\n")))
        end

        table.insert(list, teamCityLeaveCase(p3.planNode.phrase))
    end
end

local function reportRoot(p5)
    local list = {}

    for _, child in ipairs(p5.children) do
        reportNode(child, list, 0)
    end

    return list
end

local function report(p6)
    local list = reportRoot(p6)

    return table.concat(list, "\n")
end

function TeamCityReporter.report(p7)
    local list = reportRoot(p7)
    local t1 = {
        "Test results:",
        table.concat(list, "\n"),
        ("%d passed, %d failed, %d skipped"):format(p7.successCount, p7.failureCount, p7.skippedCount)
    }

    print(table.concat(t1, "\n"))

    if p7.failureCount > 0 then
        print(("%d test nodes reported failures."):format(p7.failureCount))
    end

    if #p7.errors > 0 then
        print("Errors reported by tests:")
        print("")

        for _, error in ipairs(p7.errors) do
            TestService:Error(error)
            print("")
        end
    end
end

return TeamCityReporter
