local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local Maid = require(ReplicatedStorage.Std.Maid)
local Window = {}

Window.__ClassName = "Window"
Window.__index = Window

function Window.new()
    local self = {}

    setmetatable(self, Window)
    self._maid = Maid.new()
    self._isOpen = false
    self._beforeOpenFun = nil

    return self
end

function Window.GetOnOpenedSignal(self)
    if not self._onOpened then
        self._onOpened = Signal.new()
        self._maid:GiveTask(self._onOpened)
    end

    return self._onOpened
end

function Window.GetOnClosedSignal(self)
    if not self._onClosed then
        self._onClosed = Signal.new()
        self._maid:GiveTask(self._onClosed)
    end

    return self._onClosed
end

function Window.Open(self)
    assert(not self._isOpen)
    self._isOpen = true

    if self._beforeOpenFun then
        self:_beforeOpenFun()
    end

    if self._onOpened then
        self._onOpened:Fire()
    end
end

function Window.Close(self)
    assert(self._isOpen)
    self._isOpen = false

    if self._onClosed then
        self._onClosed:Fire()
    end
end

function Window.IsOpen(self)
    return self._isOpen
end

function Window.Destroy(self)
    assert(self._maid)

    if self:IsOpen() then
        self:Close()
    end

    local _maid = self._maid

    self._maid = nil
    _maid:Destroy()
end

return Window
