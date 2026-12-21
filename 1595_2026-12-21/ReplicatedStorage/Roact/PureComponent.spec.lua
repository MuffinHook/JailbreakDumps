return function()
    local createElement = require(script.Parent.createElement)
    local NoopRenderer = require(script.Parent.NoopRenderer)
    local createReconciler = require(script.Parent.createReconciler)
    local PureComponent = require(script.Parent.PureComponent)
    local reconciler = createReconciler(NoopRenderer)

    it("should be extendable", function()
        local MyComponent = PureComponent:extend("MyComponent")

        expect(MyComponent).to.be.ok()
    end)
    it("should skip updates for shallow-equal props", function()
        local n1 = 0
        local v1
        local PureChild = PureComponent:extend("PureChild")

        function PureChild.willUpdate(_)
            n1 += 1
        end

        function PureChild.render(_)
            return nil
        end

        local PureContainer = PureComponent:extend("PureContainer")

        function PureContainer.init(self)
            self.state = {
                value = 0
            }
        end

        function PureContainer.didMount(self)
            local function v2(value)
                self:setState({
                    value = value
                })
            end

            v1 = v2
        end

        function PureContainer.render(self)
            return createElement(PureChild, {
                value = self.state.value
            })
        end

        local element = createElement(PureContainer)
        local virtualTree = reconciler.mountVirtualTree(element, nil, "PureComponent Tree")

        expect(n1).to.equal(0)
        v1(1)
        expect(n1).to.equal(1)
        v1(1)
        expect(n1).to.equal(1)
        v1(2)
        expect(n1).to.equal(2)
        v1(1)
        expect(n1).to.equal(3)
        reconciler.unmountVirtualTree(virtualTree)
    end)
end
