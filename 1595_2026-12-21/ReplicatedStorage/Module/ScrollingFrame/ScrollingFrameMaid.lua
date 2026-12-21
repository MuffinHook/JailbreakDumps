local ScrollingFrameMaid = {}
local t1 = {
    GiveTask = function(p1, task)
        local v1 = #p1.Tasks + 1

        p1.Tasks[v1] = task

        return v1
    end,
    DoCleaning = function(p2)
        local Tasks = p2.Tasks

        for key, task in pairs(Tasks) do
            if type(task) == "function" then
                task()
            elseif typeof(task) == "RBXScriptConnection" then
                task:disconnect()
            else
                task:Destroy()
            end

            Tasks[key] = nil
        end
    end
}

t1.Destroy = t1.DoCleaning

local t2 = {}

function t2.__index(self, key)
    if t1[key] then
        return t1[key]
    end

    return self.Tasks[key]
end

function t2.__newindex(self, key, value)
    local Tasks = self.Tasks

    if value == nil then
        if type(Tasks[key]) ~= "function" and Tasks[key] then
            if typeof(Tasks[key]) == "RBXScriptConnection" then
                Tasks[key]:disconnect()
            else
                Tasks[key]:Destroy()
            end
        end
    elseif Tasks[key] then
        self[key] = nil
    end

    Tasks[key] = value
end

local function MakeMaid()
    return (setmetatable({
        Tasks = {},
        Instances = {}
    }, t2))
end

ScrollingFrameMaid.MakeMaid = MakeMaid
ScrollingFrameMaid.new = MakeMaid

return ScrollingFrameMaid
