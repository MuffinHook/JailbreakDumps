local Roact = require(script.Parent.Parent.Roact)
local shallowEqual = require(script.Parent.shallowEqual)
local join = require(script.Parent.join)
local StoreContext = require(script.Parent.StoreContext)

local function formatMessage(p1, p2)
    return table.concat(p1, "\n"):format(unpack(p2 or {}))
end

local function noop()
    return nil
end

local function makeStateUpdater(store)
    return function(p3, p4, mappedStoreState)
        if mappedStoreState == nil then
            mappedStoreState = p4.mapStateToProps(store:getState(), p3)
        end

        return {
            mappedStoreState = mappedStoreState,
            propsForChild = join(p3, mappedStoreState, p4.mappedStoreDispatch)
        }
    end
end

local function connect(mapStateToProps, p5)
    local traceback = debug.traceback()

    if mapStateToProps ~= nil then
        assert(typeof(mapStateToProps) == "function", "mapStateToProps must be a function or nil!")
    else
        mapStateToProps = noop
    end

    local mapDispatchToProps = typeof(p5)

    if p5 ~= nil then
        assert(
            mapDispatchToProps == "function" or mapDispatchToProps == "table",
            "mapDispatchToProps must be a function, table, or nil!"
        )
    else
        p5 = noop
    end

    return function(p6)
        if p6 == nil then
            local t1 = {
                "connect returns a function that must be passed a component.",
                "Check the connection at:",
                "%s"
            }
            local t2 = { traceback }
            local v4 = table.concat(t1, "\n"):format(unpack(t2 or {}))

            error(v4, 2)
        end

        local v1 = ("RoduxConnection(%s)"):format((tostring(p6)))
        local v2 = Roact.Component:extend(v1)

        function v2.getDerivedStateFromProps(self, props)
            if props.stateUpdater ~= nil then
                return props.stateUpdater(self.innerProps, props)
            end
        end

        function v2.init(self, p9)
            self.store = p9.store

            if self.store == nil then
                local t3 = {
                    "Cannot initialize Roact-Rodux connection without being a descendent of StoreProvider!",
                    "Tried to wrap component %q",
                    "Make sure there is a StoreProvider above this component in the tree."
                }
                local t4 = { (tostring(p6)) }
                local v6 = table.concat(t3, "\n"):format(unpack(t4 or {}))

                error(v6)
            end

            local state = self.store:getState()
            local mapStateToProps2 = mapStateToProps
            local mappedStoreState = mapStateToProps2(state, self.props.innerProps)

            if typeof(mappedStoreState) == "function" then
                mapStateToProps2 = mappedStoreState
                mappedStoreState = mapStateToProps2(state, self.props.innerProps)
            end

            if mappedStoreState ~= nil and typeof(mappedStoreState) ~= "table" then
                local t5 = {
                    "mapStateToProps must either return a table, or return another function that returns a table.",
                    "Instead, it returned %q, which is of type %s."
                }
                local t6 = { tostring(mappedStoreState), (typeof(mappedStoreState)) }
                local v7 = table.concat(t5, "\n"):format(unpack(t6 or {}))

                error(v7)
            end

            local function dispatch(...)
                return self.store:dispatch(...)
            end

            local mappedStoreDispatch

            if mapDispatchToProps == "table" then
                mappedStoreDispatch = {}

                for key, mapDispatchToProps2 in pairs(p5) do
                    assert(typeof(mapDispatchToProps2) == "function", "mapDispatchToProps must contain function values")
                    mappedStoreDispatch[key] = function(...)
                        dispatch(mapDispatchToProps2(...))
                    end
                end
            elseif mapDispatchToProps == "function" then
                mappedStoreDispatch = p5(dispatch)
            end

            local store = self.store

            local function stateUpdater(p3, p4, mappedStoreState)
                if mappedStoreState == nil then
                    mappedStoreState = p4.mapStateToProps(store:getState(), p3)
                end

                return {
                    mappedStoreState = mappedStoreState,
                    propsForChild = join(p3, mappedStoreState, p4.mappedStoreDispatch)
                }
            end

            self.state = {
                propsForChild = nil,
                stateUpdater = stateUpdater,
                mapStateToProps = mapStateToProps2,
                mappedStoreDispatch = mappedStoreDispatch
            }

            local v5 = stateUpdater(self.props.innerProps, self.state, mappedStoreState)

            for key, value in pairs(v5) do
                self.state[key] = value
            end
        end

        function v2.didMount(self)
            local function v8(newState)
                self:setState(function(p11, p12)
                    local v9 = p11.mapStateToProps(newState, p12.innerProps)

                    if shallowEqual(v9, p11.mappedStoreState) then
                        return nil
                    end

                    return p11.stateUpdater(p12.innerProps, p11, v9)
                end)
            end

            local state = self.store:getState()

            self:setState(function(p11, p12)
                local v9 = p11.mapStateToProps(state, p12.innerProps)

                if shallowEqual(v9, p11.mappedStoreState) then
                    return nil
                end

                return p11.stateUpdater(p12.innerProps, p11, v9)
            end)
            self.storeChangedConnection = self.store.changed:connect(v8)
        end

        function v2.willUnmount(self)
            if self.storeChangedConnection then
                self.storeChangedConnection:disconnect()
                self.storeChangedConnection = nil
            end
        end

        function v2.render(self)
            return Roact.createElement(p6, self.state.propsForChild)
        end

        local v3 = Roact.Component:extend(v1)

        function v3.render(p15)
            return Roact.createElement(StoreContext.Consumer, {
                render = function(store)
                    return Roact.createElement(v2, {
                        innerProps = p15.props,
                        store = store
                    })
                end
            })
        end

        return v3
    end
end

return connect
