local AlexSignal = {}
local t1 = {}
local random = math.random

local function GUID()
    return ("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(p1)
        return ("%x"):format(p1 == "x" and random(0, 15) or random(8, 11))
    end)
end

local function MakeListener()
    return {
        Callback = nil,
        SignalName = nil,
        g = ("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(p1)
            return ("%x"):format(p1 == "x" and random(0, 15) or random(8, 11))
        end)
    }
end

function AlexSignal.Broadcast(signalName, ...)
    local args = { ... }

    for _, value in next, t1 do
        if value.SignalName == signalName then
            local ok, result = pcall(function()
                value:Callback(unpack(args))
            end)

            if not ok then
                warn("SIGNAL ERROR: ", result)
            end
        end
    end
end

function AlexSignal.Listen(signalName, callback)
    local t2 = {
        Callback = nil,
        SignalName = nil,
        g = ("xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx"):gsub("[xy]", function(p1)
            return ("%x"):format(p1 == "x" and random(0, 15) or random(8, 11))
        end)
    }

    t2.SignalName = signalName
    t2.Callback = callback
    table.insert(t1, t2)

    return t2
end

function AlexSignal.Close(p2)
    local g = p2.g

    for key, value in next, t1 do
        if value.g == g then
            return table.remove(t1, key)
        end
    end

    return false
end

function AlexSignal.Closeg(g)
    for key, value in next, t1 do
        if value.g == g then
            return table.remove(t1, key)
        end
    end

    return false
end

function AlexSignal.Closef(callback)
    for key, value in next, t1 do
        if value.Callback == callback then
            return table.remove(t1, key)
        end
    end

    return false
end

return AlexSignal
