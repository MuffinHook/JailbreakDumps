return function()
    local Component = require(script.Parent.Component)
    local ElementKind = require(script.Parent.ElementKind)
    local GlobalConfig = require(script.Parent.GlobalConfig)
    local Logging = require(script.Parent.Logging)
    local Type = require(script.Parent.Type)
    local Portal = require(script.Parent.Portal)
    local Children = require(script.Parent.PropMarkers.Children)
    local createElement = require(script.Parent.createElement)

    it("should create new primitive elements", function()
        local Frame = createElement("Frame")

        expect(Frame).to.be.ok()
        expect(Type.of(Frame)).to.equal(Type.Element)
        expect(ElementKind.of(Frame)).to.equal(ElementKind.Host)
    end)
    it("should create new functional elements", function()
        local element = createElement(function()
        end)

        expect(element).to.be.ok()
        expect(Type.of(element)).to.equal(Type.Element)
        expect(ElementKind.of(element)).to.equal(ElementKind.Function)
    end)
    it("should create new stateful components", function()
        local element = createElement((Component:extend("Foo")))

        expect(element).to.be.ok()
        expect(Type.of(element)).to.equal(Type.Element)
        expect(ElementKind.of(element)).to.equal(ElementKind.Stateful)
    end)
    it("should create new portal elements", function()
        local element = createElement(Portal)

        expect(element).to.be.ok()
        expect(Type.of(element)).to.equal(Type.Element)
        expect(ElementKind.of(element)).to.equal(ElementKind.Portal)
    end)
    it("should accept props", function()
        local element = createElement("StringValue", {
            Value = "Foo"
        })

        expect(element).to.be.ok()
        expect(element.props.Value).to.equal("Foo")
    end)
    it("should accept props and children", function()
        local IntValue = createElement("IntValue")
        local element = createElement("StringValue", {
            Value = "Foo"
        }, {
            Child = IntValue
        })

        expect(element).to.be.ok()
        expect(element.props.Value).to.equal("Foo")
        expect(element.props[Children]).to.be.ok()
        expect(element.props[Children].Child).to.equal(IntValue)
    end)
    it("should accept children with without props", function()
        local IntValue = createElement("IntValue")
        local element = createElement("StringValue", nil, {
            Child = IntValue
        })

        expect(element).to.be.ok()
        expect(element.props[Children]).to.be.ok()
        expect(element.props[Children].Child).to.equal(IntValue)
    end)
    it("should warn once if children is specified in two different ways", function()
        local v1 = Logging.capture(function()
            for _ = 1, 2 do
                createElement("Frame", {
                    [Children] = {}
                }, {})
            end
        end)

        expect(#v1.warnings).to.equal(1)
        expect(v1.warnings[1]:find("createElement")).to.be.ok()
        expect(v1.warnings[1]:find("Children")).to.be.ok()
    end)
    it("should have a `source` member if elementTracing is set", function()
        local t1 = {
            elementTracing = true
        }

        GlobalConfig.scoped(t1, function()
            local StringValue = createElement("StringValue")

            expect(StringValue.source).to.be.a("string")
        end)
    end)
end
