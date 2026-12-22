local Children = require(script.Parent.PropMarkers.Children)
local ElementKind = require(script.Parent.ElementKind)
local Logging = require(script.Parent.Logging)
local Type = require(script.Parent.Type)
local v1 = require(script.Parent.GlobalConfig).get()

local function createElement(component, props, prop)
    if v1.typeChecks then
        assert(component ~= nil, "`component` is required")
        assert(typeof(props) == "table" or props == nil, "`props` must be a table or nil")
        assert(typeof(prop) == "table" or prop == nil, "`children` must be a table or nil")
    end

    if props == nil then
        props = {}
    end

    if prop ~= nil then
        if props[Children] ~= nil then
            Logging.warnOnce("The prop `Roact.Children` was defined but was overridden by the third parameter to createElement!\nThis can happen when a component passes props through to a child element but also uses the `children` argument:\n\n\tRoact.createElement(\"Frame\", passedProps, {\n\t\tchild = ...\n\t})\n\nInstead, consider using a utility function to merge tables of children together:\n\n\tlocal children = mergeTables(passedProps[Roact.Children], {\n\t\tchild = ...\n\t})\n\n\tlocal fullProps = mergeTables(passedProps, {\n\t\t[Roact.Children] = children\n\t})\n\n\tRoact.createElement(\"Frame\", fullProps)")
        end

        props[Children] = prop
    end

    local v2 = ElementKind.fromComponent(component)
    local t1 = {
        [Type] = Type.Element,
        [ElementKind] = v2,
        component = component,
        props = props
    }

    if v1.elementTracing then
        t1.source = debug.traceback("", 2):sub(2)
    end

    return t1
end

return createElement
