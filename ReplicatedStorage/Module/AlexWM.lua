local function MakeWindowGroup()
    return {
        Windows = {}
    }
end

local function WindowGroupAdd(group, window)
    table.insert(group.Windows, window)
    window.Group = group
end

local function MakeWindowGroupA(...)
    local group = {
        Windows = {}
    }
    local _ = { ... }

    for _, window in next, {} do
        table.insert(group.Windows, window)
        window.Group = group
    end
end

local function MakeWindow()
    return {
        IsOpen = false,
        OpenFun = nil,
        CloseFun = nil,
        Group = nil
    }
end

local function WindowClose(window)
    window.IsOpen = false
    window.CloseFun()
end

local function WindowOpen(p1)
    local Group = p1.Group

    if Group then
        for _, window in next, Group.Windows do
            if window ~= p1 and window.IsOpen then
                window.IsOpen = false
                window.CloseFun()
            end
        end
    end

    p1.IsOpen = true
    p1.OpenFun()
end

return {
    MakeWindowGroup = MakeWindowGroup,
    WindowGroupAdd = WindowGroupAdd,
    MakeWindowGroupA = MakeWindowGroupA,
    MakeWindow = MakeWindow,
    WindowOpen = WindowOpen,
    WindowClose = WindowClose,
    WindowToggle = function(window)
        window.IsOpen = not window.IsOpen

        if window.IsOpen then
            WindowOpen(window)
        else
            window.IsOpen = false
            window.CloseFun()
        end
    end
}
