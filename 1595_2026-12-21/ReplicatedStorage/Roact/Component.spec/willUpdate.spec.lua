return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked when updated via updateVirtualNode", function()
        local MyComponent = Component:extend("MyComponent")
        local spy = createSpy()

        MyComponent.willUpdate = spy.value

        function MyComponent.render(_)
            return nil
        end

        local props = {
            a = 5
        }
        local element = createElement(MyComponent, props)
        local Test = reconciler.mountVirtualNode(element, nil, "Test")
        local props2 = {
            a = 6,
            b = 2
        }
        local element2 = createElement(MyComponent, props2)

        reconciler.updateVirtualNode(Test, element2)
        expect(spy.callCount).to.equal(1)

        local newState = spy:captureValues("self", "newProps", "newState")

        expect(Type.of(newState.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(newState.newProps, props2)
        assertDeepEqual(newState.newState, {})
    end)
    it("it should be invoked when updated via setState", function()
        local MyComponent = Component:extend("MyComponent")
        local v1
        local spy = createSpy()

        MyComponent.willUpdate = spy.value

        function MyComponent.init(self)
            local function v2(p4)
                self:setState(p4)
            end

            v1 = v2
            self:setState({
                foo = 1
            })
        end

        function MyComponent.render(_)
            return nil
        end

        local element = createElement(MyComponent)

        reconciler.mountVirtualNode(element, nil, "Test")
        expect(spy.callCount).to.equal(0)
        v1({
            foo = 2
        })
        expect(spy.callCount).to.equal(1)

        local newState = spy:captureValues("self", "newProps", "newState")

        expect(Type.of(newState.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(newState.newProps, {})
        assertDeepEqual(newState.newState, {
            foo = 2
        })
    end)
end
