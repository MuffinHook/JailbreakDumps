return function()
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local GlobalConfig = require(script.Parent.Parent.GlobalConfig)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should return stack traces in initial renders", function()
        local TestComponent = Component:extend("TestComponent")
        local elementTraceback

        function TestComponent.init(self)
            elementTraceback = self:getElementTraceback()
        end

        function TestComponent.render(_)
            return nil
        end

        local t1 = {
            elementTracing = true
        }

        GlobalConfig.scoped(t1, function()
            local element = createElement(TestComponent)

            reconciler.mountVirtualNode(element, nil, "Some key")
        end)
        expect(elementTraceback).to.be.a("string")
    end)
    itSKIP("it should return an updated stack trace after an update", function()
    end)
    it("should return nil when elementTracing is off", function()
        local elementTraceback
        local t2 = {
            elementTracing = false
        }
        local TestComponent = Component:extend("TestComponent")

        function TestComponent.init(self)
            elementTraceback = self:getElementTraceback()
        end

        function TestComponent.render(_)
            return nil
        end

        GlobalConfig.scoped(t2, function()
            local element = createElement(TestComponent)

            reconciler.mountVirtualNode(element, nil, "Some key")
        end)
        expect(elementTraceback).to.equal(nil)
    end)
end
