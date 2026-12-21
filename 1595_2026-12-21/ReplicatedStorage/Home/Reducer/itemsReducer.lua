local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HomeItemUIUtils = require(ReplicatedStorage.Home.HomeItem.HomeItemUIUtils)
local Rodux = require(ReplicatedStorage.Rodux)

local function defaultSort(list)
    table.sort(list, function(a, b)
        if a.limited ~= b.limited then
            return b.limited
        end

        if a.season ~= b.season then
            return (a.season or (1/0)) > (b.season or (1/0))
        end

        return a.name < b.name
    end)
end

return Rodux.createReducer({}, {
    setFurnitureCategory = function(_, action)
        local t1 = {}

        for _, child in ReplicatedStorage.Resource.HomeItem:GetChildren() do
            local Price = child:FindFirstChild("Price")
            local Value = if Price then Price.Value else nil
            local Level = child:FindFirstChild("Level")
            local Value2 = if Level then Level.Value else nil
            local Season = child:FindFirstChild("Season")
            local Value3 = if Season then Season.Value else nil
            local TopPct = child:FindFirstChild("TopPct")
            local Value4 = if TopPct then TopPct.Value else nil
            local UpDot = child:FindFirstChild("UpDot")
            local Value5 = if UpDot then UpDot.Value else nil
            local Category = child:FindFirstChild("Category")
            local use = if Category then Category.Value else 1
            local MaxPlaced = child:FindFirstChild("MaxPlaced")
            local Value6 = if MaxPlaced then MaxPlaced.Value else nil

            if (action.use == nil or action.use == use)
                and (action.upDot == nil or Value5 == nil or not (math.abs(action.upDot - Value5) > 0.01)) then
                local Name = child.Name
                local t2 = {
                    module = "HomeItem",
                    name = Name,
                    title = Name,
                    price = Value,
                    level = Value2,
                    season = Value3,
                    topPct = Value4,
                    limited = Value2 ~= nil or Value3 ~= nil or not Value,
                    maxPlaced = Value6,
                    getInst = function()
                        return HomeItemUIUtils.getModel(Name)
                    end,
                    updateCamera = HomeItemUIUtils.getUpdateCamera(),
                    getInstCompare = "HomeItem" .. Name
                }

                t2.available = not t2.limited
                table.insert(t1, t2)
            end
        end

        table.sort(t1, function(a, b)
            if a.limited ~= b.limited then
                return b.limited
            end

            if a.season ~= b.season then
                return (a.season or (1/0)) > (b.season or (1/0))
            end

            return a.name < b.name
        end)

        return t1
    end,
    setCategory = function(_, action)
        assert(action.module ~= nil, "setCategory requires a module name")

        local child = ReplicatedStorage.Home.HomeData:FindFirstChild(action.module)

        assert(child, "setCategory requires a valid module name")

        local module = require(child)
        local items = module.getItems()
        local t3 = {}

        for _, item in items do
            if not item.HiddenAll and not item.Hidden and not item.VIP then
                local t4 = {
                    module = action.module,
                    name = item.Name,
                    title = item.Name,
                    price = item.Price,
                    level = item.Level,
                    season = item.Season,
                    topPct = item.TopPct,
                    getInst = function()
                        return module.getInstance(item)
                    end,
                    updateCamera = module.updateCamera,
                    getInstCompare = action.module .. item.Name
                }

                t4.limited = if t4.level == nil and t4.season == nil then not t4.price and not item.None else not item.None
                t4.available = not t4.limited
                table.insert(t3, t4)
            end
        end

        table.sort(t3, function(a, b)
            if a.limited ~= b.limited then
                return b.limited
            end

            if a.season ~= b.season then
                return (a.season or (1/0)) > (b.season or (1/0))
            end

            return a.name < b.name
        end)

        return t3
    end
})
