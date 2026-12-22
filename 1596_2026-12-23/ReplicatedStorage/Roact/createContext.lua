local Symbol = require(script.Parent.Symbol)
local createFragment = require(script.Parent.createFragment)
local createSignal = require(script.Parent.createSignal)
local Children = require(script.Parent.PropMarkers.Children)
local Component = require(script.Parent.Component)

local function createContextEntry(value)
    return {
        value = value,
        onUpdate = createSignal()
    }
end

local function createProvider(p1)
    local Provider = Component:extend("Provider")

    function Provider.init(self, p3)
        self.contextEntry = {
            value = p3.value,
            onUpdate = createSignal()
        }
        self:__addContext(p1.key, self.contextEntry)
    end

    function Provider.willUpdate(self, nextProps)
        if nextProps.value ~= self.props.value then
            self.contextEntry.value = nextProps.value
        end
    end

    function Provider.didUpdate(self, prevProps)
        if prevProps.value ~= self.props.value then
            self.contextEntry.onUpdate:fire(self.props.value)
        end
    end

    function Provider.render(self)
        return createFragment(self.props[Children])
    end

    return Provider
end

local function createConsumer(p7)
    local Consumer = Component:extend("Consumer")

    function Consumer.validateProps(self)
        if type(self.render) ~= "function" then
            return false, "Consumer expects a `render` function"
        end

        return true
    end

    function Consumer.init(self, _)
        self.contextEntry = self:__getContext(p7.key)
    end

    function Consumer.render(self)
        local v1 = if self.contextEntry ~= nil then self.contextEntry.value else p7.defaultValue

        return self.props.render(v1)
    end

    function Consumer.didUpdate(self)
        if self.contextEntry ~= nil then
            self.lastValue = self.contextEntry.value
        end
    end

    function Consumer.didMount(self)
        if self.contextEntry ~= nil then
            self.disconnect = self.contextEntry.onUpdate:subscribe(function(p14)
                if p14 ~= self.lastValue then
                    self:setState({})
                end
            end)
        end
    end

    function Consumer.willUnmount(self)
        if self.disconnect ~= nil then
            self.disconnect()
            self.disconnect = nil
        end
    end

    return Consumer
end

local t1 = {}

t1.__index = t1

function t1.new(defaultValue)
    return (setmetatable({
        defaultValue = defaultValue,
        key = Symbol.named("ContextKey")
    }, t1))
end

function t1.__tostring(_)
    return "RoactContext"
end

local function createContext(defaultValue)
    local v2 = t1.new(defaultValue)

    return {
        Provider = createProvider(v2),
        Consumer = createConsumer(v2)
    }
end

return createContext
