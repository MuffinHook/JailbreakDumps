local CircleActionUtils = {}

function CircleActionUtils.setDist(model, circleActionDist)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))
    model:SetAttribute("CircleActionDist", circleActionDist)
end

function CircleActionUtils.setDuration(model, circleActionDuration)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))
    model:SetAttribute("CircleActionDuration", circleActionDuration)
end

function CircleActionUtils.setText(model, circleActionText)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))
    model:SetAttribute("CircleActionText", circleActionText)
end

function CircleActionUtils.setDisabled(model, circleActionDisabled)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))
    model:SetAttribute("CircleActionDisabled", circleActionDisabled)
end

function CircleActionUtils.getDisabled(model)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))

    return model:GetAttribute("CircleActionDisabled") == true
end

function CircleActionUtils.getTagPart(model)
    assert(model:IsA("Model") or model:IsA("BasePart"))
    assert(model:HasTag("CircleAction"))

    if model:IsA("Model") then
        return model.PrimaryPart
    end

    assert(model:IsA("BasePart"))

    return model
end

return CircleActionUtils
