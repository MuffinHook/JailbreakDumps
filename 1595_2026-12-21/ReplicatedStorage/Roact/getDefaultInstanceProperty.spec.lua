return function()
    local getDefaultInstanceProperty = require(script.Parent.getDefaultInstanceProperty)

    it("should get default name string values", function()
        local _, Name = getDefaultInstanceProperty("StringValue", "Name")

        expect(Name).to.equal("Value")
    end)
    it("should get default empty string values", function()
        local _, Value = getDefaultInstanceProperty("StringValue", "Value")

        expect(Value).to.equal("")
    end)
    it("should get default number values", function()
        local _, Value = getDefaultInstanceProperty("IntValue", "Value")

        expect(Value).to.equal(0)
    end)
    it("should get nil default values", function()
        local _, Value = getDefaultInstanceProperty("ObjectValue", "Value")

        expect(Value).to.equal(nil)
    end)
    it("should get bool default values", function()
        local _, Value = getDefaultInstanceProperty("BoolValue", "Value")

        expect(Value).to.equal(false)
    end)
end
