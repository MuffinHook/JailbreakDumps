local TextService = game:GetService("TextService")
local Util = {}

function Util.MakeDictionary(list: table)
    local seen = {}

    for i = 1, #list do
        seen[list[i]] = true
    end

    return seen
end

function Util.DictionaryKeys(p1: table)
    local keys = {}

    for key in pairs(p1) do
        table.insert(keys, key)
    end

    return keys
end

local function transformInstanceSet(list)
    local t2 = {}

    for i = 1, #list do
        t2[i] = list[i].Name
    end

    return t2, list
end

function Util.MakeFuzzyFinder(p2)
    local t3
    local t4 = {}

    if typeof(p2) == "Enum" then
        p2 = p2:GetEnumItems()
    end

    if typeof(p2) == "Instance" then
        local Children = p2:GetChildren()
        local t5 = {}

        for i = 1, #Children do
            t5[i] = Children[i].Name
        end

        t3 = t5
        t4 = Children
    elseif typeof(p2) == "table" then
        if typeof(p2[1]) == "Instance"
            or typeof(p2[1]) == "EnumItem"
            or typeof(p2[1]) == "table" and typeof(p2[1].Name) == "string" then
            local t6 = {}

            for i = 1, #p2 do
                t6[i] = p2[i].Name
            end

            t3 = t6
            t4 = p2
        elseif type(p2[1]) == "string" then
            t3 = p2
        elseif p2[1] ~= nil then
            error("[Cmdr] MakeFuzzyFinder only accepts tables of instances or strings.")
        else
            t3 = {}
        end
    else
        error("[Cmdr] MakeFuzzyFinder only accepts a table, Enum, or Instance.")
    end

    return function(str: string, p3: boolean?, p4: boolean?)
        local t7 = {}

        for key, value in pairs(t3) do
            local v1 = t4 and t4[key] or value

            if value:lower() == str:lower() then
                if p3 then
                    return v1
                end

                table.insert(t7, 1, v1)
            elseif p4 then
                if value:lower():sub(1, #str) == str:lower() then
                    t7[#t7 + 1] = v1
                end
            elseif value:lower():find(str:lower(), 1, true) then
                t7[#t7 + 1] = v1
            end
        end

        if p3 then
            return t7[1]
        end

        return t7
    end
end

function Util.GetNames(list)
    local names = {}

    for i = 1, #list do
        names[i] = list[i].Name or tostring(list[i])
    end

    return names
end

function Util.SplitStringSimple(p5: string, p6: string?)
    if p6 == nil then
        p6 = "%s"
    end

    local t8 = {}
    local n1 = 1
    local v2

    for match in string.gmatch(p5, v2) do
        t8[n1] = match
        n1 += 1
    end

    return t8
end

local function charCode(p7)
    return utf8.char((tonumber(p7, 16)))
end

function Util.ParseEscapeSequences(str: string)
    return str:gsub("\\(.)", {
        t = "\t",
        n = "\n"
    }):gsub("\\u(%x%x%x%x)", charCode):gsub("\\x(%x%x)", charCode)
end

function Util.EncodeEscapedOperator(str: string, str2: string)
    local v3 = str2:sub(1, 1)
    local v4 = str2:gsub(".", "%%%1")

    return str:gsub("(" .. ("%" .. v3) .. "+)(" .. v4 .. ")", function(p8, p9)
        return (p8:sub(1, #p8 - 1) .. p9):gsub(".", function(p10)
            return "\\u" .. string.format("%04x", string.byte(p10), 16)
        end)
    end)
end

local t1 = { "&&", "||", ";" }

function Util.EncodeEscapedOperators(str: string)
    for _, value in ipairs(t1) do
        str = Util.EncodeEscapedOperator(str, value)
    end

    return str
end

local function encodeControlChars(str)
    return (str:gsub("\\\\", "___!CMDR_ESCAPE!___"):gsub("\\\"", "___!CMDR_QUOTE!___"):gsub("\\'", "___!CMDR_SQUOTE!___"):gsub("\\\n", "___!CMDR_NL!___"))
end

local function decodeControlChars(str)
    return (str:gsub("___!CMDR_ESCAPE!___", "\\"):gsub("___!CMDR_QUOTE!___", "\""):gsub("___!CMDR_NL!___", "\n"))
end

function Util.SplitString(str: string, p11: number)
    str = str:gsub("\\\\", "___!CMDR_ESCAPE!___"):gsub("\\\"", "___!CMDR_QUOTE!___"):gsub("\\'", "___!CMDR_SQUOTE!___"):gsub("\\\n", "___!CMDR_NL!___")
    p11 = p11 or (1/0)

    local t9 = {}
    local EscapeSequences, v5

    for match in str:gmatch("[^ ]+") do
        local EscapeSequences2 = Util.ParseEscapeSequences(match)
        local v6 = EscapeSequences2:match("^(['\"])")
        local v7 = EscapeSequences2:match("(['\"])$")
        local v8 = EscapeSequences2:match("(\\*)['\"]$")

        if v6 and not v5 and not v7 then
            EscapeSequences = EscapeSequences2
            v5 = v6
        elseif EscapeSequences then
            if v7 == v5 and #v8 % 2 == 0 then
                EscapeSequences2 = EscapeSequences .. " " .. EscapeSequences2
                EscapeSequences = nil
                v5 = nil
            elseif EscapeSequences then
                EscapeSequences ..= " " .. EscapeSequences2
            end
        elseif EscapeSequences then
            EscapeSequences ..= " " .. EscapeSequences2
        end

        if not EscapeSequences then
            t9[#t9 + (if p11 < #t9 then 0 else 1)] = EscapeSequences2:gsub("^(['\"])", ""):gsub("(['\"])$", ""):gsub("___!CMDR_ESCAPE!___", "\\"):gsub("___!CMDR_QUOTE!___", "\""):gsub("___!CMDR_NL!___", "\n")
        end
    end

    if EscapeSequences then
        t9[#t9 + (if p11 < #t9 then 0 else 1)] = EscapeSequences:gsub("___!CMDR_ESCAPE!___", "\\"):gsub("___!CMDR_QUOTE!___", "\""):gsub("___!CMDR_NL!___", "\n")
    end

    return t9
end

function Util.MashExcessArguments(list: table, p12: number)
    local t10 = {}

    for i = 1, #list do
        if p12 < i then
            t10[p12] = ("%s %s"):format(t10[p12] or "", list[i])
        else
            t10[i] = list[i]
        end
    end

    return t10
end

function Util.TrimString(p13: string)
    local _, v9 = string.find(p13, "^%s*")

    if v9 == #p13 then
        return ""
    end

    return string.match(p13, ".*%S", v9 + 1)
end

function Util.GetTextSize(p14: string, gui, textSize: Vector2?)
    return TextService:GetTextSize(p14, gui.TextSize, gui.Font, textSize or Vector2.new(gui.AbsoluteSize.X, 0))
end

function Util.MakeEnumType(p15: string, p16)
    local FuzzyFinder = Util.MakeFuzzyFinder(p16)

    return {
        Validate = function(p17)
            return FuzzyFinder(p17, true) ~= nil, ("Value %q is not a valid %s."):format(p17, p15)
        end,
        Autocomplete = function(p18)
            local list = FuzzyFinder(p18)

            return type(list[1]) ~= "string" and Util.GetNames(list) or list
        end,
        Parse = function(p19)
            return FuzzyFinder(p19, true)
        end
    }
end

function Util.ParsePrefixedUnionType(p20: string, p21: string)
    local v10 = Util.SplitStringSimple(p20)
    local t11 = {}

    for i = 1, #v10, 2 do
        t11[#t11 + 1] = {
            prefix = v10[i - 1] or "",
            type = v10[i]
        }
    end

    table.sort(t11, function(a, b)
        return #a.prefix > #b.prefix
    end)

    for i = 1, #t11 do
        local v11 = t11[i]

        if p21:sub(1, #v11.prefix) == v11.prefix then
            return v11.type, p21:sub(#v11.prefix + 1), v11.prefix
        end
    end
end

function Util.MakeListableType(p22, p23)
    local listableType = {
        Listable = true,
        Transform = p22.Transform,
        Validate = p22.Validate,
        ValidateOnce = p22.ValidateOnce,
        Autocomplete = p22.Autocomplete,
        Default = p22.Default,
        ArgumentOperatorAliases = p22.ArgumentOperatorAliases,
        Parse = function(...)
            return { p22.Parse(...) }
        end
    }

    if p23 then
        for key, value in pairs(p23) do
            listableType[key] = value
        end
    end

    return listableType
end

local function encodeCommandEscape(str)
    return (str:gsub("\\%$", "___!CMDR_DOLLAR!___"))
end

local function decodeCommandEscape(str)
    return (str:gsub("___!CMDR_DOLLAR!___", "$"))
end

function Util.RunCommandString(p24, EscapeSequences: string)
    EscapeSequences = Util.ParseEscapeSequences(EscapeSequences)
    EscapeSequences = Util.EncodeEscapedOperators(EscapeSequences)

    local v12 = EscapeSequences:split("&&")
    local str = ""

    for i, value in ipairs(v12) do
        local v13 = str:gsub("%$", "\\x24"):gsub("%%", "%%%%")
        local v14 = value:gsub("||", str:find("%s") and ("%q"):format(v13) or v13)

        str = tostring(p24:EvaluateAndRun((Util.RunEmbeddedCommands(p24, v14))))

        if i == #v12 then
            return str
        end
    end
end

function Util.RunEmbeddedCommands(p25, str)
    str = str:gsub("\\%$", "___!CMDR_DOLLAR!___")

    local t12 = {}

    for match in str:gmatch("$(%b{})") do
        local v15 = true
        local EscapeSequences = match:sub(2, #match - 1)

        if EscapeSequences:match("^{.+}$") then
            v15 = false
            EscapeSequences = EscapeSequences:sub(2, #EscapeSequences - 1)
        end

        t12[match] = Util.RunCommandString(p25, EscapeSequences)

        if v15 and (t12[match]:find("%s") or t12[match] == "") then
            t12[match] = string.format("%q", t12[match])
        end
    end

    return (str:gsub("$(%b{})", t12):gsub("___!CMDR_DOLLAR!___", "$"))
end

function Util.SubstituteArgs(p26, rawArguments)
    p26 = p26:gsub("\\%$", "___!CMDR_DOLLAR!___")

    if type(rawArguments) == "table" then
        for i = 1, #rawArguments do
            local str = tostring(i)

            rawArguments[str] = rawArguments[i]

            if rawArguments[str]:find("%s") then
                rawArguments[str] = string.format("%q", rawArguments[str])
            end
        end
    end

    return (p26:gsub("($%d+)%b{}", "%1"):gsub("$(%w+)", rawArguments):gsub("___!CMDR_DOLLAR!___", "$"))
end

function Util.MakeAliasCommand(p27: string, str: string)
    local name, v16 = unpack(p27:split("|"))
    local args = {}

    str = Util.EncodeEscapedOperators(str)

    local seen = {}

    for match in str:gmatch("$(%d+)") do
        if seen[match] == nil then
            seen[match] = true

            local v17 = str:match(`${match}(%b\{})`)
            local v18, v19, v20

            if v17 then
                v18, v19, v20 = unpack(v17:sub(2, #v17 - 1):split("|"))
            end

            local optional = v18 and not not v18:match("%?$")

            table.insert(args, {
                Type = if v18 then v18:match("^%w+") else "string",
                Name = v19 or `Argument {match}`,
                Description = v20 or "",
                Optional = optional
            })
        end
    end

    return {
        Group = "UserAlias",
        Name = name,
        Aliases = {},
        Description = `<Alias> {v16 or str}`,
        Args = args,
        ClientRun = function(context)
            return Util.RunCommandString(context.Dispatcher, Util.SubstituteArgs(str, context.RawArguments))
        end
    }
end

function Util.MakeSequenceType(p28)
    p28 = p28 or {}
    assert(
        p28.Parse ~= nil or p28.Constructor ~= nil,
        "[Cmdr] MakeSequenceType: Must provide one of: Constructor, Parse"
    )
    p28.TransformEach = p28.TransformEach or function(...)
        return ...
    end
    p28.ValidateEach = p28.ValidateEach or function()
        return true
    end

    return {
        Prefixes = p28.Prefixes,
        Transform = function(p29)
            return Util.Map(Util.SplitPrioritizedDelimeter(p29, { ",", "%s" }), function(p30)
                return p28.TransformEach(p30)
            end)
        end,
        Validate = function(p31)
            if p28.Length and #p31 > p28.Length then
                return false, ("Maximum of %d values allowed in sequence"):format(p28.Length)
            end

            for i = 1, p28.Length or #p31 do
                local v21, v22 = p28.ValidateEach(p31[i], i)

                if not v21 then
                    return false, v22
                end
            end

            return true
        end,
        Parse = p28.Parse or function(p32)
            return p28.Constructor(unpack(p32))
        end
    }
end

function Util.SplitPrioritizedDelimeter(p33: string, list: table)
    for i, value in ipairs(list) do
        if p33:find(value) or i == #list then
            return Util.SplitStringSimple(p33, value)
        end
    end
end

function Util.Map(list, callback)
    local t13 = {}

    for i, value in ipairs(list) do
        t13[i] = callback(value, i)
    end

    return t13
end

function Util.Each(callback, ...)
    local t14 = {}

    for i, value in ipairs({ ... }) do
        t14[i] = callback(value)
    end

    return unpack(t14)
end

function Util.EmulateTabstops(p34, p35)
    local n2 = 0
    local count = #p34
    local v23 = table.create(count)

    for i = 1, count do
        local v24 = string.sub(p34, i, i)

        if v24 == "\t" then
            local v25 = p35 - n2 % p35

            table.insert(v23, string.rep(" ", v25))
            n2 += v25
        else
            table.insert(v23, v24)

            if v24 == "\n" then
                n2 = 0
            elseif v24 ~= "\r" then
                n2 += 1
            end
        end
    end

    return table.concat(v23)
end

function Util.Mutex()
    local t15 = {}
    local v26 = false

    return function()
        if v26 then
            table.insert(t15, coroutine.running())
            coroutine.yield()
        else
            v26 = true
        end

        return function()
            if #t15 > 0 then
                coroutine.resume(table.remove(t15, 1))
            else
                v26 = false
            end
        end
    end
end

return Util
