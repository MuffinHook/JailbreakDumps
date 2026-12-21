return function()
    local createElement = require(script.Parent.createElement)
    local createReconciler = require(script.Parent.createReconciler)
    local Logging = require(script.Parent.Logging)
    local NoopRenderer = require(script.Parent.NoopRenderer)
    local createReconcilerCompat = require(script.Parent.createReconcilerCompat)
    local reconciler = createReconciler(NoopRenderer)
    local reconcilerCompat = createReconcilerCompat(reconciler)

    it("reify should only warn once per call site", function()
        local v1 = Logging.capture(function()
            local v3 = reconcilerCompat.reify(createElement("StringValue"))

            reconciler.unmountVirtualTree(v3)

            local v4 = reconcilerCompat.reify(createElement("StringValue"))

            reconciler.unmountVirtualTree(v4)
        end)

        expect(#v1.warnings).to.equal(1)
        expect(v1.warnings[1]:find("reify")).to.be.ok()

        local v2 = Logging.capture(function()
            local v5 = reconcilerCompat.reify(createElement("StringValue"))

            reconciler.unmountVirtualTree(v5)
        end)

        expect(#v2.warnings).to.equal(1)
        expect(v2.warnings[1]:find("reify")).to.be.ok()
    end)
    it("teardown should only warn once per call site", function()
        local v6 = Logging.capture(function()
            local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

            reconcilerCompat.teardown(virtualTree)

            local virtualTree2 = reconciler.mountVirtualTree(createElement("StringValue"))

            reconcilerCompat.teardown(virtualTree2)
        end)

        expect(#v6.warnings).to.equal(1)
        expect(v6.warnings[1]:find("teardown")).to.be.ok()

        local v7 = Logging.capture(function()
            local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

            reconcilerCompat.teardown(virtualTree)
        end)

        expect(#v7.warnings).to.equal(1)
        expect(v7.warnings[1]:find("teardown")).to.be.ok()
    end)
    it("update should only warn once per call site", function()
        local v8 = Logging.capture(function()
            for _ = 1, 2 do
                local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

                reconcilerCompat.reconcile(virtualTree, createElement("StringValue"))
                reconciler.unmountVirtualTree(virtualTree)
            end
        end)

        expect(#v8.warnings).to.equal(1)
        expect(v8.warnings[1]:find("reconcile")).to.be.ok()

        local v9 = Logging.capture(function()
            local virtualTree = reconciler.mountVirtualTree(createElement("StringValue"))

            reconcilerCompat.reconcile(virtualTree, createElement("StringValue"))
            reconciler.unmountVirtualTree(virtualTree)
        end)

        expect(#v9.warnings).to.equal(1)
        expect(v9.warnings[1]:find("reconcile")).to.be.ok()
    end)
end
