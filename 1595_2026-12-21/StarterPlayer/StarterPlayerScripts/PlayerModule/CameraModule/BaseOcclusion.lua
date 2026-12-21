local BaseOcclusion = {}

BaseOcclusion.__index = BaseOcclusion
setmetatable(BaseOcclusion, {
    __call = function(_, ...)
        return BaseOcclusion.new(...)
    end
})

function BaseOcclusion.new()
    return (setmetatable({}, BaseOcclusion))
end

function BaseOcclusion.CharacterAdded(_: table, _, _)
end

function BaseOcclusion.CharacterRemoving(_: table, _, _)
end

function BaseOcclusion.OnCameraSubjectChanged(_, _)
end

function BaseOcclusion.GetOcclusionMode(_)
    warn("BaseOcclusion GetOcclusionMode must be overridden by derived classes")

    return nil
end

function BaseOcclusion.Enable(_: table, _: boolean)
    warn("BaseOcclusion Enable must be overridden by derived classes")
end

function BaseOcclusion.Update(_: table, _: number, p15: CFrame, p16: CFrame)
    warn("BaseOcclusion Update must be overridden by derived classes")

    return p15, p16
end

return BaseOcclusion
