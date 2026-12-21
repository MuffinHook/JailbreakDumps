local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local t1 = {
    best = 1,
    best2 = 2,
    history = {
        user1 = 1234,
        user2 = "1231",
        user3 = {
            tradeTime = 1
        }
    }
}
local t2 = {
    best2 = 2,
    best = 1,
    history = {
        user1 = 1234,
        user2 = "1231",
        user3 = {
            tradeTime = 2
        }
    }
}
local t3 = {
    best = 1,
    best2 = 2,
    history = {
        user2 = "1231",
        user1 = 1234,
        user3 = {
            tradeTime = 1
        }
    }
}
local t4 = {
    best = 1,
    best4 = 2,
    history = {
        user2 = "1231",
        user1 = 1234,
        user3 = {
            tradeTime = 1
        }
    }
}
local t5 = {
    best = "1",
    best2 = 2,
    history = {
        user1 = 1234,
        user2 = "1231",
        user3 = {
            tradeTime = 1
        }
    }
}
local t6 = {
    best = 1,
    best2 = 2,
    history = {
        user1 = 1234,
        user2 = "1231",
        user3 = {}
    }
}
local t7 = {
    best = 1,
    best2 = 2,
    history = {
        user1 = 1234,
        user2 = "1232",
        user3 = {}
    }
}
local t8 = {
    best = 1,
    best2 = 2,
    history = {
        user1 = 1234,
        user2 = "1231",
        user3 = {
            tradeTime1 = 1
        }
    }
}
local t9 = {}

t9.History = {
    {
        TradeTime = 1651798785,
        UserId = 3
    }
}
t9.Id = "5b^H<Tqj5gjU"
t9.ItemType = "VehicleCustomization"
t9.Name = "Level 1"
t9.SubItemType = "Brakes"

local t10 = {}

t10.History = {
    {
        TradeTime = 1651794488,
        UserId = 1
    },
    {
        TradeTime = "1651794489",
        UserId = 1
    }
}
t10.Id = "zYBU0k7^nhHo"
t10.ItemType = "VehicleCustomization"
t10.Name = "Level 1"
t10.SubItemType = "Brakes"

local t11 = {}

t11.History = {
    {
        TradeTime = 1651798785,
        UserId = 3
    },
    {
        TradeTime = 1651798785,
        UserId = 3
    }
}
t11.Id = "5b^H<Tqj5gjU"
t11.ItemType = "VehicleCustomization"
t11.Name = "Level 1"
t11.SubItemType = "Brakes"

local t12 = {}

t12.History = {
    {
        TradeTime = 1651794488,
        UserId = 1
    },
    {
        TradeTime = 1651794489,
        UserId = 1
    }
}
t12.Id = "zYBU0k7^nhHo"
t12.ItemType = "VehicleCustomization"
t12.Name = "Level 1"
t12.SubItemType = "Brakes"

local t13 = {}

t13.History = {
    {
        TradeTime = 1651794488,
        UserId = 1
    },
    {
        TradeTime = 1651794480,
        UserId = 1
    }
}
t13.Id = "zYBU0k7^nhHo"
t13.ItemType = "VehicleCustomization"
t13.Name = "Level 1"
t13.SubItemType = "Brakes"

local t14 = {}

t14.CreationTime = 109123
t14.History = {
    {
        TradeTime = 1651798785,
        UserId = 3
    }
}
t14.Id = "5b^H<Tqj5gjU"
t14.ItemType = "VehicleCustomization"
t14.Name = "Level 1"
t14.SubItemType = "Brakes"

local t15 = {}

t15.CreationTime = 1652224741
t15.History = {
    {
        TradeTime = 1652224741,
        UserId = 8
    }
}
t15.HitHistory = { "badcc", "asimo", "critstyx" }
t15.Id = "yS)S.?Wx%hFj"
t15.ItemType = "Vehicle"
t15.Make = "Roadster"
t15.Miles = 0

local t16 = {}

t16.CreationTime = 1652224741
t16.History = {
    {
        TradeTime = 1652224741,
        UserId = 8
    }
}
t16.HitHistory = { "badcc", "asimo", "critstyx" }
t16.Id = "yS)S.?Wx%hFj"
t16.ItemType = "Vehicle"
t16.Make = "Roadster"
t16.Miles = 0

local t17 = {}

t17.CreationTime = 1652224741
t17.History = {
    {
        TradeTime = 1652224741,
        UserId = 8
    }
}
t17.HitHistory = { "badcc", 123, "critstyx" }
t17.Id = "yS)S.?Wx%hFj"
t17.ItemType = "Vehicle"
t17.Make = "Roadster"
t17.Miles = 0

local t18 = {}

t18.CreationTime = 1652224741
t18.History = {
    {
        TradeTime = 1652224741,
        UserId = 8
    }
}
t18.HitHistory = { "badcc", 123, "critstyx" }
t18.Id = "yS)S.?Wx%hFj"
t18.ItemType = "Vehicle"
t18.Make = "Roadster"
t18.Miles = 0

local t19 = {}

t19.CreationTime = 1652422808
t19.History = {
    {
        TradeTime = 1652422808,
        UserId = 1
    }
}
t19.Id = "eSf]fE^@PB[2"
t19.ItemType = "Vehicle"
t19.Make = "Roadster"

local t20 = {}

t20.CreationTime = 1652422808
t20.History = {
    {
        TradeTime = 1652422808,
        UserId = 1
    }
}
t20.HitHistory = 0
t20.Id = "eSf]fE^@PB[2"
t20.ItemType = "Vehicle"
t20.Make = "Roadster"
t20.Miles = 0

