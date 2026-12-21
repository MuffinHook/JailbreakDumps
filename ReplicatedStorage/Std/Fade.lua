local RunService = game:GetService("RunService")
local Maid = require(script.Parent.Maid)
local Fade = {}

function Fade.linear(p1, p2: string, goal: number, duration: number)
    local maid = Maid.new()
    local startTime = os.clock()
    local start = p1[p2]

    maid:GiveTask(RunService.Heartbeat:Connect(function()
        local alpha = (os.clock() - startTime) / duration

        if alpha >= 1 then
            alpha = 1
        end

        p1[p2] = start * (1 - alpha) + goal * alpha

        if alpha == 1 then
            p1[p2] = goal
            maid:DoCleaning()
        end
    end))

    return maid
end

return Fade
