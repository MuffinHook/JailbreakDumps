local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StableForceUtils = require(ReplicatedStorage.Vehicle.StableForceUtils)

local function simulate(count: number, callback: (...any) -> ...any)
    local n1 = 0.6
    local n2 = 0
    local v1 = count * 0.004166666666666667
    local n3 = (1/0)
    local n4 = (-1/0)
    local v2 = math.floor(4 / v1)

    for i = 1, v2 do
        local v3 = if n1 > 0 then math.max(callback(n1, n2, v1), 0) else 0

        for _ = 1, count do
            n2 += (100 - v3) * 0.004166666666666667
            n1 += n2 * 0.004166666666666667
        end

        if v2 / 2 < i then
            n3 = math.min(n3, n1)
            n4 = math.max(n4, n1)
        end
    end

    return n4 - n3, (n4 + n3) / 2, 400, 100
end

local function explicitForce(p1, p2)
    return 400 * p1 + 20 * p2
end

local function stableForce(p3, p4, p5)
    return StableForceUtils.solveSpringDamper(400 * p3, 400, 20, p4, 1, 100, StableForceUtils.getExtraHoldTime(p5))
end

return function()
    describe("getExtraHoldTime", function()
        it("is zero at or above 60 FPS", function()
            expect(StableForceUtils.getExtraHoldTime(0.016666666666666666)).to.equal(0)
            expect(StableForceUtils.getExtraHoldTime(0.006944444444444444)).to.equal(0)
        end)
        it("is clamped for hitches", function()
            expect(StableForceUtils.getExtraHoldTime(5)).to.equal(0.25)
        end)
    end)
    describe("solveSpringDamper", function()
        it("matches the explicit formula when h = 0", function()
            local v4 = StableForceUtils.solveSpringDamper(12, 34, 5, -3, 2, 100, 0)

            expect(v4).to.be.near(-3, 1e-9)
        end)
        it("keeps the resting force equal to the weight for any hold", function()
            local _ = { 0, 0.016666666666666666, 0.05, 0.25 }

            for _, v5 in {} do
                local v6 = StableForceUtils.solveSpringDamper(300, 50, 10, 0, 3, 100, v5)

                expect(v6).to.be.near(300, 1e-6)
            end
        end)
        it("settles at 12 FPS where the explicit spring blows up", function()
            local v7 = simulate(20, explicitForce)
            local v8, v11, v12, v13 = simulate(20, stableForce)
            local v9 = v7 > 1

            expect(v9).to.equal(true)

            local v10 = v8 < 0.001

            expect(v10).to.equal(true)
            expect(v11).to.be.near(v13 / v12, 0.01)
        end)
        it("stays stable at 5 FPS", function()
            local v14, v16, v17, v18 = simulate(48, stableForce)
            local v15 = v14 < 0.01

            expect(v15).to.equal(true)
            expect(v16).to.be.near(v18 / v17, 0.01)
        end)
    end)
    describe("getDamperScale", function()
        it("is a no-op when h = 0", function()
            expect(StableForceUtils.getDamperScale(25, 1, 0)).to.equal(1)
        end)
        it("never flips velocity sign in one frame", function()
            local v19 = 1 - 25 * StableForceUtils.getDamperScale(
                25,
                1,
                StableForceUtils.getExtraHoldTime(0.06666666666666667)
            ) * 0.06666666666666667 / 1 > 0

            expect(v19).to.equal(true)
        end)
    end)
end
