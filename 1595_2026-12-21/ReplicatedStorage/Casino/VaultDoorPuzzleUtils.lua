local Players = game:GetService("Players")
local VaultDoorPuzzleUtils = {}

function VaultDoorPuzzleUtils.getHacker(vaultDoorPuzzle)
    local VaultHackerId = vaultDoorPuzzle:GetAttribute("VaultHackerId")

    if VaultHackerId then
        return (Players:GetPlayerByUserId(VaultHackerId))
    end

    return nil
end

function VaultDoorPuzzleUtils.setHacker(vaultDoorPuzzle, player)
    local UserId = if player then player.UserId else nil

    vaultDoorPuzzle:SetAttribute("VaultHackerId", UserId)
end

function VaultDoorPuzzleUtils.getHackerChangedSignal(vaultDoorPuzzle)
    return vaultDoorPuzzle:GetAttributeChangedSignal("VaultHackerId")
end

function VaultDoorPuzzleUtils.getDirection(vaultDoorPuzzle)
    return vaultDoorPuzzle:GetAttribute("VaultDirection")
end

function VaultDoorPuzzleUtils.setDirection(vaultDoorPuzzle, vaultDirection)
    vaultDoorPuzzle:SetAttribute("VaultDirection", vaultDirection)
end

function VaultDoorPuzzleUtils.getDirectionChangedSignal(vaultDoorPuzzle)
    return vaultDoorPuzzle:GetAttributeChangedSignal("VaultDirection")
end

function VaultDoorPuzzleUtils.getDisabled(vaultDoorPuzzle)
    return vaultDoorPuzzle:GetAttribute("VaultDisabled")
end

function VaultDoorPuzzleUtils.setDisabled(vaultDoorPuzzle, vaultDisabled)
    vaultDoorPuzzle:SetAttribute("VaultDisabled", vaultDisabled)
end

return VaultDoorPuzzleUtils
