local TestService = game:GetService("TestService")
local TestEnum = require(script.Parent.Parent.TestEnum)

-- decoded: "   "

local v1 = (" "):rep(3)
local t1 = {
    [TestEnum.TestStatus.Success] = "+",
    [TestEnum.TestStatus.Failure] = "-",
    [TestEnum.TestStatus.Skipped] = "~"
}
local TextReporter = {}

local function compareNodes(a, b)
    return a.planNode.phrase:lower() < b.planNode.phrase:lower()
end

local function reportNode(a, list, p1)
    list = list or {}
    p1 = p1 or 0

    if a.status == TestEnum.TestStatus.Skipped then
        return list
    end

    local v2

    if a.status then
        local v3 = t1[a.status] or "?"

        v2 = ("%s[%s] %s"):format(v1:rep(p1), v3, a.planNode.phrase)
    else
        v2 = ("%s%s"):format(v1:rep(p1), a.planNode.phrase)
    end

    table.insert(list, v2)
    table.sort(a.children, compareNodes)

    for _, child in ipairs(a.children) do
        reportNode(child, list, p1 + 1)
    end

    return list
end

local function reportRoot(a)
    local list = {}

    table.sort(a.children, compareNodes)

    for _, child in ipairs(a.children) do
        reportNode(child, list, 0)
    end

    return list
end

local function report(p2)
    local list = reportRoot(p2)

    return table.concat(list, "\n")
end

function TextReporter.report(p3)
    local list = reportRoot(p3)
    local t2 = {
        "Test results:",
        table.concat(list, "\n"),
        ("%d passed, %d failed, %d skipped"):format(p3.successCount, p3.failureCount, p3.skippedCount)
    }

    print(table.concat(t2, "\n"))

    if p3.failureCount > 0 then
        print(("%d test nodes reported failures."):format(p3.failureCount))
    end

    if #p3.errors > 0 then
        print("Errors reported by tests:")
        print("")

        for _, error in ipairs(p3.errors) do
            TestService:Error(error)
            print("")
        end
    end
end

return TextReporter
