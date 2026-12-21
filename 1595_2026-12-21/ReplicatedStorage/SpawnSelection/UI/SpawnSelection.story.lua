local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local store = require(ReplicatedStorage.App.store)
    local SpawnSelection = require(script.Parent.SpawnSelection)

    function App.init(self)
        self.worldPosition, self.updateWorldPosition = Roact.createBinding(Vector3.new(0, 0, 0))
        self.worldDirection, self.updateWorldDirection = Roact.createBinding(Vector3.new(1, 0, 1).Unit)
        store:dispatch({
            type = "minimapSetSpawns",
            spawns = {
                {
                    name = "CrimePort",
                    useParachute = true,
                    position = Vector3.new(2428.203, 20.751, -3775.428),
                    backgroundColor = Color3.fromRGB(252, 40, 47),
                    numEnemies = {
                        map = function(_, callback)
                            return callback(2)
                        end
                    }
                },
                {
                    name = "CrimBase",
                    position = Vector3.new(-428.203, 20.751, 1475.428),
                    backgroundColor = Color3.fromRGB(252, 40, 47),
                    numEnemies = {
                        map = function(_, callback)
                            return callback(2)
                        end
                    }
                },
                {
                    name = "Prison",
                    locked = true,
                    useParachute = true,
                    position = Vector3.new(-1315.371, 14.684, -1675.214),
                    markerColor = Color3.new(0, 0, 0),
                    backgroundColor = Color3.fromRGB(253, 123, 49),
                    numEnemies = {
                        map = function(_, callback)
                            return callback(2)
                        end
                    }
                }
            }
        })
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = store
        }, {
            Roact.createElement(SpawnSelection, {
                mapImageId = 11205536277,
                mapWorldWidth = 9984,
                mapWorldHeight = 9984,
                mapWorldCenterX = 169,
                mapWorldCenterY = -1550,
                mapImageWidth = 1024,
                mapImageHeight = 1024,
                square = true,
                worldPosition = self.worldPosition,
                worldDirection = self.worldDirection,
                size = UDim2.new(1, 0, 0.75, 0),
                color = Color3.new(1, 0, 0)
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
