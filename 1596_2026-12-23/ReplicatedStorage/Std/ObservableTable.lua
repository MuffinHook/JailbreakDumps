local ReplicatedStorage = game:GetService("ReplicatedStorage")
local table2Lua = require(ReplicatedStorage.Std.Debug.table2Lua)
local TableUtils = require(ReplicatedStorage.Std.TableUtils)

local function checkIfShouldDebugPrint(p1: string)
    if p1 ~= "dailyQuestProgress" then
        return false
    end

    return false
end

local function checkIfShouldDebugPrintMultiple(p2: table)
    for _, _ in p2 do
        do
            return false
        end
    end

    return true
end

local ObservableTable = {}

ObservableTable.__index = ObservableTable

function ObservableTable.new(rawTable: table)
    local self = setmetatable({}, ObservableTable)

    self._rawTable = rawTable
    self._mapKeyToCallbacks = {}
    self._mapUpdateInProgress = {}

    return self
end

function ObservableTable:GetRawTable()
    return self._rawTable
end

function ObservableTable:Get(key: string)
    assert(typeof(key) == "string", "key must be string")

    local v1 = self._rawTable[key]

    if typeof(v1) == "table" then
        TableUtils.deepFreeze(v1)
    end

    return v1
end

local function errHandler(p5)
    print(p5)
    warn("^^^ _mapKeyToCallbacks err ^^^")
end

function ObservableTable:_rawSet(key: string, p7)
    assert(typeof(key) == "string", "key must be string")

    if typeof(p7) == "table" then
        TableUtils.deepFreeze(p7)
    end

    if self._rawTable[key] == p7 then
        return
    end

    self._rawTable[key] = p7

    if self._mapKeyToCallbacks[key] then
        for _, value in self._mapKeyToCallbacks[key] do
            local v2 = task.delay(0, function()
                local v3 = `ObservableTable:Observe callback on {key} took too long`

                warn(v3)
            end)

            xpcall(value, errHandler, p7)
            task.cancel(v2)
        end
    end
end

function ObservableTable:_set(key: string, p9)
    assert(typeof(key) == "string", "key must be string")

    if self:_getIsUpdateInProgress(key) then
        error("Cannot set, key update in progress: " .. key)
    end

    self:_setIsUpdateInProgress(key, true)
    self:_rawSet(key, p9)
    self:_setIsUpdateInProgress(key, false)
end

function ObservableTable:_setIsUpdateInProgress(key: string, isUpdating: boolean)
    assert(typeof(key) == "string", "key must be string")
    assert(typeof(isUpdating) == "boolean", "isUpdating must be boolean")

    if isUpdating == (self._mapUpdateInProgress[key] == true) then
        error("Trying to set same isUpdating value on key, shouldn't be valid: " .. key)
    end

    self._mapUpdateInProgress[key] = if isUpdating then true else nil
end

function ObservableTable:_getIsUpdateInProgress(key: string)
    assert(typeof(key) == "string", "key must be string")

    return self._mapUpdateInProgress[key] == true
end

function ObservableTable:Update(key: string, callback: (...any) -> ...any)
    assert(typeof(key) == "string", "key must be string")

    local v4 = self:UpdateMultiple({ key }, function(p13)
        return { (callback(p13[1])) }
    end)

    return if v4 ~= nil then v4[1] else nil
end

