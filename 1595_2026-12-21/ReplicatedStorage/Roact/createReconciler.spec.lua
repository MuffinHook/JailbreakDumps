return function()
    local assign = require(script.Parent.assign)
    local createElement = require(script.Parent.createElement)
    local createFragment = require(script.Parent.createFragment)
    local createSpy = require(script.Parent.createSpy)
    local NoopRenderer = require(script.Parent.NoopRenderer)
    local Type = require(script.Parent.Type)
    local ElementKind = require(script.Parent.ElementKind)
    local createReconciler = require(script.Parent.createReconciler)
    local reconciler = createReconciler(NoopRenderer)

    describe("tree operations", function()
        it("should mount and unmount", function()
            local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

            expect(virtualTree).to.be.ok()
            reconciler.unmountVirtualTree(virtualTree)
        end)
        it("should mount, update, and unmount", function()
            local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

            expect(virtualTree).to.be.ok()
            reconciler.updateVirtualTree(virtualTree, createElement("StringValue"))
            reconciler.unmountVirtualTree(virtualTree)
        end)
    end)
    describe("booleans", function()
        it("should mount booleans as nil", function()
            local test = reconciler.mountVirtualNode(false, nil, "test")

            expect(test).to.equal(nil)
        end)
        it("should unmount nodes if they are updated to a boolean value", function()
            local test = reconciler.mountVirtualNode(createElement("StringValue"), nil, "test")

            expect(test).to.be.ok()

            local v1 = reconciler.updateVirtualNode(test, true)

            expect(v1).to.equal(nil)
        end)
    end)
    describe("invalid elements", function()
        it("should throw errors when attempting to mount invalid elements", function()
            local function v2()
                return "Hello"
            end

            local function v3()
                return 1
            end

            local function v4()
                return function()
                end
            end

            local function v5()
                return {}
            end

            expect(function()
                reconciler.mountVirtualNode(createElement(v2), nil, "Some Key")
            end).to.throw()
            expect(function()
                reconciler.mountVirtualNode(createElement(v3), nil, "Some Key")
            end).to.throw()
            expect(function()
                reconciler.mountVirtualNode(createElement(v4), nil, "Some Key")
            end).to.throw()
            expect(function()
                reconciler.mountVirtualNode(createElement(v5), nil, "Some Key")
            end).to.throw()
        end)
    end)
    describe("Host components", function()
        it("should invoke the renderer to mount host nodes", function()
            local spy = createSpy(NoopRenderer.mountHostNode)
            local reconciler = createReconciler((assign({}, NoopRenderer, {
                mountHostNode = spy.value
            })))
            local StringValue = createElement("StringValue")
            local virtualNode = reconciler.mountVirtualNode(StringValue, nil, "Some Key")

            expect(Type.of(virtualNode)).to.equal(Type.VirtualNode)
            expect(spy.callCount).to.equal(1)

            local node = spy:captureValues("reconciler", "node")

            expect(node.reconciler).to.equal(reconciler)
            expect(node.node).to.equal(virtualNode)
        end)
        it("should invoke the renderer to update host nodes", function()
            local spy = createSpy(NoopRenderer.updateHostNode)
            local reconciler = createReconciler((assign({}, NoopRenderer, {
                mountHostNode = NoopRenderer.mountHostNode,
                updateHostNode = spy.value
            })))
            local StringValue = createElement("StringValue")
            local Key = reconciler.mountVirtualNode(StringValue, nil, "Key")

            expect(Type.of(Key)).to.equal(Type.VirtualNode)

            local StringValue2 = createElement("StringValue")
            local v6 = reconciler.updateVirtualNode(Key, StringValue2)

            expect(v6).to.equal(Key)
            expect(spy.callCount).to.equal(1)

            local newElement = spy:captureValues("reconciler", "node", "newElement")

            expect(newElement.reconciler).to.equal(reconciler)
            expect(newElement.node).to.equal(Key)
            expect(newElement.newElement).to.equal(StringValue2)
        end)
        it("should invoke the renderer to unmount host nodes", function()
            local spy = createSpy(NoopRenderer.unmountHostNode)
            local reconciler = createReconciler((assign({}, NoopRenderer, {
                mountHostNode = NoopRenderer.mountHostNode,
                unmountHostNode = spy.value
            })))
            local StringValue = createElement("StringValue")
            local Key = reconciler.mountVirtualNode(StringValue, nil, "Key")

            expect(Type.of(Key)).to.equal(Type.VirtualNode)
            reconciler.unmountVirtualNode(Key)
            expect(spy.callCount).to.equal(1)

            local node = spy:captureValues("reconciler", "node")

            expect(node.reconciler).to.equal(reconciler)
            expect(node.node).to.equal(Key)
        end)
    end)
    describe("Function components", function()
        it("should mount and unmount function components", function()
            local spy = createSpy(function(_)
                return nil
            end)
            local element = createElement(spy.value, {
                someValue = 5
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "A Key")

            expect(Type.of(virtualNode)).to.equal(Type.VirtualNode)
            expect(spy.callCount).to.equal(1)

            local props = spy:captureValues("props")

            expect(props.props).to.be.a("table")
            expect(props.props.someValue).to.equal(5)
            reconciler.unmountVirtualNode(virtualNode)
            expect(spy.callCount).to.equal(1)
        end)
        it("should mount single children of function components", function()
            local spy = createSpy(function(_)
                return nil
            end)
            local spy2 = createSpy(function(props)
                return createElement(spy.value, {
                    value = props.value + 1
                })
            end)
            local element = createElement(spy2.value, {
                value = 13
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "A Key")

            expect(Type.of(virtualNode)).to.equal(Type.VirtualNode)
            expect(spy2.callCount).to.equal(1)
            expect(spy.callCount).to.equal(1)

            local props = spy2:captureValues("props")
            local props2 = spy:captureValues("props")

            expect(props.props).to.be.a("table")
            expect(props.props.value).to.equal(13)
            expect(props2.props).to.be.a("table")
            expect(props2.props.value).to.equal(14)
            reconciler.unmountVirtualNode(virtualNode)
            expect(spy2.callCount).to.equal(1)
            expect(spy.callCount).to.equal(1)
        end)
        it("should mount fragments returned by function components", function()
            local spy = createSpy(function(_)
                return nil
            end)
            local spy2 = createSpy(function(_)
                return nil
            end)
            local spy3 = createSpy(function(props)
                return createFragment({
                    A = createElement(spy.value, {
                        value = props.value + 1
                    }),
                    B = createElement(spy2.value, {
                        value = props.value + 5
                    })
                })
            end)
            local element = createElement(spy3.value, {
                value = 17
            })
            local virtualNode = reconciler.mountVirtualNode(element, nil, "A Key")

            expect(Type.of(virtualNode)).to.equal(Type.VirtualNode)
            expect(spy3.callCount).to.equal(1)
            expect(spy.callCount).to.equal(1)
            expect(spy2.callCount).to.equal(1)

            local props = spy3:captureValues("props")
            local props2 = spy:captureValues("props")
            local props3 = spy2:captureValues("props")

            expect(props.props).to.be.a("table")
            expect(props.props.value).to.equal(17)
            expect(props2.props).to.be.a("table")
            expect(props2.props.value).to.equal(18)
            expect(props3.props).to.be.a("table")
            expect(props3.props.value).to.equal(22)
            reconciler.unmountVirtualNode(virtualNode)
            expect(spy3.callCount).to.equal(1)
            expect(spy.callCount).to.equal(1)
            expect(spy2.callCount).to.equal(1)
        end)
    end)
    describe("Fragments", function()
        it("should mount fragments", function()
            local fragment = createFragment({})
            local test = reconciler.mountVirtualNode(fragment, nil, "test")

            expect(test).to.be.ok()
            expect(ElementKind.of(test.currentElement)).to.equal(ElementKind.Fragment)
        end)
        it("should mount an empty fragment", function()
            local fragment = createFragment({})
            local test = reconciler.mountVirtualNode(fragment, nil, "test")

            expect(test).to.be.ok()

            local v7 = next(test.children)

            expect(v7).to.never.be.ok()
        end)
        it("should mount all fragment's children", function()
            local spy = createSpy(function(_)
                return nil
            end)
            local t1 = {}

            for i = 1, 5 do
                t1["key" .. tostring(i)] = createElement(spy.value, {})
            end

            local fragment = createFragment(t1)
            local test = reconciler.mountVirtualNode(fragment, nil, "test")

            expect(test).to.be.ok()
            expect(spy.callCount).to.equal(5)
        end)
    end)
end
