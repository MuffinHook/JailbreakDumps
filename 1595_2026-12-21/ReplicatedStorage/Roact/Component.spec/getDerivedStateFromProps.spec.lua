return function()
    local assertDeepEqual = require(script.Parent.Parent.assertDeepEqual)
    local createSpy = require(script.Parent.Parent.createSpy)
    local createElement = require(script.Parent.Parent.createElement)
    local createFragment = require(script.Parent.Parent.createFragment)
    local createReconciler = require(script.Parent.Parent.createReconciler)
    local NoopRenderer = require(script.Parent.Parent.NoopRenderer)
    local Component = require(script.Parent.Parent.Component)
    local reconciler = createReconciler(NoopRenderer)

    it("should be invoked on initial mount", function()
        local spy = createSpy()
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.render(_)
            return nil
        end

        local element = createElement(WithDerivedState, {
            someProp = 1
        })

        reconciler.mountVirtualNode(element, nil, "WithDerivedState")
        expect(spy.callCount).to.equal(1)

        local state = spy:captureValues("props", "state")

        assertDeepEqual(state.props, {
            someProp = 1
        })
        assertDeepEqual(state.state, {})
    end)
    it("should be invoked when updated via props", function()
        local spy = createSpy()
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.render(_)
            return nil
        end

        local WithDerivedState2 = reconciler.mountVirtualNode(
            createElement(WithDerivedState, {
                someProp = 1
            }),
            nil,
            "WithDerivedState"
        )

        reconciler.updateVirtualNode(
            WithDerivedState2,
            createElement(WithDerivedState, {
                someProp = 2
            })
        )
        expect(spy.callCount).to.equal(2)

        local state = spy:captureValues("props", "state")

        assertDeepEqual(state.props, {
            someProp = 2
        })
        assertDeepEqual(state.state, {})
    end)
    it("should be invoked when updated via state", function()
        local spy = createSpy()
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.init(self)
            self:setState({
                someState = 1
            })
        end

        function WithDerivedState.render(_)
            return nil
        end

        local element = createElement(WithDerivedState)
        local WithDerivedState2 = reconciler.mountVirtualNode(element, nil, "WithDerivedState")

        reconciler.updateVirtualNode(WithDerivedState2, element, {
            someState = 2
        })
        expect(spy.callCount).to.equal(4)

        local state = spy:captureValues("props", "state")

        assertDeepEqual(state.props, {})
        assertDeepEqual(state.state, {
            someState = 2
        })
    end)
    it("should be invoked when updating via state in init (which skips reconciliation)", function()
        local spy = createSpy()
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.init(self)
            self:setState({
                stateFromInit = 1
            })
        end

        function WithDerivedState.render(_)
            return nil
        end

        local element = createElement(WithDerivedState, {
            someProp = 1
        })

        reconciler.mountVirtualNode(element, nil, "WithDerivedState")
        expect(spy.callCount).to.equal(3)

        local state = spy:captureValues("props", "state")

        assertDeepEqual(state.props, {
            someProp = 1
        })
        assertDeepEqual(state.state, {
            stateFromInit = 1
        })
    end)
    it("should receive defaultProps", function()
        local spy = createSpy()
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.defaultProps = {
            someDefaultProp = "foo"
        }
        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.render(_)
            return nil
        end

        local element = createElement(WithDerivedState, {
            someProp = 1
        })
        local WithDerivedState2 = reconciler.mountVirtualNode(element, nil, "WithDerivedState")

        expect(spy.callCount).to.equal(1)
        assertDeepEqual(spy:captureValues("props", "state").props, {
            someDefaultProp = "foo",
            someProp = 1
        })

        local element2 = createElement(WithDerivedState, {
            someProp = 2
        })

        reconciler.updateVirtualNode(WithDerivedState2, element2)
        expect(spy.callCount).to.equal(2)
        assertDeepEqual(spy:captureValues("props", "state").props, {
            someDefaultProp = "foo",
            someProp = 2
        })
    end)
    it("should derive state for all setState updates, even when deferred", function()
        local Child = Component:extend("Child")
        local spy = createSpy(function()
            return {}
        end)
        local spy2 = createSpy()

        function Child.render(_)
            return nil
        end

        function Child.didMount(self)
            self.props.callback()
        end

        local Parent = Component:extend("Parent")

        Parent.getDerivedStateFromProps = spy2.value

        function Parent.render(self)
            local function callback()
                self:setState(spy.value)
            end

            return createFragment({
                ChildA = createElement(Child, {
                    callback = callback
                }),
                ChildB = createElement(Child, {
                    callback = callback
                })
            })
        end

        local element = createElement(Parent)

        reconciler.mountVirtualNode(element, nil, "Test")
        expect(spy.callCount).to.equal(2)
        expect(spy2.callCount).to.equal(3)
    end)
    it("should have derived state after assigning to state in init", function()
        local v1
        local spy = createSpy(function()
            return {
                derived = true
            }
        end)
        local WithDerivedState = Component:extend("WithDerivedState")

        WithDerivedState.getDerivedStateFromProps = spy.value

        function WithDerivedState.init(self)
            self.state = {
                init = true
            }

            local function v2()
                return self.state
            end

            v1 = v2
        end

        function WithDerivedState.render(_)
            return nil
        end

        local element = createElement(WithDerivedState)

        reconciler.mountVirtualNode(element, nil, "WithDerivedState")
        expect(spy.callCount).to.equal(2)
        assertDeepEqual(v1(), {
            init = true,
            derived = true
        })
    end)
end
