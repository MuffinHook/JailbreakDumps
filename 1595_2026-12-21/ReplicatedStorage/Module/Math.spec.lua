return function()
    local Math = require(script.parent.Math)

    describe("isNaN", function()
        it("should identify numbers", function()
            local v1 = Math.IsNaN(1)

            expect(v1).to.equal(false)
        end)
        it("should identify non-numbers", function()
            local v2 = Math.IsNaN((0/0))

            expect(v2).to.equal(true)
        end)
    end)
end
