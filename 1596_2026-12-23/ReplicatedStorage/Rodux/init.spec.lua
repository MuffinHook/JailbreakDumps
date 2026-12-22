return function()
    describe("Rodux", function()
        it("should load", function()
            local Parent = require(script.Parent)

            expect(Parent.Store).to.be.ok()
        end)
    end)
end
