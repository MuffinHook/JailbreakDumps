return function()
    local Signal = require(script.Parent.Signal)

    it("should construct from nothing", function()
        local signal = Signal.new()

        expect(signal).to.be.ok()
    end)
    it("should fire connected callbacks", function()
        local n1 = 0

        local function v1(p1, p2)
            expect(p1).to.equal("Hello World")
            expect(p2).to.equal(7)
            n1 += 1
        end

        local signal = Signal.new()
        local connection = signal:connect(v1)

        signal:fire("Hello World", 7)
        expect(n1).to.equal(1)
        connection:disconnect()
        signal:fire("Hello World", 7)
        expect(n1).to.equal(1)
    end)
    it("should disconnect handlers", function()
        local function v2()
            error("Callback was called after disconnect!")
        end

        local signal = Signal.new()

        signal:connect(v2):disconnect()
        signal:fire()
    end)
    it("should fire handlers in order", function()
        local signal = Signal.new()
        local n2 = 0
        local n3 = 0

        local function v3()
            expect(n2).to.equal(0)
            expect(n3).to.equal(0)
            n2 += 1
        end

        local function v4()
            expect(n2).to.equal(1)
            expect(n3).to.equal(0)
            n3 += 1
        end

        signal:connect(v3)
        signal:connect(v4)
        signal:fire()
        expect(n2).to.equal(1)
        expect(n3).to.equal(1)
    end)
    it("should continue firing despite mid-event disconnection", function()
        local signal = Signal.new()
        local n4 = 0
        local n5 = 0
        local connection

        connection = signal:connect(function()
            connection:disconnect()
            n4 += 1
        end)
        signal:connect(function()
            n5 += 1
        end)
        signal:fire()
        expect(n4).to.equal(1)
        expect(n5).to.equal(1)
    end)
    it("should skip listeners that were disconnected during event evaluation", function()
        local signal = Signal.new()
        local n6 = 0
        local n7 = 0
        local connection

        signal:connect(function()
            n6 += 1
            connection:disconnect()
        end)
        connection = signal:connect(function()
            n7 += 1
        end)
        signal:fire()
        expect(n6).to.equal(1)
        expect(n7).to.equal(0)
    end)
    it("should throw an error if the argument to `connect` is not a function", function()
        local signal = Signal.new()

        expect(function()
            signal:connect("not a function")
        end).to.throw()
    end)
    it("should throw an error when disconnecting more than once", function()
        local connection = Signal.new():connect(function()
        end)

        expect(connection.disconnect).never.to.throw()
        expect(connection.disconnect).to.throw()
    end)
    it("should throw an error when subscribing during dispatch", function()
        local t1 = {
            _isDispatching = false
        }
        local signal = Signal.new(t1)

        signal:connect(function()
            signal:connect(function()
            end)
        end)
        t1._isDispatching = true
        expect(function()
            signal:fire()
        end).to.throw()
    end)
    it("should throw an error when unsubscribing during dispatch", function()
        local t2 = {
            _isDispatching = false
        }
        local signal = Signal.new(t2)
        local connection

        connection = signal:connect(function()
            connection.disconnect()
        end)
        t2._isDispatching = true
        expect(function()
            signal:fire()
        end).to.throw()
    end)
end
