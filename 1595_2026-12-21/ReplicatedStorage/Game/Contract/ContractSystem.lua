local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage.Std.Signal)
local BinderUtils = require(ReplicatedStorage.Std.Binder.BinderUtils)
local ContractBinder = require(script.Parent.ContractBinder)
local ContractConsts = require(script.Parent.ContractConsts)
local ContractSystem = {}

function ContractSystem.init()
    ContractBinder:GetClassAddedSignal():Connect(function(contract)
        if contract:GetPlayer() == Players.LocalPlayer then
            contract._maid:GiveTask(contract:GetOnStateChangedSignal():Connect(function(p1, p2)
                if (p1 == ContractConsts.enumState.ACTIVE or p2 == ContractConsts.enumState.ACTIVE)
                    and ContractSystem._onAnyContractActiveTransition then
                    ContractSystem._onAnyContractActiveTransition:Fire(contract)
                end
            end))
        end
    end)
    ContractBinder:GetClassRemovingSignal():Connect(function(contract)
        if contract:GetPlayer() == Players.LocalPlayer
            and contract:GetStateId() == ContractConsts.enumState.ACTIVE
            and ContractSystem._onAnyContractActiveTransition then
            ContractSystem._onAnyContractActiveTransition:Fire()
        end
    end)
    ContractBinder:Start()
end

function ContractSystem.getPlayerContractDataFolder(player)
    assert(player ~= nil)

    return (ReplicatedStorage:FindFirstChild(ContractConsts.CONTRACT_DATA_FOLDER_NAME):FindFirstChild(player.UserId))
end

function ContractSystem.getAnyContractActiveTransitionSignal()
    if not ContractSystem._onAnyContractActiveTransition then
        ContractSystem._onAnyContractActiveTransition = Signal.new()
    end

    return ContractSystem._onAnyContractActiveTransition
end

function ContractSystem.getActiveContract(p3)
    local contracts = ContractSystem.getContracts()

    for _, contract in ipairs(contracts) do
        if contract:GetStateId() == ContractConsts.enumState.ACTIVE and contract:GetTeamId() == p3 then
            return contract
        end
    end
end

function ContractSystem.getContracts()
    return BinderUtils.getChildren(ContractBinder, ContractSystem.getPlayerContractDataFolder(Players.LocalPlayer))
end

return ContractSystem
