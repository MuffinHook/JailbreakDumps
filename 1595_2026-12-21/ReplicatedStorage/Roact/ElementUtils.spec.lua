return function()
    local ElementUtils = require(script.Parent.ElementUtils)
    local createElement = require(script.Parent.createElement)
    local createFragment = require(script.Parent.createFragment)
    local Type = require(script.Parent.Type)

    describe("iterateElements", function()
        it("should iterate once for a single child", function()
            local TextLabel = createElement("TextLabel")
            local v1 = ElementUtils.iterateElements(TextLabel)
            local v2, v4 = v1()

            expect(v2).to.equal(ElementUtils.UseParentKey)
            expect(v4).to.equal(TextLabel)

            local v3 = v1()

            expect(v3).to.equal(nil)
        end)
        it("should iterate over tables", function()
            local elements = {
                a = createElement("TextLabel"),
                b = createElement("TextLabel")
            }
            local t1 = {}
            local n1 = 0

            for v5, v6 in ElementUtils.iterateElements(elements) do
                expect((typeof(v5))).to.equal("string")
                expect(Type.of(v6)).to.equal(Type.Element)
                t1[v6] = v5
                n1 += 1
            end

            expect(n1).to.equal(2)
            expect(t1[elements.a]).to.equal("a")
            expect(t1[elements.b]).to.equal("b")
        end)
        it("should return a zero-element iterator for booleans", function()
            local v7 = ElementUtils.iterateElements(false)

            expect(v7()).to.equal(nil)
        end)
        it("should return a zero-element iterator for nil", function()
            local v8 = ElementUtils.iterateElements(nil)

            expect(v8()).to.equal(nil)
        end)
        it("should throw if given an illegal value", function()
            expect(function()
                ElementUtils.iterateElements(1)
            end).to.throw()
        end)
    end)
    describe("getElementByKey", function()
        it("should return nil for booleans", function()
            expect(ElementUtils.getElementByKey(true, "test")).to.equal(nil)
        end)
        it("should return nil for nil", function()
            expect(ElementUtils.getElementByKey(nil, "test")).to.equal(nil)
        end)
        describe("single elements", function()
            local TextLabel = createElement("TextLabel")

            it("should return the element if the key is UseParentKey", function()
                expect(ElementUtils.getElementByKey(TextLabel, ElementUtils.UseParentKey)).to.equal(TextLabel)
            end)
            it("should return nil if the key is not UseParentKey", function()
                expect(ElementUtils.getElementByKey(TextLabel, "test")).to.equal(nil)
            end)
        end)
        it("should return the corresponding element from a table", function()
            local t2 = {
                a = createElement("TextLabel"),
                b = createElement("TextLabel")
            }

            expect(ElementUtils.getElementByKey(t2, "a")).to.equal(t2.a)
            expect(ElementUtils.getElementByKey(t2, "b")).to.equal(t2.b)
        end)
        it("should return nil if the key does not exist", function()
            local fragment = createFragment({})

            expect(ElementUtils.getElementByKey(fragment, "a")).to.equal(nil)
        end)
    end)
end
