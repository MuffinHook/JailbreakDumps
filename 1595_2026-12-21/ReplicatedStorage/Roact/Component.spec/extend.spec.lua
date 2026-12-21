return function()
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)

    it("should be extendable", function()
        local TheSenate = Component:extend("The Senate")

        expect(TheSenate).to.be.ok()
        expect(Type.of(TheSenate)).to.equal(Type.StatefulComponentClass)
    end)
    it("should prevent extending a user component", function()
        local Sheev = Component:extend("Sheev")

        expect(function()
            Sheev:extend("Frank")
        end).to.throw()
    end)
    it("should use a given name", function()
        local str = tostring((Component:extend("FooBar")))

        expect(str).to.be.a("string")
        expect(str:find("FooBar")).to.be.ok()
    end)
end
