local random = Random.new()
local TableUtils = {}

function TableUtils.copyKeysSafe(p1, p2)
    for key, value in pairs(p2) do
        if p1[key] ~= nil then
            error(("Table `to` already has key `%s` = %s"):format(key, p1[key]), 2)
        end

        p1[key] = value
    end

    return p1
end

local t1 = {
    __index = function(_, key)
        error(("Table does not contain key `%s`"):format(key), 2)
    end
}

function TableUtils.requireValidIndex(p4)
    if typeof(p4) == "table" then
        setmetatable(p4, t1)
    end

    return p4
end

function TableUtils.requireValidIndexAndFreeze(currTable)
    local function helper(currTable)
        assert(typeof(currTable) == "table", "currTable is not a table")

        local mt = getmetatable(currTable)

        if mt and mt ~= t1 then
            return
        end

        for _, value in currTable do
            if typeof(value) == "table" then
                helper(value)
            end
        end

        if not table.isfrozen(currTable) then
            table.freeze(currTable)
        end

        return currTable
    end

    return helper(currTable)
end

function TableUtils.shuffleInPlace(list)
    for i = #list, 2, -1 do
        local v1 = math.random(i)
        local v2 = list[v1]
        local v3 = list[i]

        list[i] = v2
        list[v1] = v3
    end
end

function TableUtils.filter(list, callback)
    local t5 = {}

    for i = 1, #list do
        if callback(list[i]) then
            table.insert(t5, list[i])
        end
    end

    return t5
end

function TableUtils.map(list, callback)
    local t6 = {}

    for i = 1, #list do
        table.insert(t6, callback(list[i]))
    end

    return t6
end

function TableUtils.sum(list)
    local total = 0

    for i = 1, #list do
        total += list[i]
    end

    return total
end

function TableUtils.weightedRandom(list: table, p5: number?)
    p5 = p5 or TableUtils.sum(list)
    assert(p5)

    local v4 = p5 * random:NextNumber()

    for i = 1, #list do
        v4 -= list[i]

        if v4 <= 0 then
            return i
        end
    end

    error("Couldn't find value")
end

function TableUtils.hasDesiredValuesShallow(p6, p7)
    for key, value in pairs(p7) do
        if p6[key] ~= value then
            return false
        end
    end

    return true
end

