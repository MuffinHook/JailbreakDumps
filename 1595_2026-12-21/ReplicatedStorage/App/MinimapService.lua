local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Dictionary = require(ReplicatedStorage.Std.Dictionary)
local Roact = require(ReplicatedStorage.Roact)
local waitForChild = require(ReplicatedStorage.Std.waitForChild)
local MinimapConsts = require(ReplicatedStorage.App.MinimapConsts)
local store = require(ReplicatedStorage.App.store)
local MinimapService = {}

MinimapService.mapImageColor3, MinimapService.updateMapImageColor3 = Roact.createBinding(Color3.new(1, 1, 1))
MinimapService.mapWorldPosition, MinimapService.mapUpdateWorldPosition = Roact.createBinding(Vector3.new(0, 0, 0))
MinimapService.mapWorldDirection, MinimapService.mapUpdateWorldDirection = Roact.createBinding(Vector3.new(1, 0, 1).Unit)

function MinimapService.init()
    waitForChild(ReplicatedStorage, MinimapConsts.ADD_WAYPOINT_REMOTE_NAME):andThen(function(addWaypointRemote)
        addWaypointRemote.OnClientEvent:Connect(MinimapService.addWaypoint)
        MinimapService._addWaypointRemote = addWaypointRemote
    end)
    waitForChild(ReplicatedStorage, MinimapConsts.REMOVE_WAYPOINT_REMOTE_NAME):andThen(function(remote)
        remote.OnClientEvent:Connect(MinimapService.removeWaypointByName)
    end)
end

function MinimapService.add(point)
    assert(point.name ~= nil, "minimap point missing unique name")
    store:dispatch({
        type = "addMinimapPoint",
        point = point
    })

    return function()
        store:dispatch({
            type = "removeMinimapPoint",
            name = point.name
        })
    end
end

function MinimapService.addCircle(circle)
    assert(circle.name ~= nil, "minimap circle missing unique name")
    store:dispatch({
        type = "addMinimapCircle",
        circle = circle
    })

    return function()
        store:dispatch({
            type = "removeMinimapCircle",
            name = circle.name
        })
    end
end

function MinimapService.addWaypoint(waypoint)
    store:dispatch(Dictionary.merge({
        type = "addWaypoint"
    }, waypoint))

    return function()
        return MinimapService.removeWaypointByName(waypoint.name)
    end
end

function MinimapService.removeWaypointByName(name)
    store:dispatch({
        type = "removeWaypointByName",
        name = name
    })
end

return MinimapService
