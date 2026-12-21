return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local None = require(script.Parent.Parent.None)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should fill in when mounting before init", function()
        local defaultProps = {
            a = 3,
            b = 2
        }
        local Foo = Component:extend("Foo")

        Foo.defaultProps = defaultProps

        local props

        function Foo.init(self)
            props = self.props
        end

        function Foo.render(_)
        end

        local props2 = {
            b = 4,
            c = 6
        }
        local element = createElement(Foo, props2)

        reconciler.mountVirtualNode(element, nil, "Some Foo")

        local t1 = {
            a = defaultProps.a,
            b = props2.b,
            c = props2.c
        }

        assertDeepEqual(props, t1)
    end)
    it("should fill in when updating via props", function()
        local defaultProps = {
            a = 3,
            b = 2
        }
        local Foo = Component:extend("Foo")

        Foo.defaultProps = defaultProps

        local props

        function Foo.render(self)
            props = self.props
        end

        local props2 = {
            b = 4,
            c = 6
        }
        local element = createElement(Foo, props2)
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Some Foo")
        local props3 = {
            c = 5
        }
        local element2 = createElement(Foo, props3)

        reconciler.updateVirtualNode(virtualNode, element2)

        local t2 = {
            a = defaultProps.a,
            b = defaultProps.b,
            c = props3.c
        }

        assertDeepEqual(props, t2)
    end)
    it("should respect None to override a default prop with nil", function()
        local defaultProps = {
            a = 3,
            b = 2
        }
        local Foo = Component:extend("Foo")

        Foo.defaultProps = defaultProps

        local props

        function Foo.render(self)
            props = self.props
        end

        local props2 = {
            c = 4,
            b = None
        }
        local element = createElement(Foo, props2)

        reconciler.mountVirtualNode(element, nil, "Some Foo")

        local t3 = {
            b = nil,
            a = defaultProps.a,
            c = props2.c
        }

        assertDeepEqual(props, t3)
    end)
end
