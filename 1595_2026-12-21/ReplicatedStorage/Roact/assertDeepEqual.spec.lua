return function()
    local assertDeepEqual = require(script.Parent.assertDeepEqual)

    it("should fail with a message when args are not equal", function()
        local ok, result = pcall(assertDeepEqual, 1, 2)

        expect(ok).to.equal(false)
        expect(result:find("first ~= second")).to.be.ok()

        local t1 = {
            foo = 1
        }
        local t2 = {
            foo = 2
        }
        local ok2, result2 = pcall(assertDeepEqual, t1, t2)

        expect(ok2).to.equal(false)
        expect(result2:find("first%[foo%] ~= second%[foo%]")).to.be.ok()
    end)
    it("should compare non-table values using standard '==' equality", function()
        assertDeepEqual(1, 1)
        assertDeepEqual("hello", "hello")
        assertDeepEqual(nil, nil)

        local function foo()
        end

        assertDeepEqual(foo, foo)

        local t3 = {
            foo = foo
        }
        local t4 = {
            foo = foo
        }

        assertDeepEqual(t3, t4)
    end)
    it("should fail when types differ", function()
        local ok, result = pcall(assertDeepEqual, 1, "1")

        expect(ok).to.equal(false)
        expect(result:find("first is of type number, but second is of type string")).to.be.ok()
    end)
    it("should compare (and report about) nested tables", function()
        local t5 = {
            foo = "bar",
            nested = {
                foo = 1,
                bar = 2
            }
        }
        local t6 = {
            foo = "bar",
            nested = {
                foo = 1,
                bar = 2
            }
        }

        assertDeepEqual(t5, t6)

        local t7 = {
            foo = "bar",
            nested = {
                foo = 1,
                bar = 3
            }
        }
        local ok, result = pcall(assertDeepEqual, t5, t7)

        expect(ok).to.equal(false)
        expect(result:find("first%[nested%]%[bar%] ~= second%[nested%]%[bar%]")).to.be.ok()
    end)
    it("should be commutative", function()
        local t8 = {
            foo = "bar",
            hello = "world"
        }
        local t9 = {
            foo = "bar",
            hello = "world"
        }

        assertDeepEqual(t8, t9)
        assertDeepEqual(t9, t8)

        local t10 = {
            foo = "bar"
        }

        expect(function()
            assertDeepEqual(t8, t10)
        end).to.throw()
        expect(function()
            assertDeepEqual(t10, t8)
        end).to.throw()
    end)
end
