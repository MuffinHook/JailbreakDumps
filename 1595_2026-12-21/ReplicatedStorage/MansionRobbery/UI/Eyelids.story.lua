local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)

local function f(p1: number)
    if p1 / 2 % 1 < 0.5 then
        return p1 % 1
    end

    return 1 - p1 % 1
end

return function(parent)
    local App = Roact.Component:extend("App")
    local Eyelids = require(script.Parent.Eyelids)

    function App.init(self)
        self.pctClosed, self.updatePctClosed = Roact.createBinding(1)
        self.maid = Maid.new()
    end

    function App.didMount(self)
        self.maid:GiveTask(RunService.Heartbeat:Connect(function()
            local now = os.clock()
            local v1 = if now / 2 % 1 < 0.5 then now % 1 else 1 - now % 1

            self.updatePctClosed(TweenService:GetValue(v1, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut))
        end))
    end

    function App.willUnmount(self)
        self.maid:DoCleaning()
    end

    function App.render(self)
        return Roact.createElement(Eyelids, {
            pctClosed = self.pctClosed
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
