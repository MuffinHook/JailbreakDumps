return function()
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local GlobalConfig = require(script.Parent.Parent.GlobalConfig)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked when mounted", function()
        local t1 = {
            propValidation = true
        }

        GlobalConfig.scoped(t1, function()
            local MyComponent = Component:extend("MyComponent")
            local spy = createSpy(function()
                return true
            end)

            MyComponent.validateProps = spy.value

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent)

            reconciler.mountVirtualNode(element, nil, "Test")
            expect(spy.callCount).to.equal(1)
        end)
    end)
    it("should be invoked when props change", function()
        local t2 = {
            propValidation = true
        }

        GlobalConfig.scoped(t2, function()
            local MyComponent = Component:extend("MyComponent")
            local spy = createSpy(function()
                return true
            end)

            MyComponent.validateProps = spy.value

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent, {
                a = 1
            })
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWithDeepEqual({
                a = 1
            })

            local element2 = createElement(MyComponent, {
                a = 2
            })

            reconciler.updateVirtualNode(Test, element2)
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWithDeepEqual({
                a = 2
            })
        end)
    end)
    it("should not be invoked when state changes", function()
        local t3 = {
            propValidation = true
        }

        GlobalConfig.scoped(t3, function()
            local MyComponent = Component:extend("MyComponent")
            local v1
            local spy = createSpy(function()
                return true
            end)

            MyComponent.validateProps = spy.value

            function MyComponent.init(self)
                local function v2(p4)
                    self:setState(p4)
                end

                v1 = v2
            end

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent, {
                a = 1
            })

            reconciler.mountVirtualNode(element, nil, "Test")
            expect(spy.callCount).to.equal(1)
            spy:assertCalledWithDeepEqual({
                a = 1
            })
            v1({
                b = 1
            })
            expect(spy.callCount).to.equal(1)
        end)
    end)
    it("should throw if validateProps is not a function", function()
        local t4 = {
            propValidation = true
        }

        GlobalConfig.scoped(t4, function()
            local MyComponent = Component:extend("MyComponent")

            MyComponent.validateProps = 1

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent)

            expect(function()
                reconciler.mountVirtualNode(element, nil, "Test")
            end).to.throw()
        end)
    end)
    it("should throw if validateProps returns false", function()
        local t5 = {
            propValidation = true
        }

        GlobalConfig.scoped(t5, function()
            local MyComponent = Component:extend("MyComponent")

            function MyComponent.validateProps()
                return false
            end

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent)

            expect(function()
                reconciler.mountVirtualNode(element, nil, "Test")
            end).to.throw()
        end)
    end)
    it("should include the component name in the error message", function()
        local t6 = {
            propValidation = true
        }

        GlobalConfig.scoped(t6, function()
            local MyComponent = Component:extend("MyComponent")

            function MyComponent.validateProps()
                return false
            end

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent)
            local ok, result = pcall(function()
                reconciler.mountVirtualNode(element, nil, "Test")
            end)

            expect(ok).to.equal(false)

            local v3 = result:find("MyComponent")

            expect(v3).to.be.ok()
        end)
    end)
    it("should be invoked after defaultProps are applied", function()
        local t7 = {
            propValidation = true
        }

        GlobalConfig.scoped(t7, function()
            local MyComponent = Component:extend("MyComponent")
            local spy = createSpy(function()
                return true
            end)

            MyComponent.validateProps = spy.value

            function MyComponent.render(_)
                return nil
            end

            MyComponent.defaultProps = {
                b = 2
            }

            local element = createElement(MyComponent, {
                a = 1
            })
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWithDeepEqual({
                a = 1,
                b = 2
            })

            local element2 = createElement(MyComponent, {
                a = 2
            })

            reconciler.updateVirtualNode(Test, element2)
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWithDeepEqual({
                a = 2,
                b = 2
            })
        end)
    end)
    it("should not be invoked if the flag is off", function()
        local t8 = {
            propValidation = false
        }

        GlobalConfig.scoped(t8, function()
            local MyComponent = Component:extend("MyComponent")
            local spy = createSpy(function()
                return true
            end)

            MyComponent.validateProps = spy.value

            function MyComponent.render(_)
                return nil
            end

            local element = createElement(MyComponent, {
                a = 1
            })
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(spy.callCount).to.equal(0)

            local element2 = createElement(MyComponent, {
                a = 2
            })

            reconciler.updateVirtualNode(Test, element2)
            expect(spy.callCount).to.equal(0)
        end)
    end)
end
