return function()
    local Parent = require(script.Parent)

    it("should load with all public APIs", function()
        local t1 = {
            createElement = "function",
            createFragment = "function",
            createRef = "function",
            forwardRef = "function",
            createBinding = "function",
            joinBindings = "function",
            mount = "function",
            unmount = "function",
            update = "function",
            oneChild = "function",
            setGlobalConfig = "function",
            createContext = "function",
            reify = "function",
            teardown = "function",
            reconcile = "function",
            Component = true,
            PureComponent = true,
            Portal = true,
            Children = true,
            Event = true,
            Change = true,
            Ref = true,
            None = true,
            UNSTABLE = true
        }

        expect(Parent).to.be.ok()

        for key, value in pairs(t1) do
            if not (if typeof(value) == "string" then typeof(Parent[key]) == value else Parent[key] ~= nil) then
                local v1 = if typeof(value) == "boolean" then "present" else "of type " .. tostring(value)
                local v2 = ("Expected public API member %q to be %s, but instead it was of type %s"):format(tostring(key), v1, (typeof(Parent[key])))

                error(v2)
            end
        end

        for key in pairs(Parent) do
            if t1[key] == nil then
                local v3 = ("Found unknown public API key %q!"):format((tostring(key)))

                error(v3)
            end
        end
    end)
end
