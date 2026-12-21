return function()
    local Store = require(script.Parent.Store)
    local thunkMiddleware = require(script.Parent.thunkMiddleware)

    it("should dispatch thunks", function()
        local function reducer(state, _)
            return state
        end

        local store = Store.new(reducer, {}, { thunkMiddleware })
        local n1 = 0

        store:dispatch(function(_)
            n1 += 1
        end)
        expect(n1).to.equal(1)
    end)
    it("should allow normal actions to pass through", function()
        local n2 = 0

        local function reducer(state, _)
            n2 += 1

            return state
        end

        Store.new(reducer, {}, { thunkMiddleware }):dispatch({
            type = "test"
        })
        expect(n2).to.equal(2)
    end)
    it("should return the value from the thunk", function()
        local function reducer(state, _)
            return state
        end

        local v1 = Store.new(reducer, {}, { thunkMiddleware }):dispatch(function(_)
            return "test"
        end)

        expect(v1).to.equal("test")
    end)
    it("should report errors captured in thunks via the provided error reporter", function()
        local v2, v3, v4
        local t1 = {
            reportReducerError = function(p6, p7, p8)
                v2 = p6
                v3 = p7
                v4 = p8
            end
        }

        local function reducer(state, _)
            return state
        end

        local store = Store.new(reducer, {
            Value = 1
        }, { thunkMiddleware }, t1)

        local function thunk(_)
            error("thunk failed")
        end

        store:dispatch(thunk)
        expect(v2.Value).to.equal(1)
        expect(v3).to.equal(thunk)
        expect(v4.message).to.equal("Caught error in thunk")
    end)
    it("should recover and continue to update after a thunk errors", function()
        local v5
        local t2 = {
            reportReducerError = function(_, _, p13)
                v5 = p13
            end
        }

        local function reducer(state, _)
            return state
        end

        local store = Store.new(reducer, {
            Value = 1
        }, { thunkMiddleware }, t2)

        local function errorThunk(_)
            error("thunk failed")
        end

        local v6 = false

        local function safeThunk(_)
            v6 = true
        end

        store:dispatch(errorThunk)
        expect(v5.message).to.equal("Caught error in thunk")
        store:dispatch(safeThunk)
        expect(v6).to.equal(true)
    end)
end
