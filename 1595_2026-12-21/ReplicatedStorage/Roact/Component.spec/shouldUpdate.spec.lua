return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked when props update", function()
        local MyComponent = Component:extend("MyComponent")
        local props, state
        local spy = createSpy(function(p1)
            props = p1.props
            state = p1.state

            return true
        end)

        MyComponent.shouldUpdate = spy.value

        function MyComponent.render(_)
            return nil
        end

        local props2 = {
            a = 5
        }
        local element = createElement(MyComponent, props2)
        local Test = reconciler.mountVirtualNode(element, nil, "Test")

        expect(spy.callCount).to.equal(0)

        local props3 = {
            a = 6,
            b = 2
        }
        local element2 = createElement(MyComponent, props3)

        reconciler.updateVirtualNode(Test, element2)
        expect(spy.callCount).to.equal(1)

        local newState = spy:captureValues("self", "newProps", "newState")

        expect(Type.of(newState.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(newState.newProps, props3)
        assertDeepEqual(props, props2)
        expect(newState.newState).to.equal(state)
        assertDeepEqual(state, {})
    end)
    it("should be invoked when state is updated", function()
        local MyComponent = Component:extend("MyComponent")
        local t1 = {
            a = 1
        }
        local v1, state

        function MyComponent.init(self)
            local function v2(...)
                return self:setState(...)
            end

            v1 = v2
            self:setState(t1)
            state = self.state
        end

        local props, state2
        local spy = createSpy(function(p4)
            props = p4.props
            state2 = p4.state

            return true
        end)

        MyComponent.shouldUpdate = spy.value

        function MyComponent.render(_)
            return nil
        end

        local element = createElement(MyComponent)

        reconciler.mountVirtualNode(element, nil, "Test")
        expect(spy.callCount).to.equal(0)

        local t2 = {
            a = 2,
            b = 3
        }

        v1(t2)
        expect(spy.callCount).to.equal(1)

        local newState = spy:captureValues("self", "newProps", "newState")

        expect(Type.of(newState.self)).to.equal(Type.StatefulComponentInstance)
        expect(newState.newProps).to.equal(props)
        assertDeepEqual(props, {})
        assertDeepEqual(state2, t1)
        expect(state2).to.equal(state)
        assertDeepEqual(newState.newState, t2)
    end)
    it("should not abort an update when returning true", function()
        local MyComponent = Component:extend("MyComponent")

        function MyComponent.shouldUpdate(_)
            return true
        end

        local spy = createSpy()

        MyComponent.render = spy.value

        local element = createElement(MyComponent)
        local Test = reconciler.mountVirtualNode(element, nil, "Test")

        expect(spy.callCount).to.equal(1)

        local element2 = createElement(MyComponent)

        reconciler.updateVirtualNode(Test, element2)
        expect(spy.callCount).to.equal(2)
    end)
    it("should abort an update when retuning false", function()
        local MyComponent = Component:extend("MyComponent")

        function MyComponent.shouldUpdate(_)
            return false
        end

        local spy = createSpy()

        MyComponent.render = spy.value

        local element = createElement(MyComponent)
        local Test = reconciler.mountVirtualNode(element, nil, "Test")

        expect(spy.callCount).to.equal(1)

        local element2 = createElement(MyComponent)

        reconciler.updateVirtualNode(Test, element2)
        expect(spy.callCount).to.equal(1)
    end)
end
