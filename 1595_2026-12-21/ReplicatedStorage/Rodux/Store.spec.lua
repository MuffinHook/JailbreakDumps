return function()
    local Store = require(script.Parent.Store)

    describe("new", function()
        it("should instantiate with a reducer", function()
            local store = Store.new(function(_, _)
                return "hello, world"
            end)

            expect(store).to.be.ok()
            expect(store:getState()).to.equal("hello, world")
            store:destruct()
        end)
        it("should instantiate with a reducer and an initial state", function()
            local store = Store.new(function(state, _)
                return state
            end, "initial state")

            expect(store).to.be.ok()
            expect(store:getState()).to.equal("initial state")
            store:destruct()
        end)
        it("should instantiate with a reducer, initial state, and middlewares", function()
            local store = Store.new(function(state, _)
                return state
            end, "initial state", {})

            expect(store).to.be.ok()
            expect(store:getState()).to.equal("initial state")
            store:destruct()
        end)
        it("should modify the dispatch method when middlewares are passed", function()
            local n1 = 0
            local n2 = 0
            local v1, v2, v3

            local function reducer(state, action)
                if action.type == "test" then
                    return "test state"
                end

                return state
            end

            local function testMiddleware(p5, p6)
                n1 += 1
                v1 = p5
                v2 = p6

                return function(p7)
                    n2 += 1
                    v3 = p7
                    p5(p7)
                end
            end

            local store = Store.new(reducer, "initial state", { testMiddleware })

            expect(n1).to.equal(1)
            expect(n2).to.equal(0)
            expect(v1).to.be.a("function")
            expect(v2).to.equal(store)
            store:dispatch({
                type = "test"
            })
            expect(n1).to.equal(1)
            expect(n2).to.equal(1)
            expect(v3.type).to.equal("test")
            store:flush()
            expect(store:getState()).to.equal("test state")
            store:destruct()
        end)
        it("should execute middleware left-to-right", function()
            local t1 = {}

            local function reducer(state)
                return state
            end

            local function middlewareA(callback, _)
                table.insert(t1, "instantiate a")

                return function(p9)
                    table.insert(t1, "execute a")

                    return callback(p9)
                end
            end

            local function middlewareB(callback, _)
                table.insert(t1, "instantiate b")

                return function(p11)
                    table.insert(t1, "execute b")

                    return callback(p11)
                end
            end

            local store = Store.new(reducer, 5, { middlewareA, middlewareB })

            expect(#t1).to.equal(2)
            expect(t1[1]).to.equal("instantiate b")
            expect(t1[2]).to.equal("instantiate a")
            store:dispatch({
                type = "test"
            })
            expect(#t1).to.equal(4)
            expect(t1[3]).to.equal("execute a")
            expect(t1[4]).to.equal("execute b")
            store:destruct()
        end)
        it("should send an initial action with a 'type' field", function()
            local action
            local n3 = 0
            local store = Store.new(function(state, action2)
                action = action2
                n3 += 1

                return state
            end)

            expect(n3).to.equal(1)
            expect(action).to.be.a("table")
            expect(action.type).to.be.ok()
            store:destruct()
        end)
        it("should report a reducer error thrown when handling the INIT action", function()
            local v4, v5, v6
            local t2 = {
                reportReducerError = function(p12, p13, p14)
                    v4 = p12
                    v5 = p13
                    v6 = p14
                end,
                reportUpdateError = function()
                end
            }
            local store = Store.new(function(_, _)
                error("Z4PH0D")
            end, {
                Value = 1
            }, nil, t2)

            expect(v4.Value).to.equal(1)
            expect(v5.type).to.equal("@@INIT")
            expect(v6.message).to.equal("Caught error in reducer with init")
            expect(string.find(v6.thrownValue, "Z4PH0D")).to.be.ok()
            expect(string.find(v6.thrownValue, script.Name)).to.be.ok()
            store:destruct()
        end)
        it("should report a reducer error thrown when handling a subsequent action", function()
            local v7, v8, v9
            local t3 = {
                reportReducerError = function(p17, p18, p19)
                    v7 = p17
                    v8 = p18
                    v9 = p19
                end,
                reportUpdateError = function()
                end
            }
            local store = Store.new(function(state, action)
                if action.type == "ThrowError" then
                    error("Z4PH0D")
                elseif action.type == "Increment" then
                    return {
                        Value = state.Value + 1
                    }
                end

                return state
            end, {
                Value = 1
            }, nil, t3)

            expect(v7).to.equal(nil)
            expect(v8).to.equal(nil)
            expect(v9).to.equal(nil)
            store:dispatch({
                type = "Increment"
            })
            store:dispatch({
                type = "ThrowError"
            })
            expect(v7.Value).to.equal(2)
            expect(v8.type).to.equal("ThrowError")
            expect(v9.message).to.equal("Caught error in reducer")
            expect(string.find(v9.thrownValue, "Z4PH0D")).to.be.ok()
            expect(string.find(v9.thrownValue, script.Name)).to.be.ok()
            store:destruct()
        end)
    end)
    describe("getState", function()
        it("should get the current state", function()
            local store = Store.new(function(_, _)
                return "foo"
            end)
            local state = store:getState()

            expect(state).to.equal("foo")
            store:destruct()
        end)
        it("should throw errors if triggered during dispatches", function()
            local store

            store = Store.new(function(_, action)
                if action.type ~= "@@INIT" then
                    store:getState()
                end
            end)
            expect(function()
                store:dispatch({
                    type = "SomeAction"
                })
            end).to.throw()
            store:destruct()
        end)
    end)
    describe("dispatch", function()
        it("should be sent through the reducer", function()
            local store = Store.new(function(state, action)
                state = state or "foo"

                if action.type == "act" then
                    return "bar"
                end

                return state
            end)

            expect(store).to.be.ok()
            expect(store:getState()).to.equal("foo")
            store:dispatch({
                type = "act"
            })
            store:flush()
            expect(store:getState()).to.equal("bar")
            store:destruct()
        end)
        it("should trigger the changed event after a flush", function()
            local store = Store.new(function(state, action)
                state = state or 0

                if action.type == "increment" then
                    return state + 1
                end

                return state
            end)
            local n4 = 0

            store.changed:connect(function(newState, oldState)
                expect(oldState).to.equal(0)
                expect(newState).to.equal(1)
                n4 += 1
            end)
            store:dispatch({
                type = "increment"
            })
            store:flush()
            expect(n4).to.equal(1)
            store:destruct()
        end)
        it("should handle actions dispatched within the changed event", function()
            local store = Store.new(function(state, action)
                state = state or {
                    value = 0
                }

                if action.type == "increment" then
                    return {
                        value = state.value + 1
                    }
                end

                if action.type == "decrement" then
                    return {
                        value = state.value - 1
                    }
                end

                return state
            end)
            local n5 = 0

            store.changed:connect(function(newState, oldState)
                expect(newState).never.to.equal(oldState)

                if newState.value > 0 then
                    store:dispatch({
                        type = "decrement"
                    })
                end

                n5 += 1
            end)
            store:dispatch({
                type = "increment"
            })
            store:flush()
            store:flush()
            expect(n5).to.equal(2)
            store:destruct()
        end)
        it("should prevent yielding from changed handler", function()
            local message, thrownValue
            local t4 = {
                reportUpdateError = function(_, _, _, p26)
                    message = p26.message
                    thrownValue = p26.thrownValue
                end,
                reportReducerError = function()
                end
            }
            local n6 = 0
            local n7 = 0
            local store = Store.new(function(state, _)
                state = state or 0

                return state + 1
            end, nil, nil, t4)

            store.changed:connect(function(_, _)
                n6 += 1
                wait()
                n7 += 1
            end)
            store:dispatch({
                type = "increment"
            })
            store:flush()
            expect(n6).to.equal(1)
            expect(n7).to.equal(0)
            expect(message).to.equal("Caught error flushing store updates")
            expect(string.find(thrownValue, script.Name)).to.be.ok()
            expect(string.find(thrownValue, "to yield")).to.be.ok()
            store:destruct()
        end)
        it("should throw if an action is dispatched without a type field", function()
            local store = Store.new(function(state, _)
                return state
            end)

            expect(function()
                store:dispatch({})
            end).to.throw()
            store:destruct()
        end)
        it("should throw if the action is not a function or table", function()
            local store = Store.new(function(state, _)
                return state
            end)

            expect(function()
                store:dispatch(1)
            end).to.throw()
            store:destruct()
        end)
        it("should report an error if the listeners error when flushing", function()
            local v10, v11, v12, v13
            local t5 = {
                reportReducerError = function()
                end,
                reportUpdateError = function(p32, p33, p34, p35)
                    v10 = p32
                    v11 = p33
                    v12 = p34
                    v13 = p35
                end
            }
            local store = Store.new(function(state, action)
                if action.type == "Increment" then
                    return {
                        Value = state.Value + action.amount
                    }
                end

                return state
            end, {
                Value = 1
            }, nil, t5)

            store.changed:connect(function(newState, _)
                if newState.Value == 15 then
                    error("Z4PH0D")
                end
            end)

            local t6 = {
                {
                    type = "Increment",
                    amount = 1
                },
                {
                    type = "Increment",
                    amount = 3
                },
                {
                    type = "Increment",
                    amount = 10
                }
            }

            for _, value in ipairs(t6) do
                store:dispatch(value)
            end

            store:flush()
            expect(v13.message).to.equal("Caught error flushing store updates")
            expect(string.find(v13.thrownValue, script.Name)).to.be.ok()
            expect(v12[1]).to.equal(t6[1])
            expect(v12[2]).to.equal(t6[2])
            expect(v12[3]).to.equal(t6[3])
            expect(v10.Value).to.equal(1)
            expect(v11.Value).to.equal(15)
            store:destruct()
        end)
        it("should throw errors if dispatching while a dispatch is already happening", function()
            local store

            store = Store.new(function(_, action)
                if action.type == "SomeAction" then
                    store:dispatch({
                        type = "MidDispatchAction"
                    })
                end
            end)
            expect(function()
                store:dispatch({
                    type = "SomeAction"
                })
            end).to.throw()
            store:destruct()
        end)
    end)
    describe("flush", function()
        it("should not fire a changed event if there were no dispatches", function()
            local store = Store.new(function()
            end)
            local n8 = 0

            store.changed:connect(function()
                n8 += 1
            end)
            store:flush()
            expect(n8).to.equal(0)
            store:dispatch({
                type = "increment"
            })
            store:flush()
            expect(n8).to.equal(1)
            store:flush()
            expect(n8).to.equal(1)
            store:destruct()
        end)
    end)
end
