local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.EzUi.Dictionary)
local MinimapService = require(script.Parent.MinimapService)
local OnboardTutorialService = {}

local function getRobberyMarkerForName(name: string)
    for _, robberyMarker in (CollectionService:GetTagged("RobberyMarker")) do
        if robberyMarker.Name == name then
            return robberyMarker
        end
    end

    return nil
end

function OnboardTutorialService.init()
    task.spawn(function()
        local SetRobberyWaypointRemote = ReplicatedStorage.App:WaitForChild("SetRobberyWaypointRemote")
        local n1 = 0

        SetRobberyWaypointRemote.OnClientEvent:Connect(function(p1)
            local v1 = n1 + 1

            n1 = v1

            local part

            repeat
                local v2 = false
                local markerName = p1.markerName
                local current = CollectionService
                local tag = "RobberyMarker"
                local Tagged = current:GetTagged(tag)
                local Tagged2, v3, v4

                for _, v5 in Tagged do
                    if v5.Name == markerName then
                        part = v5

                        if part then
                            MinimapService.addWaypoint(Dictionary.merge(p1, {
                                part = part
                            }))
                            v2 = true
                        else
                            warn("No part found for marker name", p1.markerName)
                            task.wait(1)
                        end

                        if not v2 and n1 == v1 then
                            --[[ unverified: irreducible region — fallback structurer emitted blocks [1] ]]
                            v2 = false
                            markerName = p1.markerName
                            current = CollectionService
                            tag = "RobberyMarker"
                            Tagged = current:GetTagged(tag)
                            Tagged2 = Tagged
                            v3 = nil
                            v4 = nil
                            --[[ end unverified ]]
                        end

                        return
                    end
                end

                part = nil

                if part then
                    MinimapService.addWaypoint(Dictionary.merge(p1, {
                        part = part
                    }))
                    v2 = true
                else
                    warn("No part found for marker name", p1.markerName)
                    task.wait(1)
                end
            until v2 or n1 ~= v1
        end)
    end)
end

return OnboardTutorialService
