local _ipairs = ipairs
local _next = next
local _pcall = pcall
local _game = game
local _workspace = workspace
local _tostring = tostring
local _tonumber = tonumber
local _getmetatable = getmetatable
local format = string.format
local char = string.char
local gsub = string.gsub
local match = string.match
local rep = string.rep
local sub = string.sub
local gmatch = string.gmatch
local find = table.find
local concat = table.concat
local clone = table.clone
local insert = table.insert
local huge = math.huge
local v1 = typeof or type
local t1 = {
    "and",
    "break",
    "do",
    "else",
    "elseif",
    "end",
    "false",
    "for",
    "function",
    "if",
    "in",
    "local",
    "nil",
    "not",
    "or",
    "repeat",
    "return",
    "then",
    "true",
    "until",
    "while",
    "continue"
}
local self = setmetatable({}, {
    __mode = "k"
})

for _, value in pairs(t1) do
    self[value] = true
end

local v2 = find or function(p1, p2)
    for v4, v5 in _ipairs(p1) do
        if v5 == p2 then
            return v4
        end
    end
end
local v3 = clone or function(p3)
    local t3 = {}

    for key, value in pairs(p3) do
        t3[key] = value
    end

    return t3
end

local function CheckType(p4, p5, ...)
    local args = { ... }
    local v6 = v1(p4)

    if not v2(args, v6) then
        error(format("LuaEncode: Incorrect type for `%s`: `%s` expected, got `%s`", p5, concat(args, ", "), v6), 0)
    end

    return p4
end

local t2 = {
    ["\""] = "\\\"",
    ["\\"] = "\\\\",
    ["\7"] = "\\a",
    ["\8"] = "\\b",
    ["\t"] = "\\t",
    ["\n"] = "\\n",
    ["\11"] = "\\v",
    ["\12"] = "\\f",
    ["\r"] = "\\r"
}

for i = 0, 255 do
    local v7 = char(i)

    if not t2[v7] and (i < 32 or i > 126) then
        t2[v7] = "\\" .. i
    end
end

local function SerializeString(p6)
    return "\"" .. gsub(p6, "[%z\\\"\1-\31-�]", t2) .. "\""
end

local function CommentBlock(p7)
    local v8 = ""

    for v9 in gmatch(p7, "%](=*)%]") do
        if #v9 >= #v8 then
            v8 = v9 .. "="
        end
    end

    return "--[" .. v8 .. "[" .. p7 .. "]" .. v8 .. "]"
end

local function IsService(instance)
    local ok, result = _pcall(_game.FindService, _game, instance.ClassName)

    if ok and result then
        return true
    end

    return false
end

local function EvaluateInstancePath(instance, p8)
    p8 = p8 or ""

    local Name = instance.Name
    local ClassName = instance.ClassName
    local Parent = instance.Parent

    if Parent == _game then
        local ok, result = _pcall(_game.FindService, _game, instance.ClassName)

        if ok and result then
            p8 = ":GetService(" .. SerializeString(ClassName) .. ")" .. p8
        else
            p8 = if not self[Name] and match(Name, "^[A-Za-z_][A-Za-z0-9_]*$") then "." .. Name .. p8 else "[" .. SerializeString(Name) .. "]" .. p8
        end
    else
        p8 = if not self[Name] and match(Name, "^[A-Za-z_][A-Za-z0-9_]*$") then "." .. Name .. p8 else "[" .. SerializeString(Name) .. "]" .. p8
    end

    if not Parent then
        return
    end

    if Parent == _game then
        p8 = "game" .. p8

        return p8
    end

    if Parent == _workspace then
        p8 = "workspace" .. p8

        return p8
    end

    return EvaluateInstancePath(Parent, p8)
end

