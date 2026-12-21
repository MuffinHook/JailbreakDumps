return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should throw on mount if not overridden", function()
        local element = createElement((Component:extend("MyComponent")))
        local ok, result = pcall(function()
            reconciler.mountVirtualNode(element, nil, "Test")
        end)

        expect(ok).to.equal(false)
        expect(result:match("MyComponent")).to.be.ok()
        expect(result:match("render")).to.be.ok()
    end)
    it("should be invoked when a component is mounted", function()
        local Foo = Component:extend("Foo")
        local props, state
        local spy = createSpy(function(p1)
            props = p1.props
            state = p1.state
        end)

        Foo.render = spy.value

        local element = createElement(Foo)

        reconciler.mountVirtualNode(element, nil, "Foo Test")
        expect(spy.callCount).to.equal(1)

        local self = spy:captureValues("self")

        expect(Type.of(self.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(props, {})
        assertDeepEqual(state, {})
    end)
    it("should be invoked when a component is updated via props", function()
        local Foo = Component:extend("Foo")
        local props, state
        local spy = createSpy(function(p2)
            props = p2.props
            state = p2.state
        end)

        Foo.render = spy.value

        local props2 = {
            a = 2
        }
        local element = createElement(Foo, props2)
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Foo Test")

        expect(spy.callCount).to.equal(1)

        local self = spy:captureValues("self")
        local v1 = props
        local v2 = state

        expect(Type.of(self.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(v1, props2)
        assertDeepEqual(v2, {})

        local props3 = {
            a = 3
        }
        local element2 = createElement(Foo, props3)

        reconciler.updateVirtualNode(virtualNode, element2)
        expect(spy.callCount).to.equal(2)

        local self2 = spy:captureValues("self")
        local v3 = props
        local v4 = state

        expect(Type.of(self2.self)).to.equal(Type.StatefulComponentInstance)
        expect(v3).never.to.equal(v1)
        assertDeepEqual(v3, props3)
        expect(v4).to.equal(v2)
    end)
    it("should be invoked when a component is updated via state", function()
        local Foo = Component:extend("Foo")
        local v5

        function Foo.init(self)
            local function v8(...)
                return self:setState(...)
            end

            v5 = v8
        end

        local props, state
        local spy = createSpy(function(p4)
            props = p4.props
            state = p4.state
        end)

        Foo.render = spy.value

        local element = createElement(Foo)

        reconciler.mountVirtualNode(element, nil, "Foo Test")
        expect(spy.callCount).to.equal(1)

        local self = spy:captureValues("self")
        local v6 = props
        local v7 = state

        expect(Type.of(self.self)).to.equal(Type.StatefulComponentInstance)
        v5({})
        expect(spy.callCount).to.equal(2)

        local self2 = spy:captureValues("self")

        expect(Type.of(self2.self)).to.equal(Type.StatefulComponentInstance)
        expect(props).to.equal(v6)
        expect(state).never.to.equal(v7)
    end)
    itSKIP("Test defaultProps on initial render", function()
    end)
    itSKIP("Test defaultProps on prop update", function()
    end)
    itSKIP("Test defaultProps on state update", function()
    end)
end
