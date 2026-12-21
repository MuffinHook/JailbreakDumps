return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Component = require(script.Parent.Component)
    local NoopRenderer = require(script.Parent.NoopRenderer)
    local Children = require(script.Parent.PropMarkers.Children)
    local createContext = require(script.Parent.createContext)
    local createElement = require(script.Parent.createElement)
    local createFragment = require(script.Parent.createFragment)
    local createReconciler = require(script.Parent.createReconciler)
    local createSpy = require(script.Parent.createSpy)
    local reconciler = createReconciler(NoopRenderer)
    local RobloxRenderer = require(script.Parent.RobloxRenderer)
    local reconciler2 = createReconciler(RobloxRenderer)

    it("should return a table", function()
        local context = createContext("Test")

        expect(context).to.be.ok()
        expect((type(context))).to.equal("table")
    end)
    it("should contain a Provider and a Consumer", function()
        local context = createContext("Test")

        expect(context.Provider).to.be.ok()
        expect(context.Consumer).to.be.ok()
    end)
    describe("Provider", function()
        it("should render its children", function()
            local context = createContext("Test")
            local spy = createSpy(function()
                return nil
            end)
            local element = createElement(context.Provider, {
                value = "Test"
            }, {
                Listener = createElement(spy.value)
            })
            local virtualTree = reconciler.mountVirtualTree(element, nil, "Provide Tree")

            reconciler.unmountVirtualTree(virtualTree)
            expect(spy.callCount).to.equal(1)
        end)
    end)
    describe("Consumer", function()
        it("should expect a render function", function()
            local element = createElement(createContext("Test").Consumer)

            expect(function()
                reconciler.mountVirtualTree(element, nil, "Provide Tree")
            end).to.throw()
        end)
        it("should return the default value if there is no Provider", function()
            local spy = createSpy()
            local element = createElement(createContext("Test").Consumer, {
                render = spy.value
            })
            local virtualTree = reconciler.mountVirtualTree(element, nil, "Provide Tree")

            reconciler.unmountVirtualTree(virtualTree)
            spy:assertCalledWith("Test")
        end)
        it("should pass the value to the render function", function()
            local spy = createSpy()
            local context = createContext("Test")

            local function Listener()
                return createElement(context.Consumer, {
                    render = spy.value
                })
            end

            local element = createElement(context.Provider, {
                value = "NewTest"
            }, {
                Listener = createElement(Listener)
            })
            local virtualTree = reconciler.mountVirtualTree(element, nil, "Provide Tree")

            reconciler.unmountVirtualTree(virtualTree)
            spy:assertCalledWith("NewTest")
        end)
        it("should update when the value updates", function()
            local spy = createSpy()
            local context = createContext("Test")

            local function Listener()
                return createElement(context.Consumer, {
                    render = spy.value
                })
            end

            local element = createElement(context.Provider, {
                value = "NewTest"
            }, {
                Listener = createElement(Listener)
            })
            local virtualTree = reconciler.mountVirtualTree(element, nil, "Provide Tree")

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith("NewTest")
            reconciler.updateVirtualTree(
                virtualTree,
                createElement(context.Provider, {
                    value = "ThirdTest"
                }, {
                    Listener = createElement(Listener)
                })
            )
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWith("ThirdTest")
            reconciler.unmountVirtualTree(virtualTree)
        end)
        it("should update when the value updates through an update blocking component", function()
            local spy = createSpy()
            local context = createContext("Test")
            local UpdateBlocker = Component:extend("UpdateBlocker")

            function UpdateBlocker.render(self)
                return createFragment(self.props[Children])
            end

            function UpdateBlocker.shouldUpdate(_)
                return false
            end

            local function Listener()
                return createElement(context.Consumer, {
                    render = spy.value
                })
            end

            local element = createElement(context.Provider, {
                value = "NewTest"
            }, {
                Blocker = createElement(UpdateBlocker, nil, {
                    Listener = createElement(Listener)
                })
            })
            local virtualTree = reconciler.mountVirtualTree(element, nil, "Provide Tree")

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith("NewTest")
            reconciler.updateVirtualTree(
                virtualTree,
                createElement(context.Provider, {
                    value = "ThirdTest"
                }, {
                    Blocker = createElement(UpdateBlocker, nil, {
                        Listener = createElement(Listener)
                    })
                })
            )
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWith("ThirdTest")
            reconciler.unmountVirtualTree(virtualTree)
        end)
        it("should behave correctly when the default value is nil", function()
            local context = createContext(nil)
            local spy = createSpy()

            local function Listener()
                return createElement(context.Consumer, {
                    render = spy.value
                })
            end

            local virtualTree = reconciler.mountVirtualTree(createElement(Listener), nil, "Provide Tree")

            expect(spy.callCount).to.equal(1)
            spy:assertCalledWith(nil)

            local v1 = reconciler.updateVirtualTree(virtualTree, createElement(Listener))

            reconciler.unmountVirtualTree(v1)
            expect(spy.callCount).to.equal(2)
            spy:assertCalledWith(nil)
        end)
    end)
    describe("Update order", function()
        it("should update context at the same time as props", function()
            local v2 = false
            local v3 = false
            local n1 = 0
            local context = createContext("default")

            local function Listener(props)
                return createElement(context.Consumer, {
                    render = function(p3)
                        n1 += 1

                        if p3 == "context_1" then
                            expect(props.someProp).to.equal("prop_1")
                            v2 = true
                        elseif p3 == "context_2" then
                            expect(props.someProp).to.equal("prop_2")
                            v3 = true
                        else
                            error("Unexpected context value")
                        end
                    end
                })
            end

            local element = createElement(context.Provider, {
                value = "context_1"
            }, {
                Child = createElement(Listener, {
                    someProp = "prop_1"
                })
            })
            local element2 = createElement(context.Provider, {
                value = "context_2"
            }, {
                Child = createElement(Listener, {
                    someProp = "prop_2"
                })
            })
            local UpdateObservationIsFun = reconciler.mountVirtualTree(element, nil, "UpdateObservationIsFun")

            reconciler.updateVirtualTree(UpdateObservationIsFun, element2)
            expect(n1).to.equal(2)
            expect(v2).to.equal(true)
            expect(v3).to.equal(true)
        end)
    end)
    it("does not throw if willUnmount is called twice on a context consumer", function()
        local context = createContext({})
        local LowestComponent = Component:extend("LowestComponent")

        function LowestComponent.init(_)
        end

        function LowestComponent.render(_)
            return createElement("Frame")
        end

        function LowestComponent.didMount(self)
            self.props.onDidMountCallback()
        end

        local FirstComponent = Component:extend("FirstComponent")

        function FirstComponent.init(_)
        end

        function FirstComponent.render(_)
            return createElement(context.Consumer, {
                render = function()
                    return createElement("TextLabel")
                end
            })
        end

        local ChildComponent = Component:extend("ChildComponent")

        function ChildComponent.init(self)
            self:setState({
                firstTime = true
            })
        end

        local v4

        function ChildComponent.render(self)
            if self.state.firstTime then
                return createElement(FirstComponent)
            end

            return createElement(LowestComponent, {
                onDidMountCallback = self.props.onDidMountCallback
            })
        end

        function ChildComponent.didMount(self)
            local function v5()
                self:setState({
                    firstTime = false
                })
            end

            v4 = v5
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
                Provider = createElement(context.Provider, {
                    value = {}
                }, {
                    ChildComponent = createElement(ChildComponent, {
                        count = self.state.count,
                        onDidMountCallback = self.onDidMountCallback
                    })
                })
            })
        end

        local ScreenGui = Instance.new("ScreenGui")

        ScreenGui.Parent = ReplicatedStorage
        reconciler2.mountVirtualNode(createElement(ParentComponent), ScreenGui, "Some Key")
        expect(function()
            v4()
        end).never.to.throw()
    end)
end
