local TestService = game:GetService("TestService")
local TestEnum = require(script.Parent.Parent.TestEnum)

-- decoded: "   "

local v1 = (" "):rep(3)
local t1 = {
    [TestEnum.TestStatus.Success] = "+",
    [TestEnum.TestStatus.Failure] = "-",
    [TestEnum.TestStatus.Skipped] = "~"
}
local TextReporterQuiet = {}

local function reportNode(p1, list, p2)
    list = list or {}
    p2 = p2 or 0

    if p1.status == TestEnum.TestStatus.Skipped then
        return list
    end

    local v2

    if p1.status ~= TestEnum.TestStatus.Success then
        local v3 = t1[p1.status] or "?"

        v2 = ("%s[%s] %s"):format(v1:rep(p2), v3, p1.planNode.phrase)
    end

    table.insert(list, v2)

    for _, child in ipairs(p1.children) do
        reportNode(child, list, p2 + 1)
    end

    return list
end

local function reportRoot(p3)
    local list = {}

    for _, child in ipairs(p3.children) do
        reportNode(child, list, 0)
    end

    return list
end

local function report(p4)
    local list = reportRoot(p4)

    return table.concat(list, "\n")
end

function TextReporterQuiet.report(p5)
    local list = reportRoot(p5)
    local t2 = {
        "Test results:",
        table.concat(list, "\n"),
        ("%d passed, %d failed, %d skipped"):format(p5.successCount, p5.failureCount, p5.skippedCount)
    }

    print(table.concat(t2, "\n"))

    if p5.failureCount > 0 then
        print(("%d test nodes reported failures."):format(p5.failureCount))
    end

    if #p5.errors > 0 then
        print("Errors reported by tests:")
        print("")

        for _, error in ipairs(p5.errors) do
            TestService:Error(error)
            print("")
        end
    end
end

return TextReporterQuiet