function TableUtils.deepCompareTables(p8, p9, p10, p11)
    assert(typeof(p8) == "table", "t1 is not a table")
    assert(typeof(p9) == "table", "t2 is not a table")

    local function valueCompareLogic(p12, p13, p14, p15)
        local v8 = not p14

        if typeof(p12) ~= typeof(p13) then
            return false
        end

        if typeof(p12) ~= "table" then
            if v8 and p12 ~= p13 then
                return false
            end
        elseif not TableUtils.deepCompareTables(p12, p13, p14, p15) then
            return false
        end

        return true
    end

    local n1 = 0
    local n2 = 0

    for _, _ in pairs(p9) do
        n2 += 1
    end

    for _, _ in pairs(p8) do
        n1 += 1
    end

    local v5 = n1 == #p8

    if v5 ~= (n2 == #p9) then
        return false
    end

    local v6 = not p10 or p11 or not v5
    local v7 = not p10

    if v6 and n1 ~= n2 then
        return false
    end

    if not v5 then
        for key, value in pairs(p8) do
            if not p9[key] then
                if v6 then
                    return false
                end
            else
                local v9 = p9[key]

                if typeof(value) ~= typeof(v9)
                    or not (if typeof(value) ~= "table" then p10 or value == v9 else TableUtils.deepCompareTables(value, v9, p10, p11)) then
                    return false
                end
            end
        end
    else
        if v7 then
            for key, value in pairs(p8) do
                local v10 = p9[key]

                if typeof(value) ~= typeof(v10)
                    or not (if typeof(value) ~= "table" then p10 or value == v10 else TableUtils.deepCompareTables(value, v10, p10, p11)) then
                    return false
                end
            end
        end

        for _, value in pairs(p8) do
            local v11 = p9[1]

            if typeof(value) ~= typeof(v11)
                or typeof(value) == "table" and not TableUtils.deepCompareTables(value, v11, true, p11) then
                return false
            end
        end

        for _, value in pairs(p9) do
            local v12 = p8[1]

            if typeof(value) ~= typeof(v12)
                or typeof(value) == "table" and not TableUtils.deepCompareTables(value, v12, true, p11) then
                return false
            end
        end
    end

    return true
end

function TableUtils.deepCheckSubset(p16, p17, p18)
    assert(typeof(p16) == "table", "t1 is not a table")
    assert(typeof(p17) == "table", "t2 is not a table")

    local n3 = 0
    local n4 = 0

    for _, _ in pairs(p17) do
        n4 += 1
    end

    for _, _ in pairs(p16) do
        n3 += 1
    end

    if n3 < n4 then
        return false
    end

    for key, value in pairs(p17) do
        if not p16[key] or typeof(value) ~= typeof(p16[key]) then
            return false
        end

        if typeof(value) ~= "table" then
            if not p18 and value ~= p16[key] then
                return false
            end
        elseif not TableUtils.deepCheckSubset(value, p16[key], p18) then
            return false
        end
    end

    return true
end

function TableUtils.deepCopy(p19, p20)
    p20 = p20 or {}
    assert(p20)

    if type(p19) ~= "table" then
        return p19
    end

    if p20[p19] then
        return p20[p19]
    end

    local t7 = {}

    p20[p19] = t7

    for key, value in next, p19 do
        t7[TableUtils.deepCopy(key, p20)] = TableUtils.deepCopy(value, p20)
    end

    return t7
end

local function v13(_, _)
    return true
end

local t2 = {}

t2.boolean = "BoolValue"
t2.table = "Folder"
t2.Instance = "ObjectValue"

local t3 = {}

function t3.EnumItem(_, p24)
    return {
        instanceType = "StringValue",
        serializedValue = p24.Name,
        attributes = {
            _ValueType = "EnumItem",
            _EnumType = tostring(p24.EnumType)
        }
    }
end

function t3.Vector2(_, p26: Vector2)
    return {
        instanceType = "Vector3Value",
        serializedValue = Vector3.new(p26.X, p26.Y, 0),
        attributes = {
            _ValueType = "Vector2"
        }
    }
end

local t4 = {}

function t4.EnumItem(instance)
    local _EnumType = instance:GetAttribute("_EnumType")

    return Enum[_EnumType][instance.Value]
end

function t4.Vector2(instance)
    return Vector2.new(instance.Value.X, instance.Value.Y)
end

local function getSerializedTypeAndValue(p27, p28)
    local valueType = typeof(p28)

    if typeof(p27) ~= "number" and typeof(p27) ~= "string" then
        error("Cannot serialize non-string/number key")
    end

    local t8 = {
        _KeyType = typeof(p27)
    }

    if t3[valueType] then
        local v15 = t3[valueType](p27, p28)

        for key, attribute in t8 do
            v15.attributes[key] = attribute
        end

        return v15.instanceType, v15.serializedValue, v15.attributes
    end

    local v14 = (t2[valueType] or valueType .. "Value"):gsub("^%l", string.upper)

    t8._ValueType = valueType

    return v14, p28, t8
end

local function deserializeValue(value)
    local _ValueType = value:GetAttribute("_ValueType")

    return t4[_ValueType] and t4[_ValueType](value) or value.Value
end

function TableUtils.observeObjectValuesChanged(rootFolder, callback)
    assert(rootFolder and rootFolder:IsA("Instance"), "Invalid rootFolder passed")

    local function handleUpdate()
        callback(
            TableUtils.createTableFromObjectValues(rootFolder),
            (rootFolder:GetAttribute("_TableUtilsLastUpdated"))
        )
    end

    local connection = rootFolder:GetAttributeChangedSignal("_TableUtilsLastUpdated"):Connect(handleUpdate)

    callback(TableUtils.createTableFromObjectValues(rootFolder), (rootFolder:GetAttribute("_TableUtilsLastUpdated")))

    return connection
end

function TableUtils.createObjectValuesFromTable(originalTable: table, filterPredicate: ((...any) -> ...any)?, Folder)
    assert(typeof(originalTable) == "table", "Incorrect originalTable type passed")
    assert(typeof(filterPredicate) == "function" or filterPredicate == nil, "Incorrect filterPredicate type passed")
    assert(Folder == nil or Folder:IsA("Instance"), "Incorrect rootFolder type passed")
    filterPredicate = filterPredicate or v13
    Folder = Folder or Instance.new("Folder")

    if not Folder or not filterPredicate then
        error("no folder")
    end

    local function recursiveCreateObjectValuesFromTable(p29, parent)
        local t9 = {}

        for _, child in parent:GetChildren() do
            t9[child.Name] = child
        end

        for key, v16 in p29 do
            if filterPredicate(key, v16) then
                local child = parent:FindFirstChild((tostring(key)))
                local className, value, v17 = getSerializedTypeAndValue(key, v16)

                if child and child.ClassName ~= className then
                    child:Destroy()
                    child = nil
                end

                if not child then
                    child = Instance.new(className)
                    child.Name = tostring(key)
                else
                    t9[child.Name] = nil
                end

                if className ~= "Folder" then
                    child.Value = value
                end

                for attribute, v18 in v17 do
                    child:SetAttribute(attribute, v18)
                end

                if typeof(v16) == "table" then
                    recursiveCreateObjectValuesFromTable(v16, child)
                end

                if not child.Parent then
                    child.Parent = parent
                end
            end
        end

        for _, value in t9 do
            value:Destroy()
        end
    end

    recursiveCreateObjectValuesFromTable(originalTable, Folder)
    task.delay(0, function()
        Folder:SetAttribute("_TableUtilsLastUpdated", workspace:GetServerTimeNow())
    end)

    return Folder
end

function TableUtils.createTableFromObjectValues(objectValues)
    assert(typeof(objectValues) == "Instance", "Invalid objectValues passed")

    local function recursiveCreateTableFromObjectValues(objectValues)
        local t10 = {}

        for _, child in objectValues:GetChildren() do
            local v19 = child:GetAttribute("_KeyType") == "number" and tonumber(child.Name) or child.Name

            if child:IsA("Folder") then
                t10[v19] = recursiveCreateTableFromObjectValues(child)
            else
                local _ValueType = child:GetAttribute("_ValueType")

                t10[v19] = t4[_ValueType] and t4[_ValueType](child) or child.Value
            end
        end

        return t10
    end

    return (recursiveCreateTableFromObjectValues(objectValues))
end

function TableUtils.isValidSequentialArray(array)
    local n5 = 0

    for v20, _ in array do
        if typeof(v20) ~= "number" or v20 ~= n5 + 1 then
            return false
        end

        n5 = v20
    end

    return #array == n5
end

function TableUtils.insertDesc(list, value: number)
    local v21 = #list + 1

    for i = #list, 1, -1 do
        if value < list[i] then
            break
        end

        v21 = i
    end

    return v21
end

function TableUtils.insertAsc(list, value: number)
    local n6 = 0

    for i = 1, #list do
        if value < list[i] then
            break
        end

        n6 = i
    end

    return n6 + 1
end

function TableUtils.concat(p30: table, p31: table)
    local v22 = #p30 + #p31
    local v23 = table.create(v22)

    table.move(p30, 1, #p30, 1, v23)
    table.move(p31, 1, #p31, #p30 + 1, v23)

    return v23
end

function TableUtils.concatInPlace(p32: table, p33: table)
    table.move(p33, 1, #p33, #p32 + 1, p32)
end

function TableUtils.mergeDeepInPlace(from: table, to: table)
    assert(type(from) == "table", "The 'from' parameter must be a table.")
    assert(type(to) == "table", "The 'to' parameter must be a table.")

    for key, value in from do
        if type(value) == "table" and type(to[key]) == "table" then
            TableUtils.mergeDeepInPlace(value, to[key])
        else
            to[key] = value
        end
    end
end

function TableUtils.deepFreeze(p34)
    if typeof(p34) == "table" then
        if not table.isfrozen(p34) then
            table.freeze(p34)
        end

        for _, value in p34 do
            TableUtils.deepFreeze(value)
        end
    end
end

return TableUtils
