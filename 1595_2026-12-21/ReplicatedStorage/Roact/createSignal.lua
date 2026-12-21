local function createSignal()
    local t1 = {}
    local t2 = {}
    local v1 = false

    return {
        subscribe = function(_, callback)
            assert(typeof(callback) == "function", "Can only subscribe to signals with a function.")

            local t3 = {
                disconnected = false,
                callback = callback
            }

            if v1 and not t1[callback] then
                t2[callback] = t3
            end

            t1[callback] = t3

            local function disconnect()
                assert(not t3.disconnected, "Listeners can only be disconnected once.")
                t3.disconnected = true
                t1[callback] = nil
                t2[callback] = nil
            end

            return disconnect
        end,
        fire = function(_, ...)
            v1 = true

            for key, value in pairs(t1) do
                if not value.disconnected and not t2[key] then
                    key(...)
                end
            end

            v1 = false

            for key, _ in pairs(t2) do
                t2[key] = nil
            end
        end
    }
end

return createSignal