local function LuaEncode(p9, p10)
    CheckType(p9, "inputTable", "table")
    CheckType(p10, "options", "table", "nil")

    if p10 then
        CheckType(p10.Prettify, "options.Prettify", "boolean", "nil")
        CheckType(p10.PrettyPrinting, "options.PrettyPrinting", "boolean", "nil")
        CheckType(p10.IndentCount, "options.IndentCount", "number", "nil")
        CheckType(p10.OutputWarnings, "options.OutputWarnings", "boolean", "nil")
        CheckType(p10.StackLimit, "options.StackLimit", "number", "nil")
        CheckType(p10.FunctionsReturnRaw, "options.FunctionsReturnRaw", "boolean", "nil")
        CheckType(p10.UseInstancePaths, "options.UseInstancePaths", "boolean", "nil")
        CheckType(p10._StackLevel, "options._StackLevel", "number", "nil")
        CheckType(p10._VisitedTables, "options._StackLevel", "table", "nil")
    end

    p10 = p10 or {}

    if p10.Prettify == nil and p10.PrettyPrinting ~= nil then
    end

    local v10 = p10.Prettify ~= nil and p10.Prettify or p10.PrettyPrinting and p10.PrettyPrinting
    local IndentCount = p10.IndentCount or v10 and 4 or 0
    local v11 = p10.OutputWarnings == nil or p10.OutputWarnings
    local StackLimit = p10.StackLimit or 500

    if p10.FunctionsReturnRaw ~= nil then
    end

    local FunctionsReturnRaw = p10.FunctionsReturnRaw
    local v12 = p10.UseInstancePaths == nil or p10.UseInstancePaths
    local _StackLevel = p10._StackLevel or 1
    local _VisitedTables = p10._VisitedTables

    if not _VisitedTables then
        _VisitedTables = {}
        _VisitedTables[p9] = true
    end

    if StackLimit <= _StackLevel then
        return "{--[[LuaEncode: Stack level limit of `" .. StackLimit .. "` reached]]}"
    end

    local v13 = if v10 then "\n" else ""
    local v14 = if v10 then ", " else ","
    local v15 = if v10 then " " else ""
    local v16 = rep(" ", IndentCount)
    local v17 = v10 and rep(v16, _StackLevel) or v16
    local v18 = #v17 > 0 and sub(v17, 1, -IndentCount - 1) or ""
    local n1 = 1
    local t4 = {}

    local function TypeCase(p11, p12)
        return (t4[p11](p12, false))
    end

    local function Args(...)
        local t5 = {}
        local _ = { ... }

        for _, value in pairs({}) do
            insert(t5, (t4[v1(value)](value, false)))
        end

        return concat(t5, v14)
    end

    local function Params(p13, p14)
        return "(function(v, p) for pn, pv in next, p do v[pn] = pv end return v end)(" .. concat({
            p13,
            (t4.table(p14, false))
        }, v14) .. ")"
    end

    t4.number = function(p15, p16)
        if p16 and p15 == n1 then
            n1 += 1

            return nil, true
        end

        if p15 == huge then
            return "math.huge"
        end

        if p15 == -huge then
            return "-math.huge"
        end

        return format("%.14g", p15)
    end
    t4.string = function(p17, p18)
        if p18 and not self[p17] and match(p17, "^[A-Za-z_][A-Za-z0-9_]*$") then
            return p17, true
        end

        return SerializeString(p17)
    end
    t4.table = function(p19, p20)
        if _VisitedTables[p19] then
            return format("{--[[LuaEncode: Duplicate reference%s]]}", if p19 == p9 then " (of parent)" else "")
        end

        _VisitedTables[p19] = true

        local v20 = v3(p10)

        if not p20 then
        end

        v20.Prettify = v10
        v20.IndentCount = if p20 then not v10 and IndentCount or 1 else IndentCount
        v20._StackLevel = if p20 then 1 else _StackLevel + 1
        v20._VisitedTables = _VisitedTables

        return LuaEncode(p19, v20)
    end
    t4.boolean = function(p21)
        return (_tostring(p21))
    end
    t4["nil"] = function(_)
        return "nil"
    end
    t4["function"] = function(callback)
        if FunctionsReturnRaw then
            return callback()
        end

        return "function() --[[LuaEncode: `options.FunctionsReturnRaw` false; can't serialize functions]] return end"
    end
    t4.Axes = function(p23)
        local t6 = {}
        local t7 = {
            ["Enum.Axis.X"] = p23.X,
            ["Enum.Axis.Y"] = p23.Y,
            ["Enum.Axis.Z"] = p23.Z
        }

        for key, value in pairs(t7) do
            if value then
                insert(t6, key)
            end
        end

        return "Axes.new(" .. concat(t6, v14) .. ")"
    end
    t4.BrickColor = function(p24)
        local v21 = v10

        if v21 then
            local Name = p24.Name

            v21 = t4.string(Name, false)
        end

        return "BrickColor.new(" .. v21 or p24.Number .. ")"
    end
    t4.CFrame = function(p25)
        return "CFrame.new(" .. Args(p25:components()) .. ")"
    end
    t4.CatalogSearchParams = function(p26)
        local t8 = {
            SearchKeyword = p26.SearchKeyword,
            MinPrice = p26.MinPrice,
            MaxPrice = p26.MaxPrice,
            SortType = p26.SortType,
            CategoryFilter = p26.CategoryFilter,
            BundleTypes = p26.BundleTypes,
            AssetTypes = p26.AssetTypes
        }

        return "(function(v, p) for pn, pv in next, p do v[pn] = pv end return v end)(" .. concat({
            "CatalogSearchParams.new()",
            (t4.table(t8, false))
        }, v14) .. ")"
    end
    t4.Color3 = function(color)
        return "Color3.new(" .. Args(color.R, color.G, color.B)
    end
    t4.ColorSequence = function(p27)
        local Keypoints = p27.Keypoints

        return "ColorSequence.new(" .. t4.table(Keypoints, false) .. ")"
    end
    t4.ColorSequenceKeypoint = function(p28)
        return "ColorSequenceKeypoint.new(" .. Args(p28.Time, p28.Value) .. ")"
    end
    t4.DateTime = function(p29)
        return "DateTime.fromUnixTimestamp(" .. p29.UnixTimestamp .. ")"
    end
    t4.DockWidgetPluginGuiInfo = function(p30)
        local v22 = _tostring(p30)

        return "DockWidgetPluginGuiInfo.new(" .. Args(
            Enum.InitialDockState[match(v22, "InitialDockState:(%w+)")],
            match(v22, "InitialEnabled:(%w+)") == "1",
            match(v22, "InitialEnabledShouldOverrideRestore:(%w+)") == "1",
            _tonumber((match(v22, "FloatingXSize:(%w+)"))),
            _tonumber((match(v22, "FloatingYSize:(%w+)"))),
            _tonumber((match(v22, "MinWidth:(%w+)"))),
            (_tonumber((match(v22, "MinHeight:(%w+)"))))
        ) .. ")"
    end
    t4.Enum = function(p31)
        return "Enum." .. _tostring(p31)
    end
    t4.EnumItem = function(p32)
        return (_tostring(p32))
    end
    t4.Enums = function(_)
        return "Enum"
    end
    t4.Faces = function(p34)
        local t9 = {}
        local t10 = {
            ["Enum.NormalId.Top"] = p34.Top,
            ["Enum.NormalId.Bottom"] = p34.Bottom,
            ["Enum.NormalId.Left"] = p34.Left,
            ["Enum.NormalId.Right"] = p34.Right,
            ["Enum.NormalId.Back"] = p34.Back,
            ["Enum.NormalId.Front"] = p34.Front
        }

        for key, value in pairs(t10) do
            if value then
                insert(t9, key)
            end
        end

        return "Faces.new(" .. concat(t9, v14) .. ")"
    end
    t4.FloatCurveKey = function(p35)
        return "FloatCurveKey.new(" .. Args(p35.Time, p35.Value, p35.Interpolation) .. ")"
    end
    t4.Font = function(p36)
        return "Font.new(" .. Args(p36.Family, p36.Weight, p36.Style) .. ")"
    end
    t4.Instance = function(instance)
        if v12 then
            local v25 = EvaluateInstancePath(instance)

            if v25 then
                return v25
            end
        end

        local ClassName = instance.ClassName
        local v23 = "Instance.new(" .. t4.string(ClassName, false) .. ")"
        local v24 = ""

        for v26 in gmatch(v23, "%](=*)%]") do
            if #v26 >= #v24 then
                v24 = v26 .. "="
            end
        end

        return "nil" .. v15 .. "--[" .. v24 .. "[" .. v23 .. "]" .. v24 .. "]"
    end
    t4.NumberRange = function(p37)
        return "NumberRange.new(" .. Args(p37.Min, p37.Max) .. ")"
    end
    t4.NumberSequence = function(p38)
        local Keypoints = p38.Keypoints

        return "NumberSequence.new(" .. t4.table(Keypoints, false) .. ")"
    end
    t4.NumberSequenceKeypoint = function(p39)
        return "NumberSequenceKeypoint.new(" .. Args(p39.Time, p39.Value, p39.Envelope) .. ")"
    end
    t4.OverlapParams = function(p40)
        local t11 = {
            FilterDescendantsInstances = p40.FilterDescendantsInstances,
            FilterType = p40.FilterType,
            MaxParts = p40.MaxParts,
            CollisionGroup = p40.CollisionGroup,
            RespectCanCollide = p40.RespectCanCollide
        }

        return "(function(v, p) for pn, pv in next, p do v[pn] = pv end return v end)(" .. concat({
            "OverlapParams.new()",
            (t4.table(t11, false))
        }, v14) .. ")"
    end
    t4.PathWaypoint = function(p41)
        return "PathWaypoint.new(" .. Args(p41.Position, p41.Action, p41.Label) .. ")"
    end
    t4.PhysicalProperties = function(p42)
        return "PhysicalProperties.new(" .. Args(
            p42.Density,
            p42.Friction,
            p42.Elasticity,
            p42.FrictionWeight,
            p42.ElasticityWeight
        ) .. ")"
    end
    t4.Random = function()
        return "Random.new()"
    end
    t4.Ray = function(p43)
        return "Ray.new(" .. Args(p43.Origin, p43.Direction) .. ")"
    end
    t4.RaycastParams = function(p44)
        local t12 = {
            FilterDescendantsInstances = p44.FilterDescendantsInstances,
            FilterType = p44.FilterType,
            IgnoreWater = p44.IgnoreWater,
            CollisionGroup = p44.CollisionGroup,
            RespectCanCollide = p44.RespectCanCollide
        }

        return "(function(v, p) for pn, pv in next, p do v[pn] = pv end return v end)(" .. concat({
            "RaycastParams.new()",
            (t4.table(t12, false))
        }, v14) .. ")"
    end
    t4.Rect = function(p45)
        return "Rect.new(" .. Args(p45.Min, p45.Max) .. ")"
    end
    t4.Region3 = function(part)
        local _CFrame = part.CFrame
        local Size = part.Size

        return "Region3.new(" .. Args(_CFrame * CFrame.new(-Size / 2), _CFrame * CFrame.new(Size / 2)) .. ")"
    end
    t4.Region3int16 = function(p46)
        return "Region3int16.new(" .. Args(p46.Min, p46.Max) .. ")"
    end
    t4.TweenInfo = function(p47)
        return "TweenInfo.new(" .. Args(
            p47.Time,
            p47.EasingStyle,
            p47.EasingDirection,
            p47.RepeatCount,
            p47.Reverses,
            p47.DelayTime
        ) .. ")"
    end
    t4.RotationCurveKey = function(p48)
        return "RotationCurveKey.new(" .. Args(p48.Time, p48.Value, p48.Interpolation) .. ")"
    end
    t4.UDim = function(p49)
        return "UDim.new(" .. Args(p49.Scale, p49.Offset) .. ")"
    end
    t4.UDim2 = function(p50)
        return "UDim2.new(" .. Args(p50.X.Scale, p50.X.Offset, p50.Y.Scale, p50.Y.Offset) .. ")"
    end
    t4.Vector2 = function(p51)
        return "Vector2.new(" .. Args(p51.X, p51.Y) .. ")"
    end
    t4.Vector2int16 = function(p52)
        return "Vector2int16.new(" .. Args(p52.X, p52.Y) .. ")"
    end
    t4.Vector3 = function(p53)
        return "Vector3.new(" .. Args(p53.X, p53.Y, p53.Z) .. ")"
    end
    t4.Vector3int16 = function(p54)
        return "Vector3int16.new(" .. Args(p54.X, p54.Y, p54.Z) .. ")"
    end
    t4.userdata = function(p55)
        if _getmetatable(p55) then
            return "newproxy(true)"
        end

        return "newproxy()"
    end

    local v19 = ""

    for key, value in pairs(p9) do
        local v27 = v1(key)
        local v28 = v1(value)

        if t4[v27] and t4[v28] then
            local v29 = v10 and v13 .. v17 or ""
            local v30 = false
            local v31, v32, v33 = _pcall(t4[v27], key, true)
            local ok, result = _pcall(t4[v28], value, false)

            if v31 and ok and result then
                v29 ..= (if v32 then (v33 and v32 or format("[%s]", v32)) .. (if v10 then " = " else "=") or "" else "") .. result
                v30 = true
            elseif v11 then
                local v34 = format(
                    "LuaEncode: Failed to encode %s of DataType `%s`: %s",
                    not v31 and "key" or not ok and "value" or "key/value",
                    v28,
                    not v31 and SerializeString(v32)
                        or not ok and SerializeString(result)
                        or "(Failed to get error message)"
                )
                local v35 = v29
                local v36 = ""

                for v37 in gmatch(v34, "%](=*)%]") do
                    if #v37 >= #v36 then
                        v36 = v37 .. "="
                    end
                end

                v29 = v35 .. "--[" .. v36 .. "[" .. v34 .. "]" .. v36 .. "]"
            end

            if _next(p9, key) then
                if v30 then
                    v29 ..= ","
                end
            else
                v29 ..= v13 .. v18
            end

            v19 ..= v29
        end
    end

    return "{" .. v19 .. "}"
end

return LuaEncode
