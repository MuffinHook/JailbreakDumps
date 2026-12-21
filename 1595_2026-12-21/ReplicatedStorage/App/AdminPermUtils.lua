local RunConsts = require(script.Parent.RunConsts)
local RunUtils = require(script.Parent.RunUtils)
local AdminPermUtils = {}

function AdminPermUtils.isBadimo(player)
    local UserId = player.UserId

    return UserId == 2025110 or UserId == 2837719 or UserId == 606723718
end

function AdminPermUtils.hasPerms(player)
    if not player then
        warn("Player missing from admin perm function.")
    end

    if RunUtils.isStudio() or player and AdminPermUtils.isBadimo(player) or RunUtils.getEnv() == RunConsts.QA_NAME then
        return true
    end

    return false
end

return AdminPermUtils
