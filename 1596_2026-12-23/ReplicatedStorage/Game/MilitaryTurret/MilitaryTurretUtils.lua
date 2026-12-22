local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerUtils = require(ReplicatedStorage.Game.PlayerUtils)
local Settings = require(ReplicatedStorage.Resource.Settings)
local MilitaryTurretUtils = {}

function MilitaryTurretUtils.shortAngleDist(p1, p2)
    local v1 = (p2 - p1) % 6.283185307179586

    return 2 * v1 % 6.283185307179586 - v1
end

function MilitaryTurretUtils.getNearestNonPolice(p3, p4)
    local v2 = p4 or (1/0)
    local nearestNonPolice

    for _, player in ipairs(Players:GetPlayers()) do
        local team = PlayerUtils.getTeam(player)

        if team and team ~= Settings.Team.Police then
            local rootPart = PlayerUtils.getRootPart(player)

            if rootPart then
                local distance = (rootPart.Position - p3).Magnitude

                if distance < v2 then
                    v2 = distance
                    nearestNonPolice = player
                end
            end
        end
    end

    return nearestNonPolice
end

return MilitaryTurretUtils
