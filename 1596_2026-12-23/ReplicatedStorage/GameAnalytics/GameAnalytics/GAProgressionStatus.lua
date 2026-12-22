local function readonlytable(p1)
    return (setmetatable({}, {
        __metatable = false,
        __index = p1,
        __newindex = function(t1, key, value)
            error("Attempt to modify read-only table: " .. t1 .. ", key=" .. key .. ", value=" .. value)
        end
    }))
end

return (readonlytable({
    Start = "Start",
    Complete = "Complete",
    Fail = "Fail"
}))