function ObservableTable:UpdateMultiple(keys: table, p15: (...any) -> ...any)
    local v5, v8, v9, v10, v11

    for _, _ in keys do
        v5 = false

        if v5 then
            print("ObservableTable:UpdateMultiple starting", keys)
        end

        assert(typeof(keys) == "table" and #keys > 0, "keys must be non-empty table")

        local seen = {}

        for _, key2 in keys do
            assert(typeof(key2) == "string", "key must be string")
            assert(not seen[key2], "keys must be unique")
            seen[key2] = true
        end

        local function finishUpdate()
            for _, key in keys do
                self:_setIsUpdateInProgress(key, false)
            end
        end

        local filtered = TableUtils.filter(keys, function(key)
            return self:_getIsUpdateInProgress(key)
        end)

        if #filtered > 0 then
            error("Cannot update, keys already updating: " .. table.concat(filtered, ", "))
        end

        for _, key3 in keys do
            self:_setIsUpdateInProgress(key3, true)
        end

        local t1 = {}

        for _, key4 in keys do
            local v12 = self:Get(key4)

            if typeof(v12) == "table" then
                v12 = TableUtils.deepCopy(v12)
            end

            table.insert(t1, v12)
        end

        local v7 = task.delay(0, function()
            local v13 = `ObservableTable:Update callback on {table2Lua(keys)} took too long: {debug.traceback()}`

            warn(v13)
        end)
        local ok, result = pcall(p15, t1)

        task.cancel(v7)

        if not ok then
            warn(debug.traceback("ObservableTable:Update callback error: " .. tostring(result)))
            finishUpdate()

            return nil
        end

        for _, _ in keys do
            v8 = false

            if v8 then
                print("ObservableTable:Update callback return", keys, result)
            end

            if result == nil then
                for _, _ in keys do
                    v9 = false

                    if v9 then
                        print("ObservableTable:Update callback returned nil overall", keys)
                    end

                    finishUpdate()

                    return nil
                end

                v9 = true

                if v9 then
                    print("ObservableTable:Update callback returned nil overall", keys)
                end

                finishUpdate()

                return nil
            end

            for i = 1, #keys do
                if result[i] == nil then
                    finishUpdate()

                    return nil
                end
            end

            for _, _ in keys do
                v10 = false

                if v10 then
                    print("ObservableTable:Update set starting", keys)
                end

                for v14, key5 in keys do
                    self:_rawSet(key5, result[v14])
                end

                for _, _ in keys do
                    v11 = false

                    if v11 then
                        print("ObservableTable:Update set finished", keys)
                    end

                    finishUpdate()

                    return result
                end

                v11 = true

                if v11 then
                    print("ObservableTable:Update set finished", keys)
                end

                finishUpdate()

                return result
            end

            v10 = true

            if v10 then
                print("ObservableTable:Update set starting", keys)
            end

            for v14, key5 in keys do
                self:_rawSet(key5, result[v14])
            end

            for _, _ in keys do
                v11 = false

                if v11 then
                    print("ObservableTable:Update set finished", keys)
                end

                finishUpdate()

                return result
            end

            v11 = true

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v8 = true

        if v8 then
            print("ObservableTable:Update callback return", keys, result)
        end

        if result == nil then
            for _, _ in keys do
                v9 = false

                if v9 then
                    print("ObservableTable:Update callback returned nil overall", keys)
                end

                finishUpdate()

                return nil
            end

            v9 = true

            if v9 then
                print("ObservableTable:Update callback returned nil overall", keys)
            end

            finishUpdate()

            return nil
        end

        for i = 1, #keys do
            if result[i] == nil then
                finishUpdate()

                return nil
            end
        end

        for _, _ in keys do
            v10 = false

            if v10 then
                print("ObservableTable:Update set starting", keys)
            end

            for v14, key5 in keys do
                self:_rawSet(key5, result[v14])
            end

            for _, _ in keys do
                v11 = false

                if v11 then
                    print("ObservableTable:Update set finished", keys)
                end

                finishUpdate()

                return result
            end

            v11 = true

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v10 = true

        if v10 then
            print("ObservableTable:Update set starting", keys)
        end

        for v14, key5 in keys do
            self:_rawSet(key5, result[v14])
        end

        for _, _ in keys do
            v11 = false

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v11 = true

        if v11 then
            print("ObservableTable:Update set finished", keys)
        end

        finishUpdate()

        return result
    end

    do
        print("ObservableTable:UpdateMultiple starting", keys)
    end

    local v6 = typeof(keys) == "table" and #keys > 0

    v15 = "keys must be non-empty table"
    _assert = assert
    _assert(v6, v15)
    seen = {}

    for _, key2 in keys do
        assert(typeof(key2) == "string", "key must be string")
        assert(not seen[key2], "keys must be unique")
        seen[key2] = true
    end

    local function finishUpdate()
        for _, key in keys do
            self:_setIsUpdateInProgress(key, false)
        end
    end

    local filtered = TableUtils.filter(keys, function(key)
        return self:_getIsUpdateInProgress(key)
    end)

    if #filtered > 0 then
        error("Cannot update, keys already updating: " .. table.concat(filtered, ", "))
    end

    for _, key3 in keys do
        self:_setIsUpdateInProgress(key3, true)
    end

    t1 = {}

    for _, key4 in keys do
        local v12 = self:Get(key4)

        if typeof(v12) == "table" then
            v12 = TableUtils.deepCopy(v12)
        end

        table.insert(t1, v12)
    end

    local v7 = task.delay(0, function()
        local v13 = `ObservableTable:Update callback on {table2Lua(keys)} took too long: {debug.traceback()}`

        warn(v13)
    end)
    local ok, result = pcall(p15, t1)

    task.cancel(v7)

    if not ok then
        warn(debug.traceback("ObservableTable:Update callback error: " .. tostring(result)))
        finishUpdate()

        return nil
    end

    for _, _ in keys do
        v8 = false

        if v8 then
            print("ObservableTable:Update callback return", keys, result)
        end

        if result == nil then
            for _, _ in keys do
                v9 = false

                if v9 then
                    print("ObservableTable:Update callback returned nil overall", keys)
                end

                finishUpdate()

                return nil
            end

            v9 = true

            if v9 then
                print("ObservableTable:Update callback returned nil overall", keys)
            end

            finishUpdate()

            return nil
        end

        for i = 1, #keys do
            if result[i] == nil then
                finishUpdate()

                return nil
            end
        end

        for _, _ in keys do
            v10 = false

            if v10 then
                print("ObservableTable:Update set starting", keys)
            end

            for v14, key5 in keys do
                self:_rawSet(key5, result[v14])
            end

            for _, _ in keys do
                v11 = false

                if v11 then
                    print("ObservableTable:Update set finished", keys)
                end

                finishUpdate()

                return result
            end

            v11 = true

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v10 = true

        if v10 then
            print("ObservableTable:Update set starting", keys)
        end

        for v14, key5 in keys do
            self:_rawSet(key5, result[v14])
        end

        for _, _ in keys do
            v11 = false

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v11 = true

        if v11 then
            print("ObservableTable:Update set finished", keys)
        end

        finishUpdate()

        return result
    end

    do
        print("ObservableTable:Update callback return", keys, result)
    end

    if result == nil then
        for _, _ in keys do
            v9 = false

            if v9 then
                print("ObservableTable:Update callback returned nil overall", keys)
            end

            finishUpdate()

            return nil
        end

        v9 = true

        if v9 then
            print("ObservableTable:Update callback returned nil overall", keys)
        end

        finishUpdate()

        return nil
    end

    for i = 1, #keys do
        if result[i] == nil then
            finishUpdate()

            return nil
        end
    end

    for _, _ in keys do
        v10 = false

        if v10 then
            print("ObservableTable:Update set starting", keys)
        end

        for v14, key5 in keys do
            self:_rawSet(key5, result[v14])
        end

        for _, _ in keys do
            v11 = false

            if v11 then
                print("ObservableTable:Update set finished", keys)
            end

            finishUpdate()

            return result
        end

        v11 = true

        if v11 then
            print("ObservableTable:Update set finished", keys)
        end

        finishUpdate()

        return result
    end

    do
        print("ObservableTable:Update set starting", keys)
    end

    for v14, key5 in keys do
        self:_rawSet(key5, result[v14])
    end

    for _, _ in keys do
        v11 = false

        if v11 then
            print("ObservableTable:Update set finished", keys)
        end

        finishUpdate()

        return result
    end

    do
        print("ObservableTable:Update set finished", keys)
    end

    finishUpdate()

    return result
end

function ObservableTable:Remove(key: string)
    assert(typeof(key) == "string", "key must be string")
    self:_set(key, nil)
end

function ObservableTable:Connect(key: string, callback: (...any) -> ...any)
    assert(typeof(key) == "string", "key must be string")

    local callbacks = self._mapKeyToCallbacks[key]

    if not callbacks then
        callbacks = {}
        self._mapKeyToCallbacks[key] = callbacks
    end

    table.insert(callbacks, callback)

    return function()
        callbacks = self._mapKeyToCallbacks[key]

        local index = table.find(callbacks, callback)

        if index then
            table.remove(callbacks, index)
        end

        if #callbacks == 0 then
            self._mapKeyToCallbacks[key] = nil
        end
    end
end

function ObservableTable:Observe(key: string, callback: (...any) -> ...any)
    assert(typeof(key) == "string", "key must be string")
    callback(self:Get(key))

    return self:Connect(key, callback)
end

return ObservableTable