return function()
    describe("CheckTableDeepCompare", function()
        it("should identify different tables", function()
            local v1 = TableUtils.deepCompareTables(t1, t2)

            expect(v1).to.equal(false)
        end)
        it("should identify same tables", function()
            local v2 = TableUtils.deepCompareTables(t1, t3)

            expect(v2).to.equal(true)
        end)
        it("should identify exact same tables", function()
            local v3 = TableUtils.deepCompareTables(t15, t16, false, true)

            expect(v3).to.equal(true)
        end)
        it("should identify same tables with arrays", function()
            local v4 = TableUtils.deepCompareTables(t9, t11, true, false)

            expect(v4).to.equal(true)
        end)
        it("should identify same tables with arrays reversed", function()
            local v5 = TableUtils.deepCompareTables(t11, t9, true, false)

            expect(v5).to.equal(true)
        end)
        it("should identify different tables with arrays on format", function()
            local v6 = TableUtils.deepCompareTables(t9, t10, true, false)

            expect(v6).to.equal(false)
        end)
        it("should identify different tables with arrays on value", function()
            local v7 = TableUtils.deepCompareTables(t12, t13, false, true)

            expect(v7).to.equal(false)
        end)
        it("should identify same tables with arrays on format including array length matching", function()
            local v8 = TableUtils.deepCompareTables(t12, t13, true, true)

            expect(v8).to.equal(true)
        end)
        it("should identify diff tables with arrays on format with wrong array lengths", function()
            local v9 = TableUtils.deepCompareTables(t12, t14, true, true)

            expect(v9).to.equal(false)
        end)
        it("should identify arrays with inconsistent formatting", function()
            local v10 = TableUtils.deepCompareTables(t17, t18, true, true)

            expect(v10).to.equal(false)
        end)
        it("should identify arrays with inconsistent formatting when comparing values", function()
            local v11 = TableUtils.deepCompareTables(t17, t18, false, true)

            expect(v11).to.equal(false)
        end)
    end)
    describe("CheckTableDeepCompareFormat", function()
        it("should identify same table formats", function()
            local v12 = TableUtils.deepCompareTables(t1, t2, true)

            expect(v12).to.equal(true)
        end)
        it("should identify diff table formats based on keys", function()
            local v13 = TableUtils.deepCompareTables(t1, t4, true)

            expect(v13).to.equal(false)
        end)
        it("should identify diff table formats based on types", function()
            local v14 = TableUtils.deepCompareTables(t1, t5, true)

            expect(v14).to.equal(false)
        end)
        it("should identify diff table formats based on missing key", function()
            local v15 = TableUtils.deepCompareTables(t9, t14, true)

            expect(v15).to.equal(false)
        end)
    end)
    describe("CheckTableDeepCheckSubset", function()
        it("should identify subsets with same value", function()
            local v16 = TableUtils.deepCheckSubset(t1, t6, false)

            expect(v16).to.equal(true)
        end)
        it("should identify subsets with same formats", function()
            local v17 = TableUtils.deepCheckSubset(t1, t7, true)

            expect(v17).to.equal(true)
        end)
        it("should identify subsets with diff values", function()
            local v18 = TableUtils.deepCheckSubset(t1, t7, false)

            expect(v18).to.equal(false)
        end)
        it("should identify non-subsets format only", function()
            local v19 = TableUtils.deepCheckSubset(t1, t8, true)

            expect(v19).to.equal(false)
        end)
        it("should identify non-subsets", function()
            local v20 = TableUtils.deepCheckSubset(t1, t8, false)

            expect(v20).to.equal(false)
        end)
        it("should identify subsets with same formats same values", function()
            local v21 = TableUtils.deepCheckSubset(t20, t19, false)

            expect(v21).to.equal(true)
        end)
    end)
    describe("hasDesiredValuesShallow", function()
        local t21 = {
            a = 1,
            b = 2,
            c = 3
        }
        local t22 = {
            a = 1
        }
        local t23 = {
            c = 2
        }

        it("should be true when needle in haystack", function()
            local hasDesiredValuesShallow = TableUtils.hasDesiredValuesShallow(t21, t22)

            expect(hasDesiredValuesShallow).to.equal(true)
        end)
        it("should be false when needle in haystack", function()
            local hasDesiredValuesShallow = TableUtils.hasDesiredValuesShallow(t21, t23)

            expect(hasDesiredValuesShallow).to.equal(false)
        end)
    end)
    describe("canTellSequentialArrays", function()
        it("should be right 1", function()
            expect(TableUtils.isValidSequentialArray({ "a", "b", "c" })).to.equal(true)
        end)
        it("should be right 2 ", function()
            expect(TableUtils.isValidSequentialArray({
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                nil,
                "a",
                "b",
                "c"
            })).to.equal(false)
        end)
        it("should be right 3", function()
            local isValidSequentialArray = TableUtils.isValidSequentialArray
            local t24 = {
                true,
                [3] = true,
                true,
                [4] = true
            }

            expect(isValidSequentialArray(t24)).to.equal(true)
        end)
        it("should be right 4", function()
            local isValidSequentialArray = TableUtils.isValidSequentialArray
            local t25 = {
                true,
                [3] = true,
                true,
                [5] = true
            }

            expect(isValidSequentialArray(t25)).to.equal(false)
        end)
        it("should be right 5", function()
            local isValidSequentialArray = TableUtils.isValidSequentialArray
            local t26 = {
                true,
                [3] = true,
                true,
                [6] = true
            }

            expect(isValidSequentialArray(t26)).to.equal(false)
        end)
        it("should be right 6", function()
            local isValidSequentialArray = TableUtils.isValidSequentialArray
            local t27 = {
                hello = true,
                world = true,
                3
            }

            expect(isValidSequentialArray(t27)).to.equal(false)
        end)
    end)
end
