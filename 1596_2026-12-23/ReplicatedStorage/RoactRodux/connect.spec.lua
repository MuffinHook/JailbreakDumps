return function()
    local connect = require(script.Parent.connect)
    local StoreProvider = require(script.Parent.StoreProvider)
    local Roact = require(script.Parent.Parent.Roact)
    local Rodux = require(script.Parent.Parent.Rodux)

    local function noop()
        return nil
    end

    local function NoopComponent()
        return nil
    end

    local function countReducer(p1, p2)
        p1 = p1 or 0

        if p2.type == "increment" then
            return p1 + 1
        end

        return p1
    end

    local reducer = Rodux.combineReducers({
        count = countReducer
    })

    describe("Argument validation", function()
        it("should accept no arguments", function()
            connect()
        end)
        it("should accept one function", function()
            connect(noop)
        end)
        it("should accept two functions", function()
            connect(noop, noop)
        end)
        it("should accept only the second function", function()
            connect(nil, function()
            end)
        end)
        it("should accept one table of action creators", function()
            connect(nil, {
                foo = function()
                end
            })
        end)
        it("should throw if not passed a component", function()
            local function v1(_)
                return {}
            end

            expect(function()
                connect(v1)(nil)
            end).to.throw()
        end)
    end)
    it("should throw if not mounted under a StoreProvider", function()
        local v2 = connect()(NoopComponent)

        expect(function()
            Roact.mount(Roact.createElement(v2))
        end).to.throw()
    end)
    it("should accept a higher-order function mapStateToProps", function()
        local function mapStateToProps()
            return function(p4)
                return {
                    count = p4.count
                }
            end
        end

        local v3 = connect(mapStateToProps)(NoopComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v3)
        })
        local handle = Roact.mount(element)

        Roact.unmount(handle)
    end)
    it("should not accept a higher-order mapStateToProps that returns a non-table value", function()
        local function mapStateToProps()
            return function(_)
                return "nope"
            end
        end

        local v4 = connect(mapStateToProps)(NoopComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v4)
        })

        expect(function()
            Roact.mount(element)
        end).to.throw()
    end)
    it("should not accept a mapStateToProps that returns a non-table value", function()
        local function mapStateToProps()
            return "nah"
        end

        local v5 = connect(mapStateToProps)(NoopComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v5)
        })

        expect(function()
            Roact.mount(element)
        end).to.throw()
    end)
    it("should abort renders when mapStateToProps returns the same data", function()
        local function mapStateToProps(p6)
            return {
                count = p6.count
            }
        end

        local n1 = 0

        local function SomeComponent(_)
            n1 += 1
        end

        local v6 = connect(mapStateToProps)(SomeComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v6)
        })
        local handle = Roact.mount(element)

        expect(n1).to.equal(1)
        store:dispatch({
            type = "an unknown action"
        })
        store:flush()
        expect(n1).to.equal(1)
        store:dispatch({
            type = "increment"
        })
        store:flush()
        expect(n1).to.equal(2)
        Roact.unmount(handle)
    end)
    it("should only call mapDispatchToProps once and never re-render if no mapStateToProps was passed", function()
        local n2 = 0

        local function v8(callback)
            n2 += 1

            return {
                increment = function()
                    return callback({
                        type = "increment"
                    })
                end
            }
        end

        local n3 = 0

        local function SomeComponent(_)
            n3 += 1
        end

        local v7 = connect(nil, v8)(SomeComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v7)
        })
        local handle = Roact.mount(element)

        expect(n2).to.equal(1)
        expect(n3).to.equal(1)
        store:dispatch({
            type = "an unknown action"
        })
        store:flush()
        expect(n2).to.equal(1)
        expect(n3).to.equal(1)
        store:dispatch({
            type = "increment"
        })
        store:flush()
        expect(n2).to.equal(1)
        expect(n3).to.equal(1)
        Roact.unmount(handle)
    end)
    it("should dispatch the action using a table of action creators", function()
        local t1 = {
            increment = function()
                return {
                    type = "increment"
                }
            end
        }

        local function SomeComponent(p9)
            p9.increment()
        end

        local v9 = connect(nil, t1)(SomeComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v9)
        })
        local handle = Roact.mount(element)

        store.changed:connect(function(newState)
            expect(newState.count).to.equal(1)
        end)
        Roact.unmount(handle)
    end)
    it("should return result values from the dispatch passed to mapDispatchToProps", function()
        local function reducer()
            return 0
        end

        local function fiveThunk()
            return 5
        end

        local dispatch

        local function SomeComponent(p10)
            dispatch = p10.dispatch
        end

        local function mapDispatchToProps(dispatch)
            return {
                dispatch = dispatch
            }
        end

        local v10 = connect(nil, mapDispatchToProps)(SomeComponent)
        local store = Rodux.Store.new(reducer, nil, { Rodux.thunkMiddleware })
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            someComponent = Roact.createElement(v10)
        })
        local handle = Roact.mount(element)

        expect(dispatch).to.be.a("function")
        expect(dispatch(fiveThunk)).to.equal(5)
        Roact.unmount(handle)
    end)
    it("should allow fields to be assigned on connected components", function()
        local function mapStateToProps(p11)
            return {
                count = p11.count
            }
        end

        local v11 = connect(mapStateToProps)(NoopComponent)

        expect(function()
            v11.SomeEnum = {
                Value = 1
            }
        end).never.to.throw()
        expect(v11.SomeEnum).to.be.ok()
        expect(v11.SomeEnum.Value).to.equal(1)
    end)
    it("should never pass the store and innerProps to `mapStateToProps`", function()
        local somePropName = {}
        local v12

        local function mapStateToProps(p12, p13)
            v12 = p13
            expect(p13.store).to.equal(nil)
            expect(p13.innerProps).to.equal(nil)
            expect(p13.somePropName).to.equal(somePropName)

            return {
                count = p12.count
            }
        end

        local v13 = connect(mapStateToProps)(NoopComponent)
        local store = Rodux.Store.new(reducer)
        local element = Roact.createElement(StoreProvider, {
            store = store
        }, {
            parent = Roact.createElement(v13, {
                somePropName = somePropName
            })
        })
        local handle = Roact.mount(element)

        store:dispatch({
            type = "increment"
        })
        store:flush()
        expect(v12.store).to.equal(nil)
        expect(v12.innerProps).to.equal(nil)
        expect(v12.somePropName).to.equal(somePropName)
        Roact.unmount(handle)
    end)
end
