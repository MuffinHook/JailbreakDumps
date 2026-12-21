local ReplicatedStorage = game:GetService("ReplicatedStorage")

return require(ReplicatedStorage.Rodux).createReducer({}, {
    minimapSetSpawns = function(_, action)
        local spawn_2s = {}

        for _, spawn in action.spawns do
            assert(spawn.name, "missing name")

            if not spawn.title then
                spawn.title = spawn.name
            end

            table.insert(spawn_2s, spawn)
        end

        return spawn_2s
    end
})
