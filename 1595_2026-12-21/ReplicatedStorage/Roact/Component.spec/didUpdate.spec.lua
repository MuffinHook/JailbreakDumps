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

        MyComponent.didUpdate = spy.value

        function MyComponent.render(_)
            return nil
        end

        local props = {
            a = 5
        }
        local element = createElement(MyComponent, props)
        local Test = reconciler.mountVirtualNode(element, nil, "Test")

        expect(spy.callCount).to.equal(0)

        local props2 = {
            a = 6,
            b = 2
        }
        local element2 = createElement(MyComponent, props2)

        reconciler.updateVirtualNode(Test, element2)
        expect(spy.callCount).to.equal(1)

        local oldState = spy:captureValues("self", "oldProps", "oldState")

        expect(Type.of(oldState.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(oldState.oldProps, props)
        assertDeepEqual(oldState.oldState, {})
    end)
    it("should be invoked when updated via setState", function()
        local MyComponent = Component:extend("MyComponent")
        local spy = createSpy()

        MyComponent.didUpdate = spy.value

        local t1 = {
            a = 4
        }
        local v1

        function MyComponent.init(self)
            local function v2(...)
                return self:setState(...)
            end

            v1 = v2
            self:setState(t1)
        end

        function MyComponent.render(_)
        end

        local element = createElement(MyComponent)

        reconciler.mountVirtualNode(element, nil, "Test")
        expect(spy.callCount).to.equal(0)
        v1({
            a = 5
        })
        expect(spy.callCount).to.equal(1)

        local oldState = spy:captureValues("self", "oldProps", "oldState")

        expect(Type.of(oldState.self)).to.equal(Type.StatefulComponentInstance)
        assertDeepEqual(oldState.oldProps, {})
        assertDeepEqual(oldState.oldState, t1)
    end)
end
