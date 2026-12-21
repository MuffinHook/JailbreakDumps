local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Audio = require(ReplicatedStorage.Std.Audio)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local PortalBase = require(script.Parent.PortalBase)
local PortalSaves = Roact.PureComponent:extend("PortalSaves")

function PortalSaves.render(self)
    local metadata = {}
    local seen = {}

    for _, value in ipairs(self.props.receipt) do
        seen[value.name] = true
    end

    for i = 1, #self.props.items do
        local item = self.props.items[i]
        local save = self.props.saves[item.name]

        metadata[i] = {
            selected = seen[item.name],
            filled = save ~= nil,
            getInstCompare = save,
            getInst = save and function()
                return item.getInstForSelection(save)
            end,
            onSelect = function()
                if item.available then
                    self.props.onSelectItem(item)
                end
            end
        }
    end

    return createElement(PortalBase, {
        title = "SAVES",
        colsPerRow = 5,
        rowsPerPage = 2,
        items = self.props.items,
        metadata = metadata,
        sortId = self.props.sortId,
        cornerPixel = self.props.cornerPixel,
        portalRatio = self.props.portalRatio,
        paddingRatio = self.props.paddingRatio,
        onSelectSort = self.props.onSelectSort
    })
end

return RoactRodux.connect(function(state, _)
    return {
        receipt = state.garageReceipt
    }
end, function(dispatch)
    return {
        onSelectItem = function(p3)
            if Players.LocalPlayer.PlayerGui then
                Audio.ObjectLocal(Players.LocalPlayer.PlayerGui, 6105461542, {
                    Volume = 0.25
                })
            end

            dispatch({
                type = "addReceiptItem",
                category = "Saves",
                categoryTitle = "Save",
                name = p3.name,
                title = p3.title,
                filled = p3.filled
            })
        end
    }
end)(PortalSaves)
