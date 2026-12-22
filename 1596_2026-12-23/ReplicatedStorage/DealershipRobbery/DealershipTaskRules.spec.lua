return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
    local DealershipTaskRules = require(ReplicatedStorage.DealershipRobbery.DealershipTaskRules)

    local function state(p1)
        local t1 = {
            isCriminal = true,
            isPolice = false,
            inCutscene = false,
            drivingGetawayCar = false,
            ownsGetawayCar = false,
            ownGetawayRunning = false,
            inStartedRobbery = true,
            startedGetawayThisRun = false,
            hasKeys = false,
            puzzleSolved = false,
            closesIn = 200
        }

        for v1, v2 in p1 or {} do
            t1[v1] = v2
        end

        return t1
    end

    local function getTaskKey(p2)
        return DealershipTaskRules.getTaskKey((state(p2)))
    end

    describe("in the robbery", function()
        it("searches for the keys first", function()
            expect(getTaskKey()).to.equal("FindKeys")
        end)
        it("searches for the keys when the puzzle is solved before them", function()
            expect(getTaskKey({
                puzzleSolved = true
            })).to.equal("FindKeys")
        end)
        it("solves the puzzle once there are keys", function()
            expect(getTaskKey({
                hasKeys = true
            })).to.equal("SolvePuzzle")
        end)
        it("walks to the vault with keys and the puzzle solved", function()
            expect(getTaskKey({
                hasKeys = true,
                puzzleSolved = true
            })).to.equal("WalkToVault")
        end)
        it("shows nothing once a getaway was started this run", function()
            expect(getTaskKey({
                startedGetawayThisRun = true
            })).to.equal(nil)
            expect(getTaskKey({
                startedGetawayThisRun = true,
                hasKeys = true,
                puzzleSolved = true
            })).to.equal(nil)
        end)
        it("shows nothing outside the started robbery", function()
            expect(getTaskKey({
                inStartedRobbery = false
            })).to.equal(nil)
            expect(getTaskKey({
                inStartedRobbery = false,
                hasKeys = true,
                puzzleSolved = true
            })).to.equal(nil)
        end)
    end)
    describe("getaway", function()
        it("shows nothing during the cutscene", function()
            expect(getTaskKey({
                inCutscene = true,
                ownsGetawayCar = true,
                hasKeys = true,
                puzzleSolved = true
            })).to.equal(nil)
        end)
        it("shows nothing while our car waits for its cutscene, even in the robbery", function()
            expect(getTaskKey({
                ownsGetawayCar = true,
                hasKeys = true,
                puzzleSolved = true
            })).to.equal(nil)
        end)
        it("delivers our car once its timer runs, on foot or driving, in the robbery or not", function()
            expect(getTaskKey({
                ownsGetawayCar = true,
                ownGetawayRunning = true
            })).to.equal("Deliver")
            expect(getTaskKey({
                ownsGetawayCar = true,
                ownGetawayRunning = true,
                inStartedRobbery = false
            })).to.equal("Deliver")
            expect(getTaskKey({
                ownsGetawayCar = true,
                ownGetawayRunning = true,
                drivingGetawayCar = true
            })).to.equal("Deliver")
        end)
        it("delivers someone else's car while driving it", function()
            expect(getTaskKey({
                drivingGetawayCar = true,
                inStartedRobbery = false
            })).to.equal("Deliver")
        end)
        it("has police return a getaway car they drive", function()
            expect(getTaskKey({
                isCriminal = false,
                isPolice = true,
                inStartedRobbery = false,
                drivingGetawayCar = true
            })).to.equal("ReturnCar")
        end)
        it("gives police nothing when they aren't driving one", function()
            expect(getTaskKey({
                isCriminal = false,
                isPolice = true,
                inStartedRobbery = false
            })).to.equal(nil)
        end)
        it("stops delivering our car once we're not a criminal", function()
            expect(getTaskKey({
                isCriminal = false,
                inStartedRobbery = false,
                ownsGetawayCar = true,
                ownGetawayRunning = true
            })).to.equal(nil)
        end)
    end)
    describe("gates closing", function()
        it("warns anyone in the robbery near the end, whatever they were doing", function()
            local GATES_CLOSING_WARNING_TIME = DealershipRobberyConsts.GATES_CLOSING_WARNING_TIME
            local t2 = {
                closesIn = GATES_CLOSING_WARNING_TIME + 0.1
            }

            expect(getTaskKey(t2)).to.equal("FindKeys")

            local t3 = {
                closesIn = GATES_CLOSING_WARNING_TIME
            }

            expect(getTaskKey(t3)).to.equal("GatesClosing")
            expect(getTaskKey({
                closesIn = 5,
                hasKeys = true,
                puzzleSolved = true
            })).to.equal("GatesClosing")
            expect(getTaskKey({
                closesIn = 5,
                startedGetawayThisRun = true
            })).to.equal("GatesClosing")
            expect(getTaskKey({
                closesIn = 5,
                ownsGetawayCar = true,
                ownGetawayRunning = true
            })).to.equal("GatesClosing")
        end)
        it("keeps warning until it actually closes", function()
            expect(getTaskKey({
                closesIn = -0.5
            })).to.equal("GatesClosing")
        end)
        it("doesn't warn outside the started robbery", function()
            expect(getTaskKey({
                closesIn = 5,
                inStartedRobbery = false
            })).to.equal(nil)
        end)
        it("doesn't replace the cutscene, waiting for it, or driving a getaway car", function()
            expect(getTaskKey({
                closesIn = 5,
                inCutscene = true
            })).to.equal(nil)
            expect(getTaskKey({
                closesIn = 5,
                ownsGetawayCar = true
            })).to.equal(nil)
            expect(getTaskKey({
                closesIn = 5,
                drivingGetawayCar = true
            })).to.equal("Deliver")
        end)
        it("counts down in whole seconds, always more than what's left", function()
            local function getText(p3)
                return DealershipTaskRules.getTaskText("GatesClosing", p3)
            end

            expect(getText(30)).to.equal("Gates close in less than 30 seconds.")
            expect(getText(28.9)).to.equal("Gates close in less than 29 seconds.")
            expect(getText(1.1)).to.equal("Gates close in less than 2 seconds.")
            expect(getText(0.9)).to.equal("Gates close in less than 1 second.")
            expect(getText(-0.5)).to.equal("Gates close in less than 1 second.")
        end)
    end)
    it("only returns keys that have a text", function()
        for _, v3 in { "FindKeys", "SolvePuzzle", "WalkToVault", "Deliver", "ReturnCar", "GatesClosing" } do
            expect((type(DealershipRobberyConsts.TASKS[v3]))).to.equal("string")
        end
    end)
end
