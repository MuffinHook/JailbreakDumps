return function()
    local NoYield = require(script.Parent.NoYield)

    it("should call functions normally", function()
        local n1 = 0

        local function test(p1, p2)
            expect(p1).to.equal(5)
            expect(p2).to.equal(6)
            n1 += 1

            return 11, "hello"
        end

        local v1, v2 = NoYield(test, 5, 6)

        expect(v1).to.equal(11)
        expect(v2).to.equal("hello")
    end)
    it("should throw on yield", function()
        local n2 = 0
        local n3 = 0

        local function testMethod()
            n2 += 1
            wait()
            n3 += 1
        end

        local ok, result = pcall(NoYield, testMethod)

        expect(n2).to.equal(1)
        expect(n3).to.equal(0)
        expect(ok).to.equal(false)
        expect(result:find("Attempted to yield inside changed event!")).to.be.ok()
        expect(result:find("NoYield.spec")).to.be.ok()
    end)
    it("should propagate error messages", function()
        local n4 = 0

        local function test()
            n4 += 1
            error("foo")
        end

        local ok, result = pcall(NoYield, test)

        expect(ok).to.equal(false)
        expect(result:find("foo")).to.be.ok()
        expect(result:find("NoYield.spec")).to.be.ok()
    end)
end
