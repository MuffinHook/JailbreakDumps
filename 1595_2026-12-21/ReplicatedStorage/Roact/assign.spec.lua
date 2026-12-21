return function()
    local None = require(script.Parent.None)
    local assign = require(script.Parent.assign)

    it("should accept zero additional tables", function()
        local t1 = {}
        local v1 = assign(t1)

        expect(t1).to.equal(v1)
    end)
    it("should merge multiple tables onto the given target table", function()
        local t2 = {
            a = 5,
            b = 6
        }
        local t3 = {
            b = 7,
            c = 8
        }
        local t4 = {
            b = 8
        }

        assign(t2, t3, t4)
        expect(t2.a).to.equal(5)
        expect(t2.b).to.equal(t4.b)
        expect(t2.c).to.equal(t3.c)
    end)
    it("should remove keys if specified as None", function()
        local t5 = {
            foo = 2,
            bar = 3
        }
        local t6 = {
            foo = None
        }

        assign(t5, t6)
        expect(t5.foo).to.equal(nil)
        expect(t5.bar).to.equal(3)
    end)
    it("should re-add keys if specified after None", function()
        local t7 = {
            foo = 2
        }
        local t8 = {
            foo = None
        }
        local t9 = {
            foo = 3
        }

        assign(t7, t8, t9)
        expect(t7.foo).to.equal(t9.foo)
    end)
end
