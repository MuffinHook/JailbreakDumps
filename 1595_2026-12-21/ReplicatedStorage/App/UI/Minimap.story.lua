local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)

return function(parent)
    local App = Roact.Component:extend("App")
    require(ReplicatedStorage.App.store)
    local Minimap = require(script.Parent.Minimap)

    function App.init(self)
        self:setState({
            waypoint = Vector3.new(0, 0, 0)
        })
        self.worldPosition, self.updateWorldPosition = Roact.createBinding(Vector3.new(567, 0, 89))
        self.worldDirection, self.updateWorldDirection = Roact.createBinding(Vector3.new(1, 0, 1).Unit)
        self.points = {
            {
                name = "badcc",
                flash = false,
                part = workspace.Teams.Police_Military,
                color = Color3.new(1, 0, 0)
            },
            {
                name = "x",
                position = Vector3.new(0, 0, 0),
                worldRadius = 4000
            }
        }
    end

    local t1 = {
        {
            title = "CITY",
            position = Vector3.new(20.82, 17.42, 1063.76)
        },
        {
            title = "Bank",
            imageId = 4643749317,
            position = Vector3.new(500, 0, -250),
            markerColor = Color3.new(1, 0, 0)
        }
    }
    local t2 = {
        {
            name = "battleRoyale",
            transparency = 0.3,
            worldPositionBinding = Roact.createBinding(Vector3.new(900, 0, 900)),
            worldRadiusBinding = Roact.createBinding(2048),
            color = Color3.fromRGB(155, 31, 232)
        }
    }

    function App.render(self)
        return Roact.createElement(Minimap, {
            mapImageId = 86921803889926,
            mapWorldWidth = 9984,
            mapWorldHeight = 9984,
            mapWorldCenterX = 169,
            mapWorldCenterY = -1550,
            mapImageWidth = 1024,
            mapImageHeight = 1024,
            worldPosition = self.worldPosition,
            worldDirection = self.worldDirection,
            points = self.points,
            numPoints = #self.points,
            labels = t1,
            circles = t2,
            waypoint = self.state.waypoint,
            color = Color3.new(1, 0, 0),
            onSetWaypoint = function(waypoint)
                self:setState({
                    waypoint = waypoint
                })
            end
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
