return function()
    local createElement = require(script.Parent.createElement)
    local oneChild = require(script.Parent.oneChild)

    it("should get zero children from a table", function()
        local t1 = {}

        expect(oneChild(t1)).to.equal(nil)
    end)
    it("should get exactly one child", function()
        local Frame = createElement("Frame")
        local t2 = {
            foo = Frame
        }

        expect(oneChild(t2)).to.equal(Frame)
    end)
    it("should error with more than one child", function()
        local t3 = {
            a = createElement("Frame"),
            b = createElement("Frame")
        }

        expect(function()
            oneChild(t3)
        end).to.throw()
    end)
    it("should handle being passed nil", function()
        expect(oneChild(nil)).to.equal(nil)
    end)
end
