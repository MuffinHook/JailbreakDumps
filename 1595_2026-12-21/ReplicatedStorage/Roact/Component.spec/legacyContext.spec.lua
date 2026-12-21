return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be provided as a mutable self._context in Component:init", function()
        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self._context.foo = "bar"
        end

        function Provider.render(_)
        end

        local element = createElement(Provider)
        local Provider2 = reconciler.mountVirtualNode(element, nil, "Provider")
        local t1 = {
            foo = "bar"
        }

        assertDeepEqual(Provider2.legacyContext, t1)
    end)
    it("should be inherited from parent stateful nodes", function()
        local Consumer = Component:extend("Consumer")
        local _context

        function Consumer.init(self)
            _context = self._context
        end

        function Consumer.render(_)
        end

        local Parent = Component:extend("Parent")

        function Parent.render(_)
            return createElement(Consumer)
        end

        local element = createElement(Parent)
        local t2 = {
            hello = "world",
            value = 6
        }
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Parent", nil, t2)

        expect(_context).never.to.equal(t2)
        expect(_context).never.to.equal(virtualNode.legacyContext)
        assertDeepEqual(virtualNode.legacyContext, t2)
        assertDeepEqual(_context, t2)
    end)
    it("should be inherited from parent function nodes", function()
        local Consumer = Component:extend("Consumer")
        local _context

        function Consumer.init(self)
            _context = self._context
        end

        function Consumer.render(_)
        end

        local function Parent()
            return createElement(Consumer)
        end

        local element = createElement(Parent)
        local t3 = {
            hello = "world",
            value = 6
        }
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Parent", nil, t3)

        expect(_context).never.to.equal(t3)
        expect(_context).never.to.equal(virtualNode.legacyContext)
        assertDeepEqual(virtualNode.legacyContext, t3)
        assertDeepEqual(_context, t3)
    end)
    it("should contain values put into the tree by parent nodes", function()
        local Consumer = Component:extend("Consumer")
        local _context

        function Consumer.init(self)
            _context = self._context
        end

        function Consumer.render(_)
        end

        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self._context.frob = "ulator"
        end

        function Provider.render(_)
            return createElement(Consumer)
        end

        local element = createElement(Provider)
        local t4 = {
            dont = "try it"
        }
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Consumer", nil, t4)
        local t5 = {
            dont = "try it"
        }
        local t6 = {
            dont = "try it",
            frob = "ulator"
        }

        expect(virtualNode.legacyContext).never.to.equal(t4)
        expect(_context).never.to.equal(t4)
        expect(_context).never.to.equal(virtualNode.legacyContext)
        assertDeepEqual(t4, t5)
        assertDeepEqual(virtualNode.legacyContext, t6)
        assertDeepEqual(_context, t6)
    end)
    it("should transfer context to children that are replaced", function()
        local ConsumerA = Component:extend("ConsumerA")
        local _context

        function ConsumerA.init(self)
            self._context.A = "hello"
            _context = self._context
        end

        function ConsumerA.render(_)
        end

        local ConsumerB = Component:extend("ConsumerB")
        local _context2

        function ConsumerB.init(self)
            self._context.B = "hello"
            _context2 = self._context
        end

        function ConsumerB.render(_)
        end

        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self._context.frob = "ulator"
        end

        function Provider.render(self)
            if self.props.useConsumerB then
                return createElement(ConsumerB)
            end

            return createElement(ConsumerA)
        end

        local element = createElement(Provider)
        local Consumer = reconciler.mountVirtualNode(element, nil, "Consumer")
        local t7 = {
            frob = "ulator",
            A = "hello"
        }

        assertDeepEqual(_context, t7)

        local t8 = {
            frob = "ulator",
            B = "hello"
        }
        local element2 = createElement(Provider, {
            useConsumerB = true
        })

        reconciler.updateVirtualNode(Consumer, element2)
        assertDeepEqual(_context2, t8)
    end)
end
