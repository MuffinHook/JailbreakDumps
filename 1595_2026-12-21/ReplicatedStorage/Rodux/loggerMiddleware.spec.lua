return function()
    local Store = require(script.Parent.Store)
    local loggerMiddleware = require(script.Parent.loggerMiddleware)

    it("should print whenever an action is dispatched", function()
        local n1 = 0
        local v1

        local function reducer(state, _)
            return state
        end

        local store = Store.new(reducer, {
            fooValue = 12345,
            barValue = {
                bazValue = "hiBaz"
            }
        }, { loggerMiddleware.middleware })

        loggerMiddleware.outputFunction = function(p2)
            n1 += 1
            v1 = p2
        end
        store:dispatch({
            type = "testActionType"
        })
        expect(n1).to.equal(1)
        expect(v1:find("testActionType")).to.be.ok()
        expect(v1:find("fooValue")).to.be.ok()
        expect(v1:find("12345")).to.be.ok()
        expect(v1:find("barValue")).to.be.ok()
        expect(v1:find("bazValue")).to.be.ok()
        expect(v1:find("hiBaz")).to.be.ok()
        loggerMiddleware.outputFunction = print
    end)
end
