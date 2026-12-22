local NoopRenderer = {}

function NoopRenderer.isHostObject(object)
    return object == nil
end

function NoopRenderer.mountHostNode(_, _)
end

function NoopRenderer.unmountHostNode(_, _)
end

function NoopRenderer.updateHostNode(_, p6, _)
    return p6
end

return NoopRenderer
