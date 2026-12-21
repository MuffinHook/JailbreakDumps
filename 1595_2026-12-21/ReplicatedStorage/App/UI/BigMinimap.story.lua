local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)
    local BigMinimap = require(script.Parent.BigMinimap)

    function App.init(self)
        self.worldPosition, self.updateWorldPosition = Roact.createBinding(Vector3.new(2567, 0, 89))
        self.worldDirection, self.updateWorldDirection = Roact.createBinding(Vector3.new(1, 0, 1).Unit)
        self.points = {
            {
                name = "badcc",
                flash = false,
                part = workspace.Teams.Police_Military,
                color = Color3.new(1, 0, 0)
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

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(BigMinimap, {
                mapImageId = 8795797298,
                mapWorldWidth = 7168,
                mapWorldHeight = 7168,
                mapWorldCenterX = -16,
                mapWorldCenterY = 1536,
                mapImageWidth = 1024,
                mapImageHeight = 1024,
                worldPosition = self.worldPosition,
                worldDirection = self.worldDirection,
                points = self.points,
                numPoints = #self.points,
                labels = t1,
                size = UDim2.new(1, 0, 0.75, 0),
                color = Color3.new(1, 0, 0),
                onSetWaypoint = function(waypoint)
                    self:setState({
                        waypoint = waypoint
                    })
                end
            })
        })
    end

    function App.willUnmount(_)
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
