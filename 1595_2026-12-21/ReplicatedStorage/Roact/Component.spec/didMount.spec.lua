return function()
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Type = require(script.Parent.Parent.Type)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked when mounted", function()
        local MyComponent = Component:extend("MyComponent")
        local spy = createSpy()

        MyComponent.didMount = spy.value

        function MyComponent.render(_)
            return nil
        end

        local element = createElement(MyComponent)

        reconciler.mountVirtualNode(element, nil, "Test")
        expect(spy.callCount).to.equal(1)

        local self = spy:captureValues("self")

        expect(Type.of(self.self)).to.equal(Type.StatefulComponentInstance)
    end)
end
