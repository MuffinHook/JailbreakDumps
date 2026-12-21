local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ActionButtonService = require(ReplicatedStorage.ActionButton.ActionButtonService)
local Roact = require(ReplicatedStorage.Roact)
local Maid = require(ReplicatedStorage.Std.Maid)

return function(parent)
    local App = Roact.Component:extend("App")
    local Runtime = require(script.Parent.Runtime)

    function App.init(self)
        self._maid = Maid.new()
        self._maid:GiveTask(ActionButtonService.add({
            primary = true,
            priority = 1000,
            saturateTo = 0,
            useEvery = 5,
            title = "drive",
            image = "rbxassetid://7858765663",
            keyCodes = { Enum.KeyCode.W, Enum.KeyCode.Up },
            onPressed = function()
                print("asdf")

                return true
            end,
            onReleased = function()
            end
        }))
        self._maid:GiveTask(ActionButtonService.add({
            primary = true,
            priority = 700,
            saturateTo = 0,
            title = "brake",
            image = "rbxassetid://7858764373",
            keyCodes = { Enum.KeyCode.S, Enum.KeyCode.Down },
            onPressed = function()
                print("asdf2")
            end,
            onReleased = function()
            end
        }))

        local t1 = {
            priority = 900,
            image = "rbxassetid://4939735995",
            touchIsToggle = true,
            gamepadIsToggle = true,
            keyCodes = { Enum.KeyCode.LeftShift, Enum.KeyCode.RightShift, Enum.KeyCode.ButtonB },
            onPressed = function()
            end,
            onReleased = function()
            end
        }

        self._maid:GiveTask(ActionButtonService.add(t1))

        local t2 = {
            priority = 950,
            image = "rbxassetid://4939759147",
            useEvery = 5,
            allowPassThrough = true,
            keyCodes = { Enum.KeyCode.C, Enum.KeyCode.Z, Enum.KeyCode.ButtonL3 },
            onPressed = function()
                return true
            end
        }

        self._maid:GiveTask(ActionButtonService.add(t2))

        local t3 = {
            priority = 975,
            image = "rbxassetid://4939740172",
            keyCodes = { Enum.KeyCode.F, Enum.KeyCode.ButtonR2 },
            onPressed = function()
            end
        }

        self._maid:GiveTask(ActionButtonService.add(t3))

        local t4 = {
            priority = 650,
            image = "rbxassetid://4970993126",
            keyCodes = { Enum.KeyCode.R },
            onPressed = function()
            end
        }

        self._maid:GiveTask(ActionButtonService.add(t4))
    end

    function App.render(_)
        return Roact.createElement(Runtime, {
            enabled = true,
            DEBUG_forceRadial = true,
            color = Color3.new(1, 0, 0)
        })
    end

    function App.willUnmount(self)
        self._maid:Destroy()
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
