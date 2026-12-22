return function()
    local shallowEqual = require(script.Parent.shallowEqual)

    it("should compare dictionaries", function()
        local t1 = {
            a = "a",
            c = 6,
            b = {}
        }
        local t2 = {
            b = t1.b,
            c = t1.c,
            a = t1.a
        }
        local t3 = {
            b = {},
            a = t1.a,
            c = t1.c
        }
        local t4 = {
            d = "hello",
            a = t1.a,
            b = t1.b,
            c = t1.c
        }

        expect(shallowEqual(t1, t1)).to.equal(true)
        expect(shallowEqual(t1, t2)).to.equal(true)
        expect(shallowEqual(t1, t3)).to.equal(false)
        expect(shallowEqual(t2, t3)).to.equal(false)
        expect(shallowEqual(t1, t4)).to.equal(false)
        expect(shallowEqual(t2, t4)).to.equal(false)
    end)
    it("should handle nil for either argument", function()
        local t5 = {}

        expect(shallowEqual(nil, nil)).to.equal(true)
        expect(shallowEqual(t5, nil)).to.equal(false)
        expect(shallowEqual(nil, t5)).to.equal(false)
    end)
end
