local RunService = game:GetService("RunService")
local Shared = script:WaitForChild("Shared")
local Util = require(Shared:WaitForChild("Util"))

if RunService:IsClient() == false then
    error("[Cmdr] Server scripts cannot require the client library. Please require the server library from the server to use Cmdr in your own code.")
end

local self = setmetatable({
    Enabled = true,
    MashToEnable = false,
    ActivationUnlocksMouse = false,
    HideOnLostFocus = true,
    PlaceName = "Cmdr",
    ReplicatedRoot = script,
    RemoteFunction = script:WaitForChild("CmdrFunction"),
    RemoteEvent = script:WaitForChild("CmdrEvent"),
    ActivationKeys = {
        [Enum.KeyCode.F2] = true
    },
    Util = Util,
    Events = {}
}, {
    __index = function(t1, key)
        local dispatcher = t1.Dispatcher[key]

        if dispatcher and type(dispatcher) == "function" then
            return function(_, ...)
                return dispatcher(t1.Dispatcher, ...)
            end
        end
    end
})

self.Registry = require(Shared.Registry)(self)
self.Dispatcher = require(Shared.Dispatcher)(self)

local v1 = require(script.CmdrInterface)(self)

function self.SetActivationKeys(p2: table, activationKeys: table)
    p2.ActivationKeys = Util.MakeDictionary(activationKeys)
end

function self.SetPlaceName(p3: table, placeName: string)
    p3.PlaceName = placeName
    v1.Window:UpdateLabel()
end

function self.SetEnabled(self: table, enabled: boolean)
    self.Enabled = enabled
end

function self.SetActivationUnlocksMouse(p5: table, activationUnlocksMouse: boolean)
    p5.ActivationUnlocksMouse = activationUnlocksMouse
end

function self.Show(p6)
    if p6.Enabled then
        v1.Window:Show()
    end
end

function self.Hide(self)
    v1.Window:Hide()
end

function self.Toggle(self)
    if not self.Enabled then
        self:Hide()
    else
        v1.Window:SetVisible(not v1.Window:IsVisible())
    end
end

function self.SetMashToEnable(self: table, mashToEnable: boolean)
    self.MashToEnable = mashToEnable

    if mashToEnable then
        self:SetEnabled(false)
    end
end

function self.SetHideOnLostFocus(p10: table, hideOnLostFocus: boolean)
    p10.HideOnLostFocus = hideOnLostFocus
end

function self.HandleEvent(p11: table, p12: string, event: (...any) -> ...any)
    p11.Events[p12] = event
end

if RunService:IsServer() == false then
    task.delay(1, function()
        self.Registry:RegisterTypesIn(script:WaitForChild("Types"))
        self.Registry:RegisterCommandsIn(script:WaitForChild("Commands"))
    end)
end

self.RemoteEvent.OnClientEvent:Connect(function(p13, ...)
    if self.Events[p13] then
        self.Events[p13](...)
    end
end)
require(script.DefaultEventHandlers)(self)

return self
