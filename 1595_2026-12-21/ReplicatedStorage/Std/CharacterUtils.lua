local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Maid = require(script.Parent.Maid)
local PlayerUtils = require(script.Parent.PlayerUtils)
local CharacterUtils = {}

function CharacterUtils.getHumanoid(character)
    if not character then
        return nil
    end

    return character:FindFirstChild("Humanoid")
end

function CharacterUtils.getRootPart(model)
    return if model then model.PrimaryPart else nil
end

function CharacterUtils.setEnabled(character, enabled: boolean)
    if not character then
        return
    end

    local Humanoid = character:FindFirstChild("Humanoid")

    if not Humanoid then
        return
    end

    for _, enumItem in ipairs(Enum.HumanoidStateType:GetEnumItems()) do
        if enumItem ~= Enum.HumanoidStateType.Dead
            and enumItem ~= Enum.HumanoidStateType.None
            and enumItem ~= Enum.HumanoidStateType.Jumping then
            Humanoid:SetStateEnabled(enumItem, enabled)
        end
    end

    Humanoid:ChangeState(Enum.HumanoidStateType.PlatformStanding)
end

function CharacterUtils.setMassless(instance, massless: boolean)
    for _, descendant in ipairs(instance:GetDescendants()) do
        if descendant:IsA("BasePart") then
            local oldMassless = descendant:FindFirstChild("oldMassless")

            if massless then
                if not oldMassless and descendant.Massless then
                    local BoolValue = Instance.new("BoolValue")

                    BoolValue.Name = "oldMassless"
                    BoolValue.Parent = descendant
                    BoolValue.Value = descendant.Massless
                end

                descendant.Massless = true
            elseif oldMassless then
                descendant.Massless = oldMassless.Value
                oldMassless:Destroy()
            else
                descendant.Massless = false
            end
        end
    end
end

function CharacterUtils._setValue(parent, p1, scale)
    local n1 = 0

    repeat
        n1 += 1
    until not parent:FindFirstChild(("_stack_value_%d"):format(n1))

    local NumberValue = Instance.new("NumberValue")

    NumberValue.Name = ("_stack_value_%d"):format(n1)
    NumberValue.Value = parent[p1]
    NumberValue.Parent = parent
    parent[p1] = scale
end

function CharacterUtils._popValue(instance, p2)
    local n2 = 0

    repeat
        n2 += 1
    until not instance:FindFirstChild(("_stack_value_%d"):format(n2))

    n2 -= 1

    if n2 <= 0 then
        return
    end

    local child = instance:FindFirstChild(("_stack_value_%d"):format(n2))

    assert(child ~= nil)
    instance[p2] = child.Value
    child:Destroy()
end

function CharacterUtils.setInvisible(model, invisible)
    if not model then
        return
    end

    for _, descendant in model:GetDescendants() do
        if descendant:IsA("BasePart") and descendant ~= model.PrimaryPart and (not invisible or invisible(descendant)) then
            CharacterUtils._setValue(descendant, "Transparency", 1)
        end
    end

    local Head = model:FindFirstChild("Head")

    if Head then
        local Decal = Head:FindFirstChildOfClass("Decal")

        if Decal then
            CharacterUtils._setValue(Decal, "Transparency", 1)
        end
    end
end

function CharacterUtils.popInvisible(model, p3)
    if not model then
        return
    end

    for _, descendant in model:GetDescendants() do
        if descendant:IsA("BasePart") and descendant ~= model.PrimaryPart and (not p3 or p3(descendant)) then
            CharacterUtils._popValue(descendant, "Transparency")
        end
    end

    local Head = model:FindFirstChild("Head")

    if Head then
        local Decal = Head:FindFirstChildOfClass("Decal")

        if Decal then
            CharacterUtils._popValue(Decal, "Transparency")
        end
    end
end

function CharacterUtils.setScale(character, scale)
    local Humanoid = character:FindFirstChild("Humanoid")
    local HeadScale = Humanoid:FindFirstChild("HeadScale")

    CharacterUtils._setValue(HeadScale, "Value", scale)

    local BodyDepthScale = Humanoid:FindFirstChild("BodyDepthScale")

    CharacterUtils._setValue(BodyDepthScale, "Value", scale)

    local BodyWidthScale = Humanoid:FindFirstChild("BodyWidthScale")

    CharacterUtils._setValue(BodyWidthScale, "Value", scale)

    local BodyHeightScale = Humanoid:FindFirstChild("BodyHeightScale")

    CharacterUtils._setValue(BodyHeightScale, "Value", scale)
end

function CharacterUtils.popScale(character)
    local Humanoid = character:FindFirstChild("Humanoid")
    local HeadScale = Humanoid:FindFirstChild("HeadScale")

    CharacterUtils._popValue(HeadScale, "Value")

    local BodyDepthScale = Humanoid:FindFirstChild("BodyDepthScale")

    CharacterUtils._popValue(BodyDepthScale, "Value")

    local BodyWidthScale = Humanoid:FindFirstChild("BodyWidthScale")

    CharacterUtils._popValue(BodyWidthScale, "Value")

    local BodyHeightScale = Humanoid:FindFirstChild("BodyHeightScale")

    CharacterUtils._popValue(BodyHeightScale, "Value")
end

function CharacterUtils.getAncestorPartHumanoid(current)
    if not current or not current.Parent then
        return
    end

    assert(current)
    current = current.Parent

    repeat
        local Humanoid = current:FindFirstChild("Humanoid")

        if Humanoid then
            return Humanoid
        end

        current = current.Parent
    until not current or current == workspace
end

function CharacterUtils.getRootAttachment(parent)
    assert(parent)

    local RootAttachment = parent:FindFirstChild("RootAttachment")

    if not RootAttachment then
        RootAttachment = Instance.new("Attachment")
        RootAttachment.Name = "RootAttachment"
        RootAttachment.Parent = parent
    end

    RootAttachment.CFrame = CFrame.new()

    return RootAttachment
end

local function _observeOnPlayerAdded(player, maid, p4: (...any) -> ...any)
    local function onCharacterAdded(character)
        local maid2 = Maid.new()

        maid._characterMaid = maid2
        assert((character:WaitForChild("Humanoid", 1)))

        if not Players:GetPlayerFromCharacter(character) then
            return
        end

        maid2:GiveTask(character.Destroying:Connect(function()
            task.defer(maid2.DoCleaning, maid2)
        end))
        task.spawn(p4, character, maid2, maid)
    end

    if player.Character then
        task.spawn(onCharacterAdded, player.Character)
    end

    local function onCharacterRemoving(_)
        maid._characterMaid = nil
    end

    maid:GiveTask(player.CharacterAdded:Connect(onCharacterAdded))
    maid:GiveTask(player.CharacterRemoving:Connect(onCharacterRemoving))
end

function CharacterUtils.observeCharacterAdded(p6: (...any) -> ...any)
    local maid = Maid.new()

    maid:GiveTask(PlayerUtils.observePlayerAdded(function(player, maid)
        _observeOnPlayerAdded(player, maid, p6)
    end))

    return maid
end

function CharacterUtils.observeLocalCharacterAdded(p7: (...any) -> ...any)
    assert(RunService:IsClient(), "observeLocalCharacterAdded must be called on the client")

    local maid = Maid.new()

    _observeOnPlayerAdded(Players.LocalPlayer, maid, p7)

    return maid
end

return CharacterUtils
