local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Notification = require(ReplicatedStorage.Game.Notification)
local Format = require(ReplicatedStorage.Module.Format)
local MilestoneEffects = {}
local v1, v2

local function getMilestoneId(p1)
    if p1 >= 1000000 then
        return (math.floor(p1 / 1000000))
    end

    if p1 >= 500000 then
        return 0.5
    end

    if p1 >= 100000 then
        return 0.1
    end

    return 0
end

function MilestoneEffects.init(p2)
    v2 = p2
end

local function playEffect(p3)
    if v2 then
        task.spawn(v2, 12)
    end

    local v3 = Format.Currency(p3 * 1000000)

    Notification.new({
        Style = "Gift",
        Text = string.format("You reached %s\nCongratulations!", v3)
    })
end

function MilestoneEffects.cashUpdate(p4: number)
    if v1 == nil then
        v1 = if p4 >= 1000000 then math.floor(p4 / 1000000) else p4 >= 500000 and 0.5 or p4 >= 100000 and 0.1 or 0
    else
        local v4 = if p4 >= 1000000 then math.floor(p4 / 1000000) else p4 >= 500000 and 0.5 or p4 >= 100000 and 0.1 or 0

        if v1 < v4 then
            v1 = v4
            playEffect(v4)
        end
    end
end

function MilestoneEffects.playFireworks(p5: number)
    if v2 then
        task.spawn(v2, p5)
    end
end

return MilestoneEffects
