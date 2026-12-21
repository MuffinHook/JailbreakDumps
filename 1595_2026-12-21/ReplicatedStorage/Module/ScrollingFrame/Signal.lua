local Signal = {}

function Signal.new()
    local t1 = {}
    local BindableEvent = Instance.new("BindableEvent")
    local v1, v2

    function t1.fire(_, ...)
        v1 = { ... }
        v2 = select("#", ...)
        BindableEvent:Fire()
    end

    function t1.connect(_, p3)
        if not p3 then
            error("connect(nil)", 2)
        end

        return BindableEvent.Event:connect(function()
            p3(unpack(v1, 1, v2))
        end)
    end

    function t1.wait(_)
        BindableEvent.Event:wait()
        assert(v1, "Missing arg data, likely due to :TweenSize/Position corrupting threadrefs.")

        return unpack(v1, 1, v2)
    end

    function t1.Destroy(_)
        BindableEvent:Destroy()
        v1 = nil
        v2 = nil
        BindableEvent = nil
    end

    return t1
end

return Signal
