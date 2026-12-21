local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Interval = require(ReplicatedStorage.Std.Interval)
local Maid = require(ReplicatedStorage.Std.Maid)
local CharacterUtils = require(ReplicatedStorage.Std.CharacterUtils)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local createElement = Roact.createElement
local Keypad = require(ReplicatedStorage.App.UI.Keypad)
local CasinoKeypad = Roact.PureComponent:extend("CasinoKeypad")

CasinoKeypad.defaultProps = {
    expireDistance = 16
}

function CasinoKeypad.init(self)
    self.maid = Maid.new()
end

function CasinoKeypad.render(self)
    if not self.props.keypadVisible then
        return
    end

    return createElement(Keypad, {
        title = "Search around the room...",
        size = UDim2.new(0.5, 0, 0.5, 0),
        onSubmit = function(...)
            self.props.keypadCallback(...)
            self.props.onClickClose()
        end,
        onClickClose = self.props.onClickClose
    })
end

function CasinoKeypad.didUpdate(self, prevProps)
    if self.props.keypadVisible ~= prevProps.keypadVisible then
        if self.props.keypadVisible then
            if self.props.expireDistance then
                local rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

                if rootPart then
                    local Position = rootPart.Position

                    self.maid.expireDistCheck = Interval.every(1):Connect(function()
                        rootPart = CharacterUtils.getRootPart(Players.LocalPlayer.Character)

                        if not rootPart or (rootPart.Position - Position).Magnitude > self.props.expireDistance then
                            self.props.onClickClose()
                        end
                    end)
                end
            end
        else
            self.maid.expireDistCheck = nil
        end
    end
end

function CasinoKeypad.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        keypadVisible = state.casinoKeypadVisible,
        keypadCallback = state.casinoKeypadCallback
    }
end, function(dispatch)
    return {
        onClickClose = function()
            dispatch({
                type = "setCasinoKeypadVisible",
                visible = false
            })
        end
    }
end)(CasinoKeypad)
