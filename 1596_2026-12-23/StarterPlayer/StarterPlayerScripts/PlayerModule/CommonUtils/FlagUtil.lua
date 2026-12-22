return {
    getUserFlag = function(p1)
        local ok, result = pcall(function()
            return UserSettings():IsUserFeatureEnabled(p1)
        end)

        return ok and result
    end
}
