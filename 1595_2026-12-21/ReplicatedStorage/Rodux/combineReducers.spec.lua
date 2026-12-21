return function()
    local combineReducers = require(script.Parent.combineReducers)

    it("should invoke each sub-reducer for every action", function()
        local n1 = 0
        local n2 = 0

        combineReducers({
            a = function(_, _)
                n1 += 1
            end,
            b = function(_, _)
                n2 += 1
            end
        })({}, {})
        expect(n1).to.equal(1)
        expect(n2).to.equal(1)
    end)
    it("should assign each sub-reducer's value to the new state", function()
        local v1 = combineReducers({
            a = function(state, _)
                return (state or 0) + 1
            end,
            b = function(state, _)
                return (state or 0) + 3
            end
        })({}, {})

        expect(v1.a).to.equal(1)
        expect(v1.b).to.equal(3)
    end)
    it("should not throw when state is nil", function()
        local reducer = combineReducers({
            a = function(state, _)
                return (state or 0) + 1
            end,
            b = function(state, _)
                return (state or 0) + 3
            end
        })

        expect(function()
            reducer(nil, {})
        end).to.never.throw()
    end)
end
