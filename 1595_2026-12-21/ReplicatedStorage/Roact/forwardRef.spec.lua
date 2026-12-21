return function()
    local assign = require(script.Parent.assign)
    local createElement = require(script.Parent.createElement)
    local createRef = require(script.Parent.createRef)
    local forwardRef = require(script.Parent.forwardRef)
    local createReconciler = require(script.Parent.createReconciler)
    local Component = require(script.Parent.Component)
    local GlobalConfig = require(script.Parent.GlobalConfig)
    local Ref = require(script.Parent.PropMarkers.Ref)
    local reconciler = createReconciler((require(script.Parent.RobloxRenderer)))

    it("should update refs when switching between children", function()
        local function FunctionComponent(props)
            local forwardedRef = props.forwardedRef
            local setRefOnDiv = props.setRefOnDiv
            local forwardedRef2, forwardedRef3

            if setRefOnDiv then
                forwardedRef2 = forwardedRef
            else
                forwardedRef3 = forwardedRef
            end

            return createElement("Frame", nil, {
                First = createElement("Frame", {
                    [Ref] = forwardedRef2
                }, {
                    Child = createElement("TextLabel", {
                        Text = "First"
                    })
                }),
                Second = createElement("ScrollingFrame", {
                    [Ref] = forwardedRef3
                }, {
                    Child = createElement("TextLabel", {
                        Text = "Second"
                    })
                })
            })
        end

        local v1 = forwardRef(function(props, forwardedRef)
            return createElement(
                FunctionComponent,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)
        local ref = createRef()
        local element = createElement(v1, {
            [Ref] = ref,
            setRefOnDiv = true
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "switch refs")

        expect(ref.current.ClassName).to.equal("Frame")
        reconciler.unmountVirtualTree(virtualTree)

        local element2 = createElement(v1, {
            [Ref] = ref,
            setRefOnDiv = false
        })
        local virtualTree2 = reconciler.mountVirtualTree(element2, nil, "switch refs")

        expect(ref.current.ClassName).to.equal("ScrollingFrame")
        reconciler.unmountVirtualTree(virtualTree2)
    end)
    it("should support rendering nil", function()
        local v2 = forwardRef(function(_, _)
            return nil
        end)
        local ref = createRef()
        local element = createElement(v2, {
            [Ref] = ref
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "nil ref")

        expect(ref.current).to.equal(nil)
        reconciler.unmountVirtualTree(virtualTree)
    end)
    it("should support rendering nil for multiple children", function()
        local v3 = forwardRef(function(_, _)
            return nil
        end)
        local ref = createRef()
        local element = createElement("Frame", nil, {
            NoRef1 = createElement("Frame"),
            WithRef = createElement(v3, {
                [Ref] = ref
            }),
            NoRef2 = createElement("Frame")
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "multiple children nil ref")

        expect(ref.current).to.equal(nil)
        reconciler.unmountVirtualTree(virtualTree)
    end)
    itSKIP("should support defaultProps", function()
        local function FunctionComponent(props)
            local forwardedRef = props.forwardedRef
            local optional = props.optional
            local required = props.required

            return createElement("Frame", {
                [Ref] = forwardedRef
            }, {
                OptionalChild = optional,
                RequiredChild = required
            })
        end

        local v4 = forwardRef(function(props, forwardedRef)
            return createElement(
                FunctionComponent,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)

        v4.defaultProps = {
            optional = createElement("TextLabel")
        }

        local ref = createRef()
        local element = createElement(v4, {
            [Ref] = ref,
            optional = createElement("Frame"),
            required = createElement("ScrollingFrame")
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "with optional")

        expect(ref.current:FindFirstChild("OptionalChild").ClassName).to.equal("Frame")
        expect(ref.current:FindFirstChild("RequiredChild").ClassName).to.equal("ScrollingFrame")
        reconciler.unmountVirtualTree(virtualTree)

        local element2 = createElement(v4, {
            [Ref] = ref,
            required = createElement("ScrollingFrame")
        })
        local virtualTree2 = reconciler.mountVirtualTree(element2, nil, "with default")

        expect(ref.current:FindFirstChild("OptionalChild").ClassName).to.equal("TextLabel")
        expect(ref.current:FindFirstChild("RequiredChild").ClassName).to.equal("ScrollingFrame")
        reconciler.unmountVirtualTree(virtualTree2)
    end)
    it("should error if not provided a callback when type checking is enabled", function()
        GlobalConfig.scoped({
            typeChecks = true
        }, function()
            expect(function()
                forwardRef(nil)
            end).to.throw()
        end)
        GlobalConfig.scoped({
            typeChecks = true
        }, function()
            expect(function()
                forwardRef("foo")
            end).to.throw()
        end)
    end)
    it("should work without a ref to be forwarded", function()
        local function Child()
            return nil
        end

        local function Wrapper(props)
            return createElement(
                Child,
                assign({}, props, {
                    [Ref] = props.forwardedRef
                })
            )
        end

        local element = createElement(
            forwardRef(function(props, forwardedRef)
                return createElement(
                    Wrapper,
                    assign({}, props, {
                        forwardedRef = forwardedRef
                    })
                )
            end),
            {
                value = 123
            }
        )
        local virtualTree = reconciler.mountVirtualTree(element, nil, "nil ref")

        reconciler.unmountVirtualTree(virtualTree)
    end)
    it("should forward a ref for a single child", function()
        local value

        local function Child(props)
            value = props.value

            return createElement("Frame", {
                [Ref] = props[Ref]
            })
        end

        local function Wrapper(props)
            return createElement(
                Child,
                assign({}, props, {
                    [Ref] = props.forwardedRef
                })
            )
        end

        local v5 = forwardRef(function(props, forwardedRef)
            return createElement(
                Wrapper,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)
        local ref = createRef()
        local element = createElement(v5, {
            [Ref] = ref,
            value = 123
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "single child ref")

        expect(value).to.equal(123)
        expect(ref.current.ClassName).to.equal("Frame")
        reconciler.unmountVirtualTree(virtualTree)
    end)
    it("should forward a ref for multiple children", function()
        local function Child(props)
            return createElement("Frame", {
                [Ref] = props[Ref]
            })
        end

        local function Wrapper(props)
            return createElement(
                Child,
                assign({}, props, {
                    [Ref] = props.forwardedRef
                })
            )
        end

        local v6 = forwardRef(function(props, forwardedRef)
            return createElement(
                Wrapper,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)
        local ref = createRef()
        local element = createElement("Frame", nil, {
            NoRef1 = createElement("Frame"),
            WithRef = createElement(v6, {
                [Ref] = ref
            }),
            NoRef2 = createElement("Frame")
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "multi child ref")

        expect(ref.current.ClassName).to.equal("Frame")
        reconciler.unmountVirtualTree(virtualTree)
    end)
    it("should maintain child instance and ref through updates", function()
        local value

        local function Child(props)
            value = props.value

            return createElement("Frame", {
                [Ref] = props[Ref]
            })
        end

        local function Wrapper(props)
            return createElement(
                Child,
                assign({}, props, {
                    [Ref] = props.forwardedRef
                })
            )
        end

        local v7 = forwardRef(function(props, forwardedRef)
            return createElement(
                Wrapper,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)
        local n1 = 0
        local instance

        local function v9(p5)
            n1 += 1
            instance = p5
        end

        local element = createElement(v7, {
            [Ref] = v9,
            value = 123
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "maintains instance")

        expect(value).to.equal(123)
        expect(instance.ClassName).to.equal("Frame")
        expect(n1).to.equal(1)

        local element2 = createElement(v7, {
            [Ref] = v9,
            value = 456
        })
        local v8 = reconciler.updateVirtualTree(virtualTree, element2)

        expect(value).to.equal(456)
        expect(n1).to.equal(1)
        reconciler.unmountVirtualTree(v8)
    end)
    it("should not re-run the render callback on a deep setState", function()
        local v10
        local t1 = {}
        local Inner = Component:extend("Inner")

        function Inner.render(self)
            table.insert(t1, "Inner")
            v10 = self

            return createElement("Frame", {
                [Ref] = self.props.forwardedRef
            })
        end

        local function Middle(props)
            table.insert(t1, "Middle")

            return createElement(Inner, props)
        end

        local v11 = forwardRef(function(props, forwardedRef)
            table.insert(t1, "Forward")

            return createElement(
                Middle,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)

        local function App()
            table.insert(t1, "App")

            return createElement(v11)
        end

        local virtualTree = reconciler.mountVirtualTree(createElement(App), nil, "deep setState")

        expect(#t1).to.equal(4)
        expect(t1[1]).to.equal("App")
        expect(t1[2]).to.equal("Forward")
        expect(t1[3]).to.equal("Middle")
        expect(t1[4]).to.equal("Inner")
        t1 = {}
        v10:setState({})
        expect(#t1).to.equal(1)
        expect(t1[1]).to.equal("Inner")
        reconciler.unmountVirtualTree(virtualTree)
    end)
    it("should not include the ref in the forwarded props", function()
        local props

        local function CaptureProps(props2)
            props = props2

            return createElement("Frame", {
                [Ref] = props2.forwardedRef
            })
        end

        local v12 = forwardRef(function(props, forwardedRef)
            return createElement(
                CaptureProps,
                assign({}, props, {
                    forwardedRef = forwardedRef
                })
            )
        end)
        local ref = createRef()
        local element = createElement(v12, {
            [Ref] = ref
        })
        local virtualTree = reconciler.mountVirtualTree(element, nil, "no ref in props")

        expect(props).to.be.ok()
        expect(props.forwardedRef).to.equal(ref)
        expect(props[Ref]).to.equal(nil)
        reconciler.unmountVirtualTree(virtualTree)
    end)
end
