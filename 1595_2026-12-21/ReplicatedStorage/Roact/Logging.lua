local v1 = true
local seen = {}
local t1 = {}

local function indent(str, p1)
    local v2: string = ("\t"):rep(p1)

    return v2 .. str:gsub("\n", "\n" .. v2)
end

local function indentLines(list, p2)
    local t3 = {}

    for _, value in ipairs(list) do
        local v3 = ("\t"):rep(p2)

        table.insert(t3, v3 .. value:gsub("\n", "\n" .. v3))
    end

    return table.concat(t3, "\n")
end

local t2 = {}

function t2.__tostring(self)
    local t4 = { "LogInfo {" }
    local numErrors = #self.errors
    local numWarnings = #self.warnings
    local numInfos = #self.infos

    if numErrors + numWarnings + numInfos == 0 then
        table.insert(t4, "\t(no messages)")
    end

    if numErrors > 0 then
        table.insert(t4, ("\tErrors (%d) {"):format(numErrors))
        table.insert(t4, indentLines(self.errors, 2))
        table.insert(t4, "\t}")
    end

    if numWarnings > 0 then
        table.insert(t4, ("\tWarnings (%d) {"):format(numWarnings))
        table.insert(t4, indentLines(self.warnings, 2))
        table.insert(t4, "\t}")
    end

    if numInfos > 0 then
        table.insert(t4, ("\tInfos (%d) {"):format(numInfos))
        table.insert(t4, indentLines(self.infos, 2))
        table.insert(t4, "\t}")
    end

    table.insert(t4, "}")

    return table.concat(t4, "\n")
end

local function createLogInfo()
    local self = {
        errors = {},
        warnings = {},
        infos = {}
    }

    setmetatable(self, t2)

    return self
end

local Logging = {}

function Logging.capture(p4)
    local logInfo = createLogInfo()

    v1 = false
    seen[logInfo] = true

    local ok, result = pcall(p4)

    seen[logInfo] = nil
    assert(ok, result)

    return logInfo
end

function Logging.warn(p5, ...)
    local v4 = p5:format(...)

    for key in pairs(seen) do
        table.insert(key.warnings, v4)
    end

    local str = debug.traceback("", 2):sub(2)

    -- decoded: "\t"

    local v5 = ("\t"):rep(1)
    local v6 = ("%s\n%s"):format(v4, v5 .. str:gsub("\n", "\n" .. v5))

    if v1 then
        warn(v6)
    end
end

function Logging.warnOnce(p6, ...)
    local traceback = debug.traceback()

    if t1[traceback] then
        return
    end

    t1[traceback] = true
    Logging.warn(p6, ...)
end

return Logging
