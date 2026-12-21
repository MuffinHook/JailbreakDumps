return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked with props when mounted", function()
        local MyComponent = Component:extend("MyComponent")
        local spy = createSpy()

        MyComponent.init = spy.value

        function MyComponent.render(_)
            return nil
        end

        local props = {
            a = 5
        }
        local element = createElement(MyComponent, props)

        reconciler.mountVirtualNode(element, nil, "Some Component Key")
        expect(spy.callCount).to.equal(1)

        local props2 = spy:captureValues("self", "props")

        expect(Type.of(props2.self)).to.equal(Type.StatefulComponentInstance)
        expect((typeof(props2.props))).to.equal("table")
        assertDeepEqual(props2.props, props)
    end)
end
