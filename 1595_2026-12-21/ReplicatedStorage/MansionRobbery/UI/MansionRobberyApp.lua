local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement
local Eyelids = require(script.Parent.Eyelids)
local Subtitle = require(script.Parent.Subtitle)
local App = Roact.PureComponent:extend("App")

function App.init(self)
    self.maid = Maid.new()
end

function App.render(self)
    local t1 = {}

    t1.Eyelids = createElement(Eyelids, {
        pctClosed = self.props.pctClosed
    })
    t1.Subtitle = createElement(Subtitle, {
        text = self.props.dialogueText,
        charPerSecond = self.props.charPerSecond
    })

    return Roact.createFragment(t1)
end

function App.didMount(_)
end

function App.willUnmount(self)
    self.maid:DoCleaning()
end

return RoactRodux.connect(function(state, _)
    return {
        dialogueText = state.dialogueText
    }
end)(App)
