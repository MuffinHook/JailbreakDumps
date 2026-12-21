local Util = require(script.Parent.Util)

local function unescapeOperators(rawValue)
    for _, value in ipairs({ "%.", "%?", "%*", "%*%*" }) do
        rawValue = rawValue:gsub("\\" .. value, value:gsub("%%", ""))
    end

    return rawValue
end

local Argument = {}

Argument.__index = Argument

function Argument.new(command, object, rawValue)
    local self = {
        Type = nil,
        Prefix = "",
        TextSegmentInProgress = "",
        RawSegmentsAreAutocomplete = false,
        Command = command,
        Name = object.Name,
        Object = object,
        Required = object.Default == nil and object.Optional ~= true,
        Executor = command.Executor,
        RawValue = rawValue,
        RawSegments = {},
        TransformedValues = {}
    }

    if type(object.Type) == "table" then
        self.Type = object.Type
    else
        local PrefixedUnionType, PrefixedUnionType2, PrefixedUnionType3 = Util.ParsePrefixedUnionType(
            command.Cmdr.Registry:GetTypeName(object.Type),
            rawValue
        )

        self.Type = command.Dispatcher.Registry:GetType(PrefixedUnionType)
        self.RawValue = PrefixedUnionType2
        self.Prefix = PrefixedUnionType3

        if self.Type == nil then
            error((`[Cmdr] {self.Name or "none"} has an unregistered type %q`):format(PrefixedUnionType or "<none>"))
        end
    end

    setmetatable(self, Argument)
    self:Transform()

    return self
end

function Argument.GetDefaultAutocomplete(self)
    if self.Type.Autocomplete then
        local v1, v2 = self.Type.Autocomplete(self:TransformSegment(""))

        return v1, v2 or {}
    end

    return {}
end

function Argument.Transform(self)
    if #self.TransformedValues ~= 0 then
        return
    end

    local RawValue = self.RawValue

    if self.Type.ArgumentOperatorAliases then
        RawValue = self.Type.ArgumentOperatorAliases[RawValue] or RawValue
    end

    if RawValue == "." and self.Type.Default then
        RawValue = self.Type.Default(self.Executor) or ""
        self.RawSegmentsAreAutocomplete = true
    end

    if RawValue == "?" and self.Type.Autocomplete then
        local DefaultAutocomplete, DefaultAutocomplete2 = self:GetDefaultAutocomplete()

        if not DefaultAutocomplete2.IsPartial and #DefaultAutocomplete > 0 then
            RawValue = DefaultAutocomplete[math.random(1, #DefaultAutocomplete)]
            self.RawSegmentsAreAutocomplete = true
        end
    end

    if self.Type.Listable and #self.RawValue > 0 then
        local v3 = RawValue:match("^%?(%d+)$")

        if v3 then
            local num = tonumber(v3)

            if num and num > 0 then
                local t2 = {}
                local DefaultAutocomplete, DefaultAutocomplete2 = self:GetDefaultAutocomplete()

                if not DefaultAutocomplete2.IsPartial and #DefaultAutocomplete > 0 then
                    for _ = 1, math.min(num, #DefaultAutocomplete) do
                        table.insert(t2, table.remove(DefaultAutocomplete, math.random(1, #DefaultAutocomplete)))
                    end

                    RawValue = table.concat(t2, ",")
                    self.RawSegmentsAreAutocomplete = true
                end
            end
        elseif RawValue == "*" or RawValue == "**" then
            local DefaultAutocomplete, DefaultAutocomplete2 = self:GetDefaultAutocomplete()

            if not DefaultAutocomplete2.IsPartial and #DefaultAutocomplete > 0 then
                if RawValue == "**" and self.Type.Default then
                    local v4 = self.Type.Default(self.Executor) or ""

                    for i, value in ipairs(DefaultAutocomplete) do
                        if value == v4 then
                            table.remove(DefaultAutocomplete, i)
                        end
                    end
                end

                RawValue = table.concat(DefaultAutocomplete, ",")
                self.RawSegmentsAreAutocomplete = true
            end
        end

        local rawValue = unescapeOperators(RawValue)
        local t1 = Util.SplitStringSimple(rawValue, ",")

        if #t1 == 0 then
            t1 = { "" }
        end

        if rawValue:sub(#rawValue, #rawValue) == "," then
            t1[#t1 + 1] = ""
        end

        for i, value in ipairs(t1) do
            self.RawSegments[i] = value
            self.TransformedValues[i] = { self:TransformSegment(value) }
        end

        self.TextSegmentInProgress = t1[#t1]
    else
        local rawValue = unescapeOperators(RawValue)

        self.RawSegments[1] = unescapeOperators(rawValue)
        self.TransformedValues[1] = { self:TransformSegment(rawValue) }
        self.TextSegmentInProgress = self.RawValue
    end
end

function Argument.TransformSegment(self, p4)
    if self.Type.Transform then
        return self.Type.Transform(p4, self.Executor)
    end

    return p4
end

function Argument.GetTransformedValue(self: table, p6: number)
    return unpack(self.TransformedValues[p6])
end

function Argument.Validate(self: table, p8: boolean?)
    if self.RawValue == nil or #self.RawValue == 0 and self.Required == false then
        return true
    end

    if self.Required then
        if self.RawSegments[1] == nil or #self.RawSegments[1] == 0 then
            return false, "This argument is required."
        end

        if not self.Type.Validate and not self.Type.ValidateOnce then
            return true
        end

        for i = 1, #self.TransformedValues do
            if self.Type.Validate then
                local v5, v6 = self.Type.Validate(self:GetTransformedValue(i))

                if not v5 then
                    return v5, v6 or "Invalid value"
                end
            end

            if p8 and self.Type.ValidateOnce then
                local v7, v8 = self.Type.ValidateOnce(self:GetTransformedValue(i))

                if not v7 then
                    return v7, v8
                end
            end
        end
    else
        if not self.Type.Validate and not self.Type.ValidateOnce then
            return true
        end

        TransformedValues = self.TransformedValues

        for i = 1, #TransformedValues do
            if self.Type.Validate then
                local v5, v6 = self.Type.Validate(self:GetTransformedValue(i))

                if not v5 then
                    return v5, v6 or "Invalid value"
                end
            end

            if p8 and self.Type.ValidateOnce then
                local v7, v8 = self.Type.ValidateOnce(self:GetTransformedValue(i))

                if not v7 then
                    return v7, v8
                end
            end
        end
    end

    return true
end

function Argument.GetAutocomplete(self)
    if self.Type.Autocomplete then
        return self.Type.Autocomplete(self:GetTransformedValue(#self.TransformedValues))
    end

    return {}
end

function Argument.ParseValue(self: table, i: number)
    if self.Type.Parse then
        return self.Type.Parse(self:GetTransformedValue(i))
    end

    return self:GetTransformedValue(i)
end

function Argument.GetValue(self)
    if #self.RawValue == 0 and not self.Required and self.Object.Default ~= nil then
        return self.Object.Default
    end

    if not self.Type.Listable then
        return self:ParseValue(1)
    end

    local seen = {}

    for i = 1, #self.TransformedValues do
        local Value = self:ParseValue(i)

        if type(Value) ~= "table" then
            error(`[Cmdr] Listable types must return a table from Parse {self.Type.Name}`)
        end

        for _, value in pairs(Value) do
            seen[value] = true
        end
    end

    local value = {}

    for key in pairs(seen) do
        value[#value + 1] = key
    end

    return value
end

return Argument
