local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Glicko2Utils = require(ReplicatedStorage.Glicko2.Glicko2Utils)

return function()
    describe("checkSingleBattle", function()
        it("single battle rating should be correct", function()
            local v1, v3, v4 = Glicko2Utils.calculateNewRatingData(1500, 350, 0.06, { 1500 }, { 350 }, { 1 })
            local v2 = not (math.abs(v1 - 1662.31) > 0.01)

            if math.abs(v3 - 290.319) > 0.01 then
                v2 = false
            end

            if math.abs(v4 - 0.05999968) > 0.01 then
                v2 = false
            end

            if not v2 then
                print(v1, v3, v4)
            end

            expect(v2).to.equal(true)
        end)
    end)
    describe("checkMultipleBattles", function()
        it("single battle rating should be correct", function()
            local v5, v7, v8 = Glicko2Utils.calculateNewRatingData(1500, 200, 0.06, { 1400, 1550, 1700 }, {
                30,
                100,
                300
            }, { 1, 0, 0 })
            local v6 = not (math.abs(v5 - 1464.06) > 0.01)

            if math.abs(v7 - 151.52) > 0.01 then
                v6 = false
            end

            if math.abs(v8 - 0.05999) > 0.01 then
                v6 = false
            end

            if not v6 then
                print(v5, v7, v8)
            end

            expect(v6).to.equal(true)
        end)
    end)
end
