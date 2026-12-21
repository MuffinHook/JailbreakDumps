return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local oneChild = require(script.Parent.Parent.oneChild)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be provided as an internal api on Component", function()
        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self:__addContext("foo", "bar")
        end

        function Provider.render(_)
        end

        local element = createElement(Provider)
        local Provider2 = reconciler.mountVirtualNode(element, nil, "Provider")
        local t1 = {
            foo = "bar"
        }

        assertDeepEqual(Provider2.context, t1)
    end)
    it("should be inherited from parent stateful nodes", function()
        local Consumer = Component:extend("Consumer")
        local v1

        function Consumer.init(self)
            v1 = {
                hello = self:__getContext("hello"),
                value = self:__getContext("value")
            }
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
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Parent", t2)

        expect(v1).never.to.equal(t2)
        expect(v1).never.to.equal(virtualNode.context)
        assertDeepEqual(virtualNode.context, t2)
        assertDeepEqual(v1, t2)
    end)
    it("should be inherited from parent function nodes", function()
        local Consumer = Component:extend("Consumer")
        local v2

        function Consumer.init(self)
            v2 = {
                hello = self:__getContext("hello"),
                value = self:__getContext("value")
            }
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
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Parent", t3)

        expect(v2).never.to.equal(t3)
        expect(v2).never.to.equal(virtualNode.context)
        assertDeepEqual(virtualNode.context, t3)
        assertDeepEqual(v2, t3)
    end)
    it("should not copy the context table if it doesn't need to", function()
        local Parent = Component:extend("Parent")

        function Parent.init(self)
            self:__addContext("parent", "I'm here!")
        end

        function Parent.render(_)
            return createElement(function()
            end)
        end

        local element = createElement(Parent)
        local Parent2 = reconciler.mountVirtualNode(element, nil, "Parent")
        local t4 = {
            parent = "I'm here!"
        }

        assertDeepEqual(Parent2.context, t4)

        local v3 = oneChild(Parent2.children)

        expect(Parent2.context).to.equal(v3.context)
    end)
    it("should not allow context to move up the tree", function()
        local ChildProvider = Component:extend("ChildProvider")

        function ChildProvider.init(self)
            self:__addContext("child", "I'm here too!")
        end

        function ChildProvider.render(_)
        end

        local ParentProvider = Component:extend("ParentProvider")

        function ParentProvider.init(self)
            self:__addContext("parent", "I'm here!")
        end

        function ParentProvider.render(_)
            return createElement(ChildProvider)
        end

        local element = createElement(ParentProvider)
        local Parent = reconciler.mountVirtualNode(element, nil, "Parent")
        local v4 = oneChild(Parent.children)
        local t5 = {
            parent = "I'm here!"
        }
        local t6 = {
            parent = "I'm here!",
            child = "I'm here too!"
        }

        assertDeepEqual(Parent.context, t5)
        assertDeepEqual(v4.context, t6)
    end)
    it("should contain values put into the tree by parent nodes", function()
        local Consumer = Component:extend("Consumer")
        local v5

        function Consumer.init(self)
            v5 = {
                dont = self:__getContext("dont"),
                frob = self:__getContext("frob")
            }
        end

        function Consumer.render(_)
        end

        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self:__addContext("frob", "ulator")
        end

        function Provider.render(_)
            return createElement(Consumer)
        end

        local element = createElement(Provider)
        local t7 = {
            dont = "try it"
        }
        local virtualNode = reconciler.mountVirtualNode(element, nil, "Consumer", t7)
        local t8 = {
            dont = "try it"
        }
        local t9 = {
            dont = "try it",
            frob = "ulator"
        }

        expect(virtualNode.context).never.to.equal(t7)
        expect(v5).never.to.equal(t7)
        expect(v5).never.to.equal(virtualNode.context)
        assertDeepEqual(t7, t8)
        assertDeepEqual(virtualNode.context, t9)
        assertDeepEqual(v5, t9)
    end)
    it("should transfer context to children that are replaced", function()
        local ConsumerA = Component:extend("ConsumerA")

        local function captureAllContext(self)
            return {
                A = self:__getContext("A"),
                B = self:__getContext("B"),
                frob = self:__getContext("frob")
            }
        end

        local v6

        function ConsumerA.init(self)
            self:__addContext("A", "hello")
            v6 = captureAllContext(self)
        end

        function ConsumerA.render(_)
        end

        local ConsumerB = Component:extend("ConsumerB")
        local v7

        function ConsumerB.init(self)
            self:__addContext("B", "hello")
            v7 = captureAllContext(self)
        end

        function ConsumerB.render(_)
        end

        local Provider = Component:extend("Provider")

        function Provider.init(self)
            self:__addContext("frob", "ulator")
        end

        function Provider.render(self)
            if self.props.useConsumerB then
                return createElement(ConsumerB)
            end

            return createElement(ConsumerA)
        end

        local element = createElement(Provider)
        local Consumer = reconciler.mountVirtualNode(element, nil, "Consumer")
        local t10 = {
            frob = "ulator",
            A = "hello"
        }

        assertDeepEqual(v6, t10)

        local t11 = {
            frob = "ulator",
            B = "hello"
        }
        local element2 = createElement(Provider, {
            useConsumerB = true
        })

        reconciler.updateVirtualNode(Consumer, element2)
        assertDeepEqual(v7, t11)
    end)
end
