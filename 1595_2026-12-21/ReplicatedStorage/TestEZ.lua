local Expectation = require(script.Expectation)
local TestBootstrap = require(script.TestBootstrap)
local TestEnum = require(script.TestEnum)
local TestPlan = require(script.TestPlan)
local TestPlanner = require(script.TestPlanner)
local TestResults = require(script.TestResults)
local TestRunner = require(script.TestRunner)
local TestSession = require(script.TestSession)
local TextReporter = require(script.Reporters.TextReporter)
local TextReporterQuiet = require(script.Reporters.TextReporterQuiet)
local TeamCityReporter = require(script.Reporters.TeamCityReporter)

return {
    run = function(p1, callback)
        local modules = TestBootstrap:getModules(p1)
        local plan = TestPlanner.createPlan(modules)
        local v1 = TestRunner.runPlan(plan)

        callback(v1)
    end,
    Expectation = Expectation,
    TestBootstrap = TestBootstrap,
    TestEnum = TestEnum,
    TestPlan = TestPlan,
    TestPlanner = TestPlanner,
    TestResults = TestResults,
    TestRunner = TestRunner,
    TestSession = TestSession,
    Reporters = {
        TextReporter = TextReporter,
        TextReporterQuiet = TextReporterQuiet,
        TeamCityReporter = TeamCityReporter
    }
}
