local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Maid = require(ReplicatedStorage.Std.Maid)
local WindowGroup = {}

WindowGroup.__index = WindowGroup

function WindowGroup.new()
    local self = {}

    setmetatable(self, WindowGroup)
    self._maid = Maid.new()
    self._listWindow = {}
    self._maid:GiveTask(function()
        for _, window in ipairs(self._listWindow) do
            window:Destroy()
        end

        self._listWindow = nil
    end)

    return self
end

function WindowGroup.Add(self, p3)
    assert(p3.__ClassName == "Window")

    for _, window in ipairs(self._listWindow) do
        if p3 == window then
            error("Window already exists in group.")
        end
    end

    table.insert(self._listWindow, p3)
    p3._beforeOpenFun = function()
        for _, window in ipairs(self._listWindow) do
            if window ~= p3 and window:IsOpen() then
                window:Close()
            end
        end
    end
end

function WindowGroup.Destroy(self)
    assert(self._maid)

    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return WindowGroup
