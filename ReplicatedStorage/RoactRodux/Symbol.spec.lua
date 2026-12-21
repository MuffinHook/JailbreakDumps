return function()
    local Symbol = require(script.Parent.Symbol)

    describe("named", function()
        it("should give an opaque object", function()
            local foo = Symbol.named("foo")

            expect(foo).to.be.a("userdata")
        end)
        it("should coerce to the given name", function()
            local foo = Symbol.named("foo")

            expect(tostring(foo):find("foo")).to.be.ok()
        end)
        it("should be unique when constructed", function()
            local abc = Symbol.named("abc")
            local abc2 = Symbol.named("abc")

            expect(abc).never.to.equal(abc2)
        end)
    end)
    describe("unnamed", function()
        it("should give an opaque object", function()
            local v1 = Symbol.unnamed()

            expect(v1).to.be.a("userdata")
        end)
        it("should coerce to some string", function()
            local v2 = Symbol.unnamed()

            expect((tostring(v2))).to.be.a("string")
        end)
        it("should be unique when constructed", function()
            local v3 = Symbol.unnamed()
            local v4 = Symbol.unnamed()

            expect(v3).never.to.equal(v4)
        end)
    end)
end
