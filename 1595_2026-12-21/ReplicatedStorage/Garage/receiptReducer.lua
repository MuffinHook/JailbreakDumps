local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    addReceiptItem = function(state, action)
        assert(action.name ~= nil, "missing receipt item Name")
        assert(action.title ~= nil, "missing receipt item Title")
        assert(action.category ~= nil, "missing receipt item Category")
        assert(action.categoryTitle ~= nil, "missing receipt item CategoryTitle")

        local t1 = {}

        for i = 1, #state do
            local v1 = state[i]

            if v1.category ~= action.category then
                table.insert(t1, v1)
            end
        end

        local t2 = {}

        for key, value in pairs(action) do
            if key ~= "type" then
                t2[key] = value
            end
        end

        table.insert(t1, t2)

        return t1
    end,
    removeReceiptItem = function(state, action)
        assert(action.name ~= nil, "missing receipt item Name")
        assert(action.category ~= nil, "missing receipt item Category")

        local t3 = {}

        for i = 1, #state do
            local v2 = state[i]

            if v2.name ~= action.name or v2.category ~= action.category then
                table.insert(t3, v2)
            end
        end

        return t3
    end,
    removeReceiptCategory = function(state, action)
        assert(action.category ~= nil, "missing receipt item Category")

        local t4 = {}

        for i = 1, #state do
            local v3 = state[i]

            if v3.category ~= action.category then
                table.insert(t4, v3)
            end
        end

        return t4
    end,
    clearReceipt = function()
        return {}
    end,
    setPage = function()
        return {}
    end
})
