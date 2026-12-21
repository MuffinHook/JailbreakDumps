local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI = require(ReplicatedStorage.Module.UI)
local RxInstanceUtils = require(ReplicatedStorage.Std.RxInstanceUtils)
local CircleAction = UI.CircleAction
local CartBinder = require(script.Parent.CartBinder)
local CartConsts = require(script.Parent.CartConsts)
local CartSystem = {}

function CartSystem.init()
    CartBinder:GetClassAddedSignal():Connect(function(cart)
        local _obj = cart._obj

        RxInstanceUtils.yieldForProperty(_obj, "PrimaryPart")

        local function action(_, p2)
            if p2 then
                _obj:FindFirstChild(CartConsts.ATTEMPT_SIT_REMOTE_NAME):FireServer()

                return true
            end
        end

        local function preUpdateFun(p3)
            p3.Enabled = cart:GetOccupant() == nil
        end

        local PrimaryPart = _obj.PrimaryPart
        local t1 = {
            Name = "Sit",
            Timed = false,
            Dist = 16,
            PreUpdatePeriod = 0.5,
            Part = PrimaryPart,
            ValidRoot = _obj,
            PreUpdateFun = preUpdateFun,
            Callback = action
        }

        CircleAction.Add(t1, PrimaryPart)
        cart._maid:GiveTask(function()
            CircleAction.Remove(PrimaryPart)
        end)
    end)
    CartBinder:Start()
end

function CartSystem.getCartForCharacter(character)
    assert(character:IsDescendantOf(workspace))

    for _, value in ipairs(CartBinder:GetAll()) do
        if value:GetOccupant() == character then
            return value
        end
    end
end

return CartSystem
