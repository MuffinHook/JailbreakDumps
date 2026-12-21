return function()
    local createSignal = require(script.Parent.createSignal)
    local createSpy = require(script.Parent.createSpy)

    it("should fire subscribers and disconnect them", function()
        local signal = createSignal()
        local spy = createSpy()
        local v1 = signal:subscribe(spy.value)

        expect(spy.callCount).to.equal(0)

        local t1 = {}

        signal:fire(1, t1, "hello")
        expect(spy.callCount).to.equal(1)
        spy:assertCalledWith(1, t1, "hello")
        v1()
        signal:fire()
        expect(spy.callCount).to.equal(1)
    end)
    it("should handle multiple subscribers", function()
        local signal = createSignal()
        local spy = createSpy()
        local spy2 = createSpy()
        local v2 = signal:subscribe(spy.value)
        local v3 = signal:subscribe(spy2.value)

        expect(spy.callCount).to.equal(0)
        expect(spy2.callCount).to.equal(0)

        local t2 = {}

        signal:fire(t2, 67)
        expect(spy.callCount).to.equal(1)
        spy:assertCalledWith(t2, 67)
        expect(spy2.callCount).to.equal(1)
        spy2:assertCalledWith(t2, 67)
        v2()
        signal:fire(67, t2)
        expect(spy.callCount).to.equal(1)
        expect(spy2.callCount).to.equal(2)
        spy2:assertCalledWith(67, t2)
        v3()
    end)
    it("should stop firing a connection if disconnected mid-fire", function()
        local signal = createSignal()
        local v4, v5
        local spy = createSpy(function()
            v5()
        end)
        local spy2 = createSpy(function()
            v4()
        end)

        v4 = signal:subscribe(spy.value)
        v5 = signal:subscribe(spy2.value)
        signal:fire()
        expect(spy.callCount + spy2.callCount).to.equal(1)
    end)
    it("should allow adding listener in the middle of firing", function()
        local signal = createSignal()
        local v6
        local spy = createSpy()
        local v7 = signal:subscribe(function(_, _)
            v6 = signal:subscribe(spy.value)
        end)

        expect(spy.callCount).to.equal(0)

        local t3 = {}

        signal:fire(t3, 67)
        expect(spy.callCount).to.equal(0)
        signal:fire(67, t3)
        expect(spy.callCount).to.equal(1)
        spy:assertCalledWith(67, t3)
        v6()
        v7()
        signal:fire(t3)
        expect(spy.callCount).to.equal(1)
    end)
    it("should have one connection instance when add the same listener multiple times", function()
        local signal = createSignal()
        local spy = createSpy()
        local v8 = signal:subscribe(spy.value)

        expect(spy.callCount).to.equal(0)

        local t4 = {}

        signal:fire(t4, 67)
        expect(spy.callCount).to.equal(1)
        spy:assertCalledWith(t4, 67)

        local v9 = signal:subscribe(spy.value)

        signal:fire(67, t4)
        expect(spy.callCount).to.equal(2)
        spy:assertCalledWith(67, t4)
        v9()
        signal:fire(t4)
        expect(spy.callCount).to.equal(2)
        v8()
        signal:fire(t4)
        expect(spy.callCount).to.equal(2)
    end)
end
