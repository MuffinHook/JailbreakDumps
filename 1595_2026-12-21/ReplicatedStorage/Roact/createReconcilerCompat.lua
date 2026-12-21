local Logging = require(script.Parent.Logging)

local function createReconcilerCompat(p1)
    local reconcilerCompat = {}

    function reconcilerCompat.reify(...)
        Logging.warnOnce("Roact.reify has been renamed to Roact.mount and will be removed in a future release.\nCheck the call to Roact.reify at:\n")

        return p1.mountVirtualTree(...)
    end

    function reconcilerCompat.teardown(...)
        Logging.warnOnce("Roact.teardown has been renamed to Roact.unmount and will be removed in a future release.\nCheck the call to Roact.teardown at:\n")

        return p1.unmountVirtualTree(...)
    end

    function reconcilerCompat.reconcile(...)
        Logging.warnOnce("Roact.reconcile has been renamed to Roact.update and will be removed in a future release.\nCheck the call to Roact.reconcile at:\n")

        return p1.updateVirtualTree(...)
    end

    return reconcilerCompat
end

return createReconcilerCompat
