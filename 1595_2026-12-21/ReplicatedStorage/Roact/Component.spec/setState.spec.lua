return function()
    local createElement = require(script.Parent.Parent.createElement)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local createSpy = require(script.Parent.Parent.createSpy)
    local None = require(script.Parent.Parent.None)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    describe("setState", function()
        it("should not trigger an extra update when called in init", function()
            local n1 = 0
            local n2 = 0
            local state
            local InitComponent = Component:extend("InitComponent")

            function InitComponent.init(self)
                self:setState({
                    a = 1
                })
            end

            function InitComponent.willUpdate(_)
                n2 += 1
            end

            function InitComponent.render(self)
                n1 += 1
                state = self.state

                return nil
            end

            local element = createElement(InitComponent)

            reconciler.mountVirtualTree(element)
            expect(n1).to.equal(1)
            expect(n2).to.equal(0)
            expect(state.a).to.equal(1)
        end)
        it("should throw when called in render", function()
            local TestComponent = Component:extend("TestComponent")

            function TestComponent.render(self)
                self:setState({
                    a = 1
                })
            end

            local element = createElement(TestComponent)
            local mountVirtualTree = reconciler.mountVirtualTree
            local ok, result = pcall(mountVirtualTree, element)

            expect(ok).to.equal(false)
            expect(result:match("render")).to.be.ok()
            expect(result:match("TestComponent")).to.be.ok()
        end)
        it("should throw when called in shouldUpdate", function()
            local TestComponent = Component:extend("TestComponent")

            function TestComponent.render(_)
                return nil
            end

            function TestComponent.shouldUpdate(self)
                self:setState({
                    a = 1
                })
            end

            local element = createElement(TestComponent)
            local element2 = createElement(TestComponent)
            local virtualTree = reconciler.mountVirtualTree(element)
            local updateVirtualTree = reconciler.updateVirtualTree
            local ok, result = pcall(updateVirtualTree, virtualTree, element2)

            expect(ok).to.equal(false)
            expect(result:match("shouldUpdate")).to.be.ok()
            expect(result:match("TestComponent")).to.be.ok()
        end)
        it("should throw when called in willUpdate", function()
            local TestComponent = Component:extend("TestComponent")

            function TestComponent.render(_)
                return nil
            end

            function TestComponent.willUpdate(self)
                self:setState({
                    a = 1
                })
            end

            local element = createElement(TestComponent)
            local element2 = createElement(TestComponent)
            local virtualTree = reconciler.mountVirtualTree(element)
            local updateVirtualTree = reconciler.updateVirtualTree
            local ok, result = pcall(updateVirtualTree, virtualTree, element2)

            expect(ok).to.equal(false)
            expect(result:match("willUpdate")).to.be.ok()
            expect(result:match("TestComponent")).to.be.ok()
        end)
        it("should not throw when called in willUnmount", function()
            local TestComponent = Component:extend("TestComponent")

            function TestComponent.render(_)
                return nil
            end

            function TestComponent.willUnmount(self)
                self:setState({
                    a = 1
                })
            end

            local element = createElement(TestComponent)
            local virtualTree = reconciler.mountVirtualTree(element)
            local unmountVirtualTree = reconciler.unmountVirtualTree
            local success = pcall(unmountVirtualTree, virtualTree)

            expect(success).to.equal(true)
        end)
        it("should remove values from state when the value is None", function()
            local TestComponent = Component:extend("TestComponent")
            local v1, v2

            function TestComponent.init(self)
                local function v3(p12)
                    self:setState(p12)
                end

                v1 = v3

                local function v4()
                    return self.state
                end

                v2 = v4
                self:setState({
                    value = 0
                })
            end

            function TestComponent.render(_)
                return nil
            end

            local element = createElement(TestComponent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(v2().value).to.equal(0)
            v1({
                value = None
            })
            expect(v2().value).to.equal(nil)
            reconciler.unmountVirtualNode(Test)
        end)
        it("should invoke functions to compute a partial state", function()
            local TestComponent = Component:extend("TestComponent")
            local v5, v6, v7

            function TestComponent.init(self)
                local function v8(p15)
                    self:setState(p15)
                end

                v5 = v8

                local function v9()
                    return self.state
                end

                v6 = v9

                local function v10()
                    return self.props
                end

                v7 = v10
                self:setState({
                    value = 0
                })
            end

            function TestComponent.render(_)
                return nil
            end

            local element = createElement(TestComponent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(v6().value).to.equal(0)
            v5(function(p17, p18)
                expect(p17).to.equal(v6())
                expect(p18).to.equal(v7())

                return {
                    value = p17.value + 1
                }
            end)
            expect(v6().value).to.equal(1)
            reconciler.unmountVirtualNode(Test)
        end)
        it("should cancel rendering if the function returns nil", function()
            local TestComponent = Component:extend("TestComponent")
            local v11
            local n3 = 0

            function TestComponent.init(self)
                local function v12(p20)
                    self:setState(p20)
                end

                v11 = v12
                self:setState({
                    value = 0
                })
            end

            function TestComponent.render(_)
                n3 += 1

                return nil
            end

            local element = createElement(TestComponent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(n3).to.equal(1)
            v11(function(_, _)
                return nil
            end)
            expect(n3).to.equal(1)
            reconciler.unmountVirtualNode(Test)
        end)
    end)
    describe("setState suspension", function()
        it("should defer setState triggered while reconciling", function()
            local Child = Component:extend("Child")
            local v13

            function Child.render(_)
                return nil
            end

            function Child.didMount(self)
                self.props.callback()
            end

            local Parent = Component:extend("Parent")

            function Parent.init(p26)
                local function v14()
                    return p26.state
                end

                v13 = v14
            end

            function Parent.render(self)
                return createElement(Child, {
                    callback = function()
                        self:setState({
                            foo = "bar"
                        })
                    end
                })
            end

            local element = createElement(Parent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
            expect(v13().foo).to.equal("bar")
        end)
        it("should defer setState triggered while reconciling during an update", function()
            local Child = Component:extend("Child")
            local v15

            function Child.render(_)
                return nil
            end

            function Child.didUpdate(self)
                self.props.callback()
            end

            local Parent = Component:extend("Parent")

            function Parent.init(p30)
                local function v17()
                    return p30.state
                end

                v15 = v17
            end

            function Parent.render(self)
                return createElement(Child, {
                    callback = function()
                        if not self.state.foo then
                            self:setState({
                                foo = "bar"
                            })
                        end
                    end
                })
            end

            local element = createElement(Parent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
            expect(v15().foo).to.equal(nil)

            local v16 = reconciler.updateVirtualNode(Test, createElement(Parent))

            expect(v16).to.be.ok()
            expect(v15().foo).to.equal("bar")
            reconciler.unmountVirtualNode(v16)
        end)
        it("should combine pending state changes properly", function()
            local Child = Component:extend("Child")
            local v18

            function Child.render(_)
                return nil
            end

            function Child.didMount(self)
                self.props.callback("foo", 1)
                self.props.callback("bar", 3)
            end

            local Parent = Component:extend("Parent")

            function Parent.init(p34)
                local function v19()
                    return p34.state
                end

                v18 = v19
            end

            function Parent.render(self)
                return createElement(Child, {
                    callback = function(p36, p37)
                        self:setState({
                            [p36] = p37
                        })
                    end
                })
            end

            local element = createElement(Parent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
            expect(v18().foo).to.equal(1)
            expect(v18().bar).to.equal(3)
            reconciler.unmountVirtualNode(Test)
        end)
        it("should abort properly when functional setState returns nil while deferred", function()
            local Child = Component:extend("Child")

            function Child.render(_)
                return nil
            end

            function Child.didMount(self)
                self.props.callback()
            end

            local Parent = Component:extend("Parent")
            local spy = createSpy(function(p40)
                return createElement(Child, {
                    callback = function()
                        p40:setState(function()
                            return nil
                        end)
                    end
                })
            end)

            Parent.render = spy.value

            local element = createElement(Parent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
            expect(spy.callCount).to.equal(1)
            reconciler.unmountVirtualNode(Test)
        end)
        it("should still apply pending state if a subsequent state update was aborted", function()
            local Child = Component:extend("Child")
            local v20

            function Child.render(_)
                return nil
            end

            function Child.didMount(self)
                self.props.callback(function()
                    return {
                        foo = 1
                    }
                end)
                self.props.callback(function()
                    return nil
                end)
            end

            local Parent = Component:extend("Parent")

            function Parent.init(p43)
                local function v21()
                    return p43.state
                end

                v20 = v21
            end

            function Parent.render(self)
                return createElement(Child, {
                    callback = function(p45)
                        self:setState(p45)
                    end
                })
            end

            local element = createElement(Parent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
            expect(v20().foo).to.equal(1)
            reconciler.unmountVirtualNode(Test)
        end)
        it("should not re-process new state when pending state is present after update", function()
            local v22, v23
            local MyComponent = Component:extend("MyComponent")

            function MyComponent.init(self)
                self:setState({
                    hasUpdatedOnce = false,
                    counter = 0
                })

                local function v24(p47)
                    self:setState(p47)
                end

                v22 = v24

                local function v25()
                    return self.state
                end

                v23 = v25
            end

            function MyComponent.render(_)
                return nil
            end

            function MyComponent.didUpdate(self)
                if self.state.hasUpdatedOnce == false then
                    self:setState({
                        hasUpdatedOnce = true
                    })
                end
            end

            local element = createElement(MyComponent)

            reconciler.mountVirtualNode(element, nil, "Test")
            expect(v23().hasUpdatedOnce).to.equal(false)
            expect(v23().counter).to.equal(0)
            v22(function(p50)
                return {
                    counter = p50.counter + 1
                }
            end)
            expect(v23().hasUpdatedOnce).to.equal(true)
            expect(v23().counter).to.equal(1)
        end)
        it("should throw when an infinite update is triggered", function()
            local InfiniteUpdater = Component:extend("InfiniteUpdater")

            function InfiniteUpdater.render(_)
                return nil
            end

            function InfiniteUpdater.didMount(self)
                self:setState({})
            end

            function InfiniteUpdater.didUpdate(self)
                self:setState({})
            end

            local element = createElement(InfiniteUpdater)
            local mountVirtualNode = reconciler.mountVirtualNode
            local ok, result = pcall(mountVirtualNode, element, nil, "Test")

            expect(ok).to.equal(false)
            expect(result:find("InfiniteUpdater")).to.be.ok()
            expect(result:find("reached the setState update recursion limit")).to.be.ok()
        end)
        itSKIP("should process single updates with both new and pending state", function()
        end)
        it("should call trigger update after didMount when setting state in didMount", function()
            local MyComponent = Component:extend("MyComponent")

            function MyComponent.init(self)
                self:setState({
                    status = "initial mount"
                })
                self.isMounted = false
            end

            function MyComponent.render(_)
                return nil
            end

            function MyComponent.didMount(self)
                self:setState({
                    status = "mounted"
                })
                self.isMounted = true
            end

            function MyComponent.didUpdate(self, _, prevState)
                expect(prevState.status).to.equal("initial mount")
                expect(self.state.status).to.equal("mounted")
                expect(self.isMounted).to.equal(true)
            end

            local element = createElement(MyComponent)
            local Test = reconciler.mountVirtualNode(element, nil, "Test")

            expect(Test).to.be.ok()
        end)
    end)
end
