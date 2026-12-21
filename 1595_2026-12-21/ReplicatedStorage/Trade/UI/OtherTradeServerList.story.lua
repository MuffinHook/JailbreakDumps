local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Clan.ClanConsts)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local OtherTradeServerList = require(script.Parent.OtherTradeServerList)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)
    local OtherTradeServerUIData = require(ReplicatedStorage.Trade.Test.OtherTradeServerUIData)

    function App.init(self)
        self.aspectRatio = 1.5
        self.otherTradeServerInfo = OtherTradeServerUIData.otherTradeServerInfo
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement("Frame", {
                Size = UDim2.fromScale(1, 1)
            }, {
                x = Roact.createElement(OtherTradeServerList, {
                    visible = true,
                    otherTradeServerInfo = self.otherTradeServerInfo,
                    onJoinOtherTradeServer = function(p3)
                        print("CLICK.. join server id", p3)
                    end,
                    aspectRatio = self.aspectRatio,
                    size = UDim2.fromScale(1, 1),
                    position = UDim2.fromScale(0.5, 0.5)
                }),
                Aspect = Roact.createElement("UIAspectRatioConstraint", {
                    AspectRatio = self.aspectRatio
                })
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
