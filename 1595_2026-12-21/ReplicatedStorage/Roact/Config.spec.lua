return function()
    local Config = require(script.Parent.Config)

    it("should accept valid configuration", function()
        local config = Config.new()
        local v1 = config.get()

        expect(v1.elementTracing).to.equal(false)
        config.set({
            elementTracing = true
        })
        expect(v1.elementTracing).to.equal(true)
    end)
    it("should reject invalid configuration keys", function()
        local config = Config.new()
        local ok, result = pcall(function()
            local set = config.set
            local t1 = {}

            t1.garblegoop = true
            set(t1)
        end)

        expect(ok).to.equal(false)
        expect(result:find("garblegoop")).to.be.ok()
    end)
    it("should reject invalid configuration values", function()
        local config = Config.new()
        local ok, result = pcall(function()
            local set = config.set
            local t2 = {}

            t2.elementTracing = "Hello there!"
            set(t2)
        end)

        expect(ok).to.equal(false)
        expect(result:find("elementTracing")).to.be.ok()
        expect(result:find("Hello there!")).to.be.ok()
    end)
end
