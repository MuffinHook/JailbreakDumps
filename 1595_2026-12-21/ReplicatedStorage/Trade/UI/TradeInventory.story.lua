local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local TradeReducerUtils = require(ReplicatedStorage.Trade.TradeReducerUtils)
local TradeUtils = require(ReplicatedStorage.Trade.TradeUtils)
game:GetService("Players")
local EnumSort = require(ReplicatedStorage.Garage.EnumSort)

return function(parent)
    local App = Roact.Component:extend("App")
    local TradeInventory = require(script.Parent.TradeInventory)

    function App.init(self)
        local itemProps = TradeReducerUtils.buildItemProps({
            Id = "a4",
            ItemType = "ItemSkin",
            SkinName = "WhiteMarble"
        })

        itemProps.isOriginalOwner = true
        self.traderMeOfferItems = {
            TradeReducerUtils.buildItemProps({
                Id = "a1",
                ItemType = "VehicleCustomization",
                CategoryName = "Spoiler",
                ItemName = "Deathtrap"
            }),
            TradeReducerUtils.buildItemProps({
                Id = "a2",
                ItemType = "Vehicle",
                Make = "Chiron"
            }),
            TradeReducerUtils.buildItemProps({
                Id = "a3",
                ItemType = "Vehicle",
                Make = "Sloop"
            }),
            itemProps
        }
        self.categories = TradeUtils.getCategories()
        self.category = self.categories[1]
        self:setState({
            sortId = EnumSort.Newest
        })
    end

    local t1 = {}

    for i = 1, 10 do
        table.insert(t1, {
            DisplayName = tostring(i)
        })
    end

    function App.render(self)
        return Roact.createElement(TradeInventory, {
            showChat = true,
            size = UDim2.new(0.75, 0, 0.75, 0),
            position = UDim2.new(0.1, 0, 0, 0),
            items = self.traderMeOfferItems,
            categories = self.categories,
            category = self.category,
            inventoryPlayers = {
                allPlayers = t1,
                selectedPlayer = {
                    DisplayName = "badcc"
                }
            },
            onCardFlipped = function()
                print("card flipped!")
            end,
            sortId = self.state.sortId,
            onSelectSort = function(sortId)
                sortId = if sortId == EnumSort.Newest then EnumSort.Alphabetical else EnumSort.Newest
                self:setState({
                    sortId = sortId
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
