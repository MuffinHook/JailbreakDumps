return function()
    local createReducer = require(script.Parent.createReducer)

    it("should handle actions", function()
        local reducer = createReducer({
            a = 0,
            b = 0
        }, {
            a = function(state, _)
                return {
                    a = state.a + 1,
                    b = state.b
                }
            end,
            b = function(state, _)
                return {
                    a = state.a,
                    b = state.b + 2
                }
            end
        })
        local v1 = reducer({
            a = 0,
            b = 0
        }, {
            type = "a"
        })

        expect(v1.a).to.equal(1)

        local v2 = reducer(v1, {
            type = "b"
        })

        expect(v2.b).to.equal(2)
    end)
    it("should return the initial state if the state is nil", function()
        local v3 = createReducer({
            a = 0,
            b = 0
        }, {})(nil, {})

        expect(v3).to.be.ok()
        expect(v3.a).to.equal(0)
        expect(v3.b).to.equal(0)
    end)
    it("should still run action handlers if the state is nil", function()
        local n1 = 0
        local reducer = createReducer(0, {
            foo = function(_, _)
                n1 += 1

                return nil
            end
        })

        expect(n1).to.equal(0)

        local v4 = reducer(nil, {
            type = "foo"
        })

        expect(n1).to.equal(1)
        expect(v4).to.equal(nil)

        local v5 = reducer(v4, {
            type = "foo"
        })

        expect(n1).to.equal(2)
        expect(v5).to.equal(nil)
    end)
    it("should return the same state if the action is not handled", function()
        local t1 = {
            a = 0,
            b = 0
        }
        local v6 = createReducer(t1, {
            a = function(state, _)
                return {
                    a = state.a + 1,
                    b = state.b
                }
            end,
            b = function(state, _)
                return {
                    a = state.a,
                    b = state.b + 2
                }
            end
        })(t1, {
            type = "c"
        })

        expect(v6).to.equal(t1)
    end)
end
