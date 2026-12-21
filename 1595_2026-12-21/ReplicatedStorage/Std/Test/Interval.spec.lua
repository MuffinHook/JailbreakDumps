local Interval = require(script.Parent.Parent.Interval)

local function getErr(count)
    local n1 = 0

    for i = 1, count do
        local v1 = math.random()
        local v2 = false
        local connection = Interval.every(v1):Connect(function(p1)
            print(i, p1)
            v2 = true

            local v3 = math.abs(p1 - v1)

            if v3 > 0.04 then
                error("invalid elapsed")
            end

            n1 += v3
        end)
        local duration = math.random()

        task.delay(2, function()
            if not v2 and v1 * 2 < duration then
                error("did not fire once: " .. tostring(i) .. (" (%.2f, %.2f)"):format(duration, v1))
            end
        end)
        task.delay(duration, function()
            connection:Disconnect()
        end)
    end

    task.wait(3)

    return n1 / count
end

return function()
    describe("Interval", function()
        it("should all fire and elapsed minimized", function()
            task.wait(5)

            local v4 = getErr(100) < 0.1

            expect(v4).to.equal(true)
        end)
    end)
end
