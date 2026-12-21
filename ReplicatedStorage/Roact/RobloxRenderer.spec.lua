return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local assertDeepEqual = require(script.Parent.assertDeepEqual)
    local Binding = require(script.Parent.Binding)
    local Children = require(script.Parent.PropMarkers.Children)
    local Component = require(script.Parent.Component)
    local createElement = require(script.Parent.createElement)
    local createFragment = require(script.Parent.createFragment)
    local createReconciler = require(script.Parent.createReconciler)
    local createRef = require(script.Parent.createRef)
    local createSpy = require(script.Parent.createSpy)
    local GlobalConfig = require(script.Parent.GlobalConfig)
    local Portal = require(script.Parent.Portal)
    local Ref = require(script.Parent.PropMarkers.Ref)
    local Event = require(script.Parent.PropMarkers.Event)
    local RobloxRenderer = require(script.Parent.RobloxRenderer)
    local reconciler = createReconciler(RobloxRenderer)

    describe("mountHostNode", function()
        it("should create instances with correct props", function()
            local Folder = Instance.new("Folder")
            local element = createElement("StringValue", {
                Value = "Hello!"
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(child.ClassName).to.equal("StringValue")
            expect(child.Value).to.equal("Hello!")
            expect(child.Name).to.equal("Some Key")
        end)
        it("should create children with correct names and props", function()
            local Folder = Instance.new("Folder")
            local element = createElement("StringValue", {
                Value = "Hey there!"
            }, {
                ChildA = createElement("IntValue", {
                    Value = 173
                }),
                ChildB = createElement("Folder")
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(child.ClassName).to.equal("StringValue")
            expect(child.Value).to.equal("Hey there!")
            expect(child.Name).to.equal("Some Key")
            expect(#child:GetChildren()).to.equal(2)

            local ChildA = child.ChildA
            local ChildB = child.ChildB

            expect(ChildA).to.be.ok()
            expect(ChildB).to.be.ok()
            expect(ChildA.ClassName).to.equal("IntValue")
            expect(ChildA.Value).to.equal(173)
            expect(ChildB.ClassName).to.equal("Folder")
        end)
        it("should attach Bindings to Roblox properties", function()
            local Folder = Instance.new("Folder")
            local value, v1 = Binding.create(10)
            local element = createElement("IntValue", {
                Value = value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(child.ClassName).to.equal("IntValue")
            expect(child.Value).to.equal(10)
            v1(20)
            expect(child.Value).to.equal(20)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should connect Binding refs", function()
            local Folder = Instance.new("Folder")
            local ref = createRef()
            local element = createElement("Frame", {
                [Ref] = ref
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(ref.current).to.be.ok()
            expect(ref.current).to.equal(child)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should call function refs", function()
            local Folder = Instance.new("Folder")
            local spy = createSpy()
            local element = createElement("Frame", {
                [Ref] = spy.value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith(child)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should throw if setting invalid instance properties", function()
            local t1 = {
                elementTracing = true
            }

            GlobalConfig.scoped(t1, function()
                local Folder = Instance.new("Folder")
                local element = createElement("Frame", {
                    Frob = 6
                })
                local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")
                local mountHostNode = RobloxRenderer.mountHostNode
                local ok, result = pcall(mountHostNode, reconciler, virtualNode)

                assert(not ok, "Expected call to fail")
                expect(result:find("Frob")).to.be.ok()
                expect(result:find("Frame")).to.be.ok()
                expect(result:find("RobloxRenderer%.spec")).to.be.ok()
            end)
        end)
    end)
    describe("updateHostNode", function()
        it("should update node props and children", function()
            local Folder = Instance.new("Folder")
            local Value = Instance.new("StringValue").Value
            local element = createElement("StringValue", {
                Value = "foo"
            }, {
                ChildA = createElement("IntValue", {
                    Value = 1
                }),
                ChildB = createElement("BoolValue", {
                    Value = true
                }),
                ChildC = createElement("StringValue", {
                    Value = "test"
                }),
                ChildD = createElement("StringValue", {
                    Value = "test"
                })
            })
            local updateHostNodeTest = reconciler.createVirtualNode(element, Folder, "updateHostNodeTest")

            RobloxRenderer.mountHostNode(reconciler, updateHostNodeTest)

            local element2 = createElement("StringValue", {
                Value = "bar"
            }, {
                ChildA = createElement("StringValue", {
                    Value = "test"
                }),
                ChildB = createElement("BoolValue", {
                    Value = false
                }),
                ChildC = createElement("StringValue", {}),
                ChildE = createElement("Folder", {})
            })

            RobloxRenderer.updateHostNode(reconciler, updateHostNodeTest, element2)

            local updateHostNodeTest2 = Folder.updateHostNodeTest

            expect(updateHostNodeTest2.ClassName).to.equal("StringValue")
            expect(updateHostNodeTest2.Value).to.equal("bar")
            expect(#updateHostNodeTest2:GetChildren()).to.equal(4)

            local ChildA = updateHostNodeTest2.ChildA

            expect(ChildA.ClassName).to.equal("StringValue")
            expect(ChildA.Value).to.equal("test")

            local ChildB = updateHostNodeTest2.ChildB

            expect(ChildB.ClassName).to.equal("BoolValue")
            expect(ChildB.Value).to.equal(false)

            local ChildC = updateHostNodeTest2.ChildC

            expect(ChildC.ClassName).to.equal("StringValue")
            expect(ChildC.Value).to.equal(Value)

            local ChildE = updateHostNodeTest2.ChildE

            expect(ChildE.ClassName).to.equal("Folder")
        end)
        it("should update Bindings", function()
            local Folder = Instance.new("Folder")
            local value, v3 = Binding.create(10)
            local element = createElement("IntValue", {
                Value = value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)

            local child = Folder:GetChildren()[1]

            expect(child.Value).to.equal(10)

            local v2, v4 = Binding.create(99)
            local element2 = createElement("IntValue", {
                Value = v2
            })

            RobloxRenderer.updateHostNode(reconciler, virtualNode, element2)
            expect(child.Value).to.equal(99)
            v3(123)
            expect(child.Value).to.equal(99)
            v4(123)
            expect(child.Value).to.equal(123)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should update Binding refs", function()
            local Folder = Instance.new("Folder")
            local ref = createRef()
            local ref2 = createRef()
            local element = createElement("Frame", {
                [Ref] = ref
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(ref.current).to.equal(child)
            expect(ref2.current).never.to.be.ok()

            local element2 = createElement("Frame", {
                [Ref] = ref2
            })

            RobloxRenderer.updateHostNode(reconciler, virtualNode, element2)
            expect(ref.current).never.to.be.ok()
            expect(ref2.current).to.equal(child)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should call old function refs with nil and new function refs with a valid rbx", function()
            local Folder = Instance.new("Folder")
            local spy = createSpy()
            local spy2 = createSpy()
            local element = createElement("Frame", {
                [Ref] = spy.value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith(child)
            expect(spy2.callCount).to.equal(0)

            local element2 = createElement("Frame", {
                [Ref] = spy2.value
            })

            RobloxRenderer.updateHostNode(reconciler, virtualNode, element2)
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWith(nil)
            expect(spy2.callCount).to.equal(1)
            spy2:assertCalledWith(child)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
        end)
        it("should not call function refs again if they didn't change", function()
            local Folder = Instance.new("Folder")
            local spy = createSpy()
            local element = createElement("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                [Ref] = spy.value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith(child)

            local element2 = createElement("Frame", {
                Size = UDim2.new(0.5, 0, 0.5, 0),
                [Ref] = spy.value
            })

            RobloxRenderer.updateHostNode(reconciler, virtualNode, element2)
            expect(spy.callCount).to.equal(1)
        end)
        it("should throw if setting invalid instance properties", function()
            local t2 = {
                elementTracing = true
            }

            GlobalConfig.scoped(t2, function()
                local Folder = Instance.new("Folder")
                local Frame = createElement("Frame")
                local element = createElement("Frame", {
                    Frob = 6
                })
                local virtualNode = reconciler.createVirtualNode(Frame, Folder, "Some Key")

                RobloxRenderer.mountHostNode(reconciler, virtualNode)

                local updateHostNode = RobloxRenderer.updateHostNode
                local ok, result = pcall(updateHostNode, reconciler, virtualNode, element)

                assert(not ok, "Expected call to fail")
                expect(result:find("Frob")).to.be.ok()
                expect(result:find("Frame")).to.be.ok()
                expect(result:find("RobloxRenderer%.spec")).to.be.ok()
            end)
        end)
        it("should delete instances when reconciling to nil children", function()
            local Folder = Instance.new("Folder")
            local element = createElement("Frame", {
                Size = UDim2.new(1, 0, 1, 0)
            }, {
                child = createElement("Frame")
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)

            local element2 = createElement("Frame", {
                Size = UDim2.new(0.5, 0, 0.5, 0)
            })

            RobloxRenderer.updateHostNode(reconciler, virtualNode, element2)
            expect(#child:GetChildren()).to.equal(0)
        end)
    end)
    describe("unmountHostNode", function()
        it("should delete instances from the inside-out", function()
            local Folder = Instance.new("Folder")
            local element = createElement("Folder", nil, {
                Child = createElement("Folder", nil, {
                    Grandchild = createElement("Folder")
                })
            })
            local Root = reconciler.mountVirtualNode(element, Folder, "Root")

            expect(#Folder:GetChildren()).to.equal(1)

            local child = Folder:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)

            local child2 = child:GetChildren()[1]

            expect(#child2:GetChildren()).to.equal(1)

            local child3 = child2:GetChildren()[1]

            RobloxRenderer.unmountHostNode(reconciler, Root)
            expect(child3.Parent).to.equal(nil)
            expect(child2.Parent).to.equal(nil)
            expect(child.Parent).to.equal(nil)
        end)
        it("should unsubscribe from any Bindings", function()
            local Folder = Instance.new("Folder")
            local value, v5 = Binding.create(10)
            local element = createElement("IntValue", {
                Value = value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)

            local child = Folder:GetChildren()[1]

            expect(child.Value).to.equal(10)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
            v5(56)
            expect(child.Value).to.equal(10)
        end)
        it("should clear Binding refs", function()
            local Folder = Instance.new("Folder")
            local ref = createRef()
            local element = createElement("Frame", {
                [Ref] = ref
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(ref.current).to.be.ok()
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
            expect(ref.current).never.to.be.ok()
        end)
        it("should call function refs with nil", function()
            local Folder = Instance.new("Folder")
            local spy = createSpy()
            local element = createElement("Frame", {
                [Ref] = spy.value
            })
            local virtualNode = reconciler.createVirtualNode(element, Folder, "Some Key")

            RobloxRenderer.mountHostNode(reconciler, virtualNode)
            expect(spy.callCount).to.equal(1)
            RobloxRenderer.unmountHostNode(reconciler, virtualNode)
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWith(nil)
        end)
    end)
    describe("Portals", function()
        it("should create and destroy instances as children of `target`", function()
            local Folder = Instance.new("Folder")

            local function FunctionComponent(props)
                return createElement("IntValue", {
                    Value = props.value
                })
            end

            local element = createElement(Portal, {
                target = Folder
            }, {
                folderOne = createElement("Folder"),
                folderTwo = createElement("Folder"),
                intValueOne = createElement(FunctionComponent, {
                    value = 42
                })
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "Some Key")

            expect(#Folder:GetChildren()).to.equal(3)
            expect(Folder:FindFirstChild("folderOne")).to.be.ok()
            expect(Folder:FindFirstChild("folderTwo")).to.be.ok()
            expect(Folder:FindFirstChild("intValueOne")).to.be.ok()
            expect(Folder:FindFirstChild("intValueOne").Value).to.equal(42)
            reconciler.unmountVirtualNode(virtualNode)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
        it("should pass prop updates through to children", function()
            local Folder = Instance.new("Folder")
            local element = createElement(Portal, {
                target = Folder
            }, {
                ChildValue = createElement("IntValue", {
                    Value = 1
                })
            })
            local element2 = createElement(Portal, {
                target = Folder
            }, {
                ChildValue = createElement("IntValue", {
                    Value = 2
                })
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "A Host Key")

            expect(#Folder:GetChildren()).to.equal(1)

            local ChildValue = Folder.ChildValue

            expect(ChildValue.Value).to.equal(1)

            local v6 = reconciler.updateVirtualNode(virtualNode, element2)

            expect(#Folder:GetChildren()).to.equal(1)

            local ChildValue2 = Folder.ChildValue

            expect(ChildValue).to.equal(ChildValue2)
            expect(ChildValue2.Value).to.equal(2)
            reconciler.unmountVirtualNode(v6)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
        it("should throw if `target` is nil", function()
            local element = createElement(Portal)

            expect(function()
                reconciler.mountVirtualNode(element, nil, "Keys for Everyone")
            end).to.throw()
        end)
        it("should throw if `target` is not a Roblox instance", function()
            local element = createElement(Portal, {
                target = {}
            })

            expect(function()
                reconciler.mountVirtualNode(element, nil, "Unleash the keys!")
            end).to.throw()
        end)
        it("should recreate instances if `target` changes in an update", function()
            local Folder = Instance.new("Folder")
            local Folder2 = Instance.new("Folder")
            local element = createElement(Portal, {
                target = Folder
            }, {
                ChildValue = createElement("IntValue", {
                    Value = 1
                })
            })
            local element2 = createElement(Portal, {
                target = Folder2
            }, {
                ChildValue = createElement("IntValue", {
                    Value = 2
                })
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "Some Key")

            expect(#Folder:GetChildren()).to.equal(1)
            expect(#Folder2:GetChildren()).to.equal(0)

            local ChildValue = Folder.ChildValue

            expect(ChildValue.Value).to.equal(1)

            local v7 = reconciler.updateVirtualNode(virtualNode, element2)

            expect(#Folder:GetChildren()).to.equal(0)
            expect(#Folder2:GetChildren()).to.equal(1)

            local ChildValue2 = Folder2.ChildValue

            expect(ChildValue2.Value).to.equal(2)
            reconciler.unmountVirtualNode(v7)
            expect(#Folder:GetChildren()).to.equal(0)
            expect(#Folder2:GetChildren()).to.equal(0)
        end)
    end)
    describe("Fragments", function()
        it("should parent the fragment's elements into the fragment's parent", function()
            local Folder = Instance.new("Folder")
            local fragment = createFragment({
                key = createElement("IntValue", {
                    Value = 1
                }),
                key2 = createElement("IntValue", {
                    Value = 2
                })
            })
            local test = reconciler.mountVirtualNode(fragment, Folder, "test")

            expect(Folder:FindFirstChild("key")).to.be.ok()
            expect(Folder.key.ClassName).to.equal("IntValue")
            expect(Folder.key.Value).to.equal(1)
            expect(Folder:FindFirstChild("key2")).to.be.ok()
            expect(Folder.key2.ClassName).to.equal("IntValue")
            expect(Folder.key2.Value).to.equal(2)
            reconciler.unmountVirtualNode(test)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
        it("should allow sibling fragment to have common keys", function()
            local Folder = Instance.new("Folder")

            local function parent(_)
                return createElement("IntValue", {}, {
                    fragmentA = createFragment({
                        key = createElement("StringValue", {
                            Value = "A"
                        }),
                        key2 = createElement("StringValue", {
                            Value = "B"
                        })
                    }),
                    fragmentB = createFragment({
                        key = createElement("StringValue", {
                            Value = "C"
                        }),
                        key2 = createElement("StringValue", {
                            Value = "D"
                        })
                    })
                })
            end

            local Test = reconciler.mountVirtualNode(createElement(parent), Folder, "Test")
            local Children = Folder.Test:GetChildren()

            expect(#Children).to.equal(4)

            local t3 = {}

            for _, child in pairs(Children) do
                expect(child.ClassName).to.equal("StringValue")
                t3[child.Value] = 1 + (t3[child.Value] or 0)
            end

            expect(t3.A).to.equal(1)
            expect(t3.B).to.equal(1)
            expect(t3.C).to.equal(1)
            expect(t3.D).to.equal(1)
            reconciler.unmountVirtualNode(Test)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
        it("should render nested fragments", function()
            local Folder = Instance.new("Folder")
            local fragment = createFragment({
                key = createFragment({
                    TheValue = createElement("IntValue", {
                        Value = 1
                    }),
                    TheOtherValue = createElement("IntValue", {
                        Value = 2
                    })
                })
            })
            local Test = reconciler.mountVirtualNode(fragment, Folder, "Test")

            expect(Folder:FindFirstChild("TheValue")).to.be.ok()
            expect(Folder.TheValue.ClassName).to.equal("IntValue")
            expect(Folder.TheValue.Value).to.equal(1)
            expect(Folder:FindFirstChild("TheOtherValue")).to.be.ok()
            expect(Folder.TheOtherValue.ClassName).to.equal("IntValue")
            expect(Folder.TheOtherValue.Value).to.equal(2)
            reconciler.unmountVirtualNode(Test)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
        it("should not add any instances if the fragment is empty", function()
            local Folder = Instance.new("Folder")
            local test = reconciler.mountVirtualNode(createFragment({}), Folder, "test")

            expect(#Folder:GetChildren()).to.equal(0)
            reconciler.unmountVirtualNode(test)
            expect(#Folder:GetChildren()).to.equal(0)
        end)
    end)
    describe("Context", function()
        it("should pass context values through Roblox host nodes", function()
            local Consumer = Component:extend("Consumer")
            local v8

            function Consumer.init(self)
                v8 = {
                    hello = self:__getContext("hello")
                }
            end

            function Consumer.render(_)
            end

            local element = createElement("Folder", nil, {
                Consumer = createElement(Consumer)
            })
            local t4 = {
                hello = "world"
            }
            local virtualNode = reconciler.mountVirtualNode(element, nil, "Context Test", t4)

            expect(v8).never.to.equal(t4)
            assertDeepEqual(v8, t4)
            reconciler.unmountVirtualNode(virtualNode)
        end)
        it("should pass context values through portal nodes", function()
            local Folder = Instance.new("Folder")
            local Provider = Component:extend("Provider")

            function Provider.init(self)
                self:__addContext("foo", "bar")
            end

            function Provider.render(self)
                return createElement("Folder", nil, self.props[Children])
            end

            local Consumer = Component:extend("Consumer")
            local v9

            function Consumer.init(self)
                v9 = {
                    foo = self:__getContext("foo")
                }
            end

            function Consumer.render(_)
                return nil
            end

            local element = createElement(Provider, nil, {
                Portal = createElement(Portal, {
                    target = Folder
                }, {
                    Consumer = createElement(Consumer)
                })
            })

            reconciler.mountVirtualNode(element, nil, "Some Key")
            assertDeepEqual(v9, {
                foo = "bar"
            })
        end)
    end)
    describe("Legacy context", function()
        it("should pass context values through Roblox host nodes", function()
            local Consumer = Component:extend("Consumer")
            local _context

            function Consumer.init(self)
                _context = self._context
            end

            function Consumer.render(_)
            end

            local element = createElement("Folder", nil, {
                Consumer = createElement(Consumer)
            })
            local t5 = {
                hello = "world"
            }
            local virtualNode = reconciler.mountVirtualNode(element, nil, "Context Test", nil, t5)

            expect(_context).never.to.equal(t5)
            assertDeepEqual(_context, t5)
            reconciler.unmountVirtualNode(virtualNode)
        end)
        it("should pass context values through portal nodes", function()
            local Folder = Instance.new("Folder")
            local Provider = Component:extend("Provider")

            function Provider.init(self)
                self._context.foo = "bar"
            end

            function Provider.render(self)
                return createElement("Folder", nil, self.props[Children])
            end

            local Consumer = Component:extend("Consumer")
            local _context

            function Consumer.init(self)
                _context = self._context
            end

            function Consumer.render(_)
                return nil
            end

            local element = createElement(Provider, nil, {
                Portal = createElement(Portal, {
                    target = Folder
                }, {
                    Consumer = createElement(Consumer)
                })
            })

            reconciler.mountVirtualNode(element, nil, "Some Key")
            assertDeepEqual(_context, {
                foo = "bar"
            })
        end)
    end)
    describe("Integration Tests", function()
        local Folder

        beforeEach(function()
            Folder = Instance.new("Folder")
            Folder.Parent = ReplicatedStorage
        end)
        afterEach(function()
            Folder:Destroy()
            Folder = nil
        end)
        it("should not allow re-entrancy in updateChildren", function()
            local ChildComponent = Component:extend("ChildComponent")

            function ChildComponent.init(self)
                self:setState({
                    firstTime = true
                })
            end

            local v10

            function ChildComponent.render(self)
                if self.state.firstTime then
                    return createElement("Frame")
                end

                return createElement("TextLabel")
            end

            function ChildComponent.didMount(self)
                v10 = coroutine.create(function()
                    self:setState({
                        firstTime = false
                    })
                end)
            end

            local ParentComponent = Component:extend("ParentComponent")

            function ParentComponent.init(self)
                self:setState({
                    count = 1
                })
                self.childAdded = function()
                    self:setState({
                        count = self.state.count + 1
                    })
                end
            end

            function ParentComponent.render(self)
                return createElement("Frame", {
                    [Event.ChildAdded] = self.childAdded
                }, {
                    ChildComponent = createElement(ChildComponent, {
                        count = self.state.count
                    })
                })
            end

            local ScreenGui = Instance.new("ScreenGui")

            ScreenGui.Parent = Folder

            local element = createElement(ParentComponent)
            local virtualNode = reconciler.mountVirtualNode(element, ScreenGui, "Some Key")

            coroutine.resume(v10)
            expect(#ScreenGui:GetChildren()).to.equal(1)

            local child = ScreenGui:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)
            reconciler.unmountVirtualNode(virtualNode)
        end)
        it("should not allow re-entrancy in updateChildren even with callbacks", function()
            local LowestComponent = Component:extend("LowestComponent")

            function LowestComponent.render(_)
                return createElement("Frame")
            end

            function LowestComponent.didMount(self)
                self.props.onDidMountCallback()
            end

            local ChildComponent = Component:extend("ChildComponent")

            function ChildComponent.init(self)
                self:setState({
                    firstTime = true
                })
            end

            local v11

            function ChildComponent.render(self)
                if self.state.firstTime then
                    return createElement("Frame")
                end

                return createElement(LowestComponent, {
                    onDidMountCallback = self.props.onDidMountCallback
                })
            end

            function ChildComponent.didMount(self)
                v11 = coroutine.create(function()
                    self:setState({
                        firstTime = false
                    })
                end)
            end

            local ParentComponent = Component:extend("ParentComponent")
            local n1 = 0

            function ParentComponent.init(self)
                self:setState({
                    count = 1
                })
                self.onDidMountCallback = function()
                    n1 += 1

                    if self.state.count < 5 then
                        self:setState({
                            count = self.state.count + 1
                        })
                    end
                end
            end

            function ParentComponent.render(self)
                return createElement("Frame", {}, {
                    ChildComponent = createElement(ChildComponent, {
                        count = self.state.count,
                        onDidMountCallback = self.onDidMountCallback
                    })
                })
            end

            local ScreenGui = Instance.new("ScreenGui")

            ScreenGui.Parent = Folder

            local element = createElement(ParentComponent)
            local virtualNode = reconciler.mountVirtualNode(element, ScreenGui, "Some Key")

            coroutine.resume(v11)
            expect(#ScreenGui:GetChildren()).to.equal(1)

            local child = ScreenGui:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)

            local v12 = n1 <= 2

            expect(v12).to.equal(true)
            reconciler.unmountVirtualNode(virtualNode)
        end)
        it("should never call unmount twice in the case of update children re-rentrancy", function()
            local t6 = {}

            local function addUnmount(unmount)
                t6[unmount] += 1
            end

            local function addInit(init)
                t6[init] = 0
            end

            local LowestComponent = Component:extend("LowestComponent")

            function LowestComponent.init(p26)
                t6[tostring(p26)] = 0
            end

            function LowestComponent.render(_)
                return createElement("Frame")
            end

            function LowestComponent.didMount(self)
                self.props.onDidMountCallback()
            end

            function LowestComponent.willUnmount(p29)
                t6[tostring(p29)] += 1
            end

            local FirstComponent = Component:extend("FirstComponent")

            function FirstComponent.init(p30)
                t6[tostring(p30)] = 0
            end

            function FirstComponent.render(_)
                return createElement("TextLabel")
            end

            function FirstComponent.willUnmount(p32)
                t6[tostring(p32)] += 1
            end

            local ChildComponent = Component:extend("ChildComponent")

            function ChildComponent.init(self)
                t6[tostring(self)] = 0
                self:setState({
                    firstTime = true
                })
            end

            local v13

            function ChildComponent.render(self)
                if self.state.firstTime then
                    return createElement(FirstComponent)
                end

                return createElement(LowestComponent, {
                    onDidMountCallback = self.props.onDidMountCallback
                })
            end

            function ChildComponent.didMount(self)
                v13 = coroutine.create(function()
                    self:setState({
                        firstTime = false
                    })
                end)
            end

            function ChildComponent.willUnmount(p36)
                t6[tostring(p36)] += 1
            end

            local ParentComponent = Component:extend("ParentComponent")
            local n2 = 0

            function ParentComponent.init(self)
                self:setState({
                    count = 1
                })
                self.onDidMountCallback = function()
                    n2 += 1

                    if self.state.count < 5 then
                        self:setState({
                            count = self.state.count + 1
                        })
                    end
                end
            end

            function ParentComponent.render(self)
                return createElement("Frame", {}, {
                    ChildComponent = createElement(ChildComponent, {
                        count = self.state.count,
                        onDidMountCallback = self.onDidMountCallback
                    })
                })
            end

            local ScreenGui = Instance.new("ScreenGui")

            ScreenGui.Parent = Folder

            local element = createElement(ParentComponent)
            local virtualNode = reconciler.mountVirtualNode(element, ScreenGui, "Some Key")

            coroutine.resume(v13)
            expect(#ScreenGui:GetChildren()).to.equal(1)

            local child = ScreenGui:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)

            local v14 = n2 <= 2

            expect(v14).to.equal(true)
            reconciler.unmountVirtualNode(virtualNode)

            for _, value in pairs(t6) do
                expect(value).to.equal(1)
            end
        end)
        it("should never unmount a node unnecesarily in the case of re-rentry", function()
            local LowestComponent = Component:extend("LowestComponent")

            function LowestComponent.render(_)
                return createElement("Frame")
            end

            function LowestComponent.didUpdate(self, prevProps, _)
                if prevProps.firstTime and not self.props.firstTime then
                    self.props.onChangedCallback()
                end
            end

            local ChildComponent = Component:extend("ChildComponent")

            function ChildComponent.init(self)
                self:setState({
                    firstTime = true
                })
            end

            local v15

            function ChildComponent.render(self)
                return createElement(LowestComponent, {
                    firstTime = self.state.firstTime,
                    onChangedCallback = self.props.onChangedCallback
                })
            end

            function ChildComponent.didMount(self)
                v15 = coroutine.create(function()
                    self:setState({
                        firstTime = false
                    })
                end)
            end

            local ParentComponent = Component:extend("ParentComponent")
            local n3 = 0

            function ParentComponent.init(self)
                self:setState({
                    count = 1
                })
                self.onChangedCallback = function()
                    n3 += 1

                    if self.state.count < 5 then
                        self:setState({
                            count = self.state.count + 1
                        })
                    end
                end
            end

            function ParentComponent.render(self)
                return createElement("Frame", {}, {
                    ChildComponent = createElement(ChildComponent, {
                        count = self.state.count,
                        onChangedCallback = self.onChangedCallback
                    })
                })
            end

            local ScreenGui = Instance.new("ScreenGui")

            ScreenGui.Parent = Folder

            local element = createElement(ParentComponent)
            local virtualNode = reconciler.mountVirtualNode(element, ScreenGui, "Some Key")

            coroutine.resume(v15)
            expect(#ScreenGui:GetChildren()).to.equal(1)

            local child = ScreenGui:GetChildren()[1]

            expect(#child:GetChildren()).to.equal(1)
            expect(n3).to.equal(1)
            reconciler.unmountVirtualNode(virtualNode)
        end)
    end)
end
