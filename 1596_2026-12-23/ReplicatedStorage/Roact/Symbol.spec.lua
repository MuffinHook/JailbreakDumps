return function()
    local Symbol = require(script.Parent.Symbol)

    describe("named", function()
        it("should give an opaque object", function()
            local foo = Symbol.named("foo")

            expect(foo).to.be.a("userdata")
        end)
        it("should coerce to the given name", function()
            local v1 = tostring((Symbol.named("foo"))):find("foo")

            expect(v1).to.be.ok()
        end)
        it("should be unique when constructed", function()
            local abc = Symbol.named("abc")
            local abc2 = Symbol.named("abc")

            expect(abc).never.to.equal(abc2)
        end)
    end)
end
