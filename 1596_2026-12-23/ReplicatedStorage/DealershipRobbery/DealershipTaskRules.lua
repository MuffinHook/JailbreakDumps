local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DealershipRobberyConsts = require(ReplicatedStorage.DealershipRobbery.DealershipRobberyConsts)
local DealershipTaskRules = {}

function DealershipTaskRules.getTaskKey(p1: table)
    if p1.inCutscene then
        return nil
    end

    if p1.drivingGetawayCar then
        if p1.isPolice then
            return "ReturnCar"
        end

        if p1.isCriminal then
            return "Deliver"
        end
    end

    if p1.ownsGetawayCar and not p1.ownGetawayRunning then
        return nil
    end

    if p1.inStartedRobbery and p1.closesIn and p1.closesIn <= DealershipRobberyConsts.GATES_CLOSING_WARNING_TIME then
        return "GatesClosing"
    end

    if p1.ownsGetawayCar then
        return if p1.isCriminal then "Deliver" else nil
    end

    if not p1.inStartedRobbery or p1.startedGetawayThisRun then
        return nil
    end

    if not p1.hasKeys then
        return "FindKeys"
    end

    if not p1.puzzleSolved then
        return "SolvePuzzle"
    end

    return "WalkToVault"
end

function DealershipTaskRules.getTaskText(p2: string, p3: number?)
    local taskText = DealershipRobberyConsts.TASKS[p2]

    if p2 == "GatesClosing" then
        local v1 = math.max(math.ceil(p3 or 0), 1)

        return taskText:format(if v1 == 1 then "1 second" else v1 .. " seconds")
    end

    return taskText
end

return DealershipTaskRules
