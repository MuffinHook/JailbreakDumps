return {
    Name = "dog",
    Description = "Spawns a dog",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "players",
            Name = "Player",
            Description = "List of players to give dogs to"
        },
        {
            Type = "dogbreed",
            Name = "Breed",
            Description = "Dog breed to spawn",
            Optional = true
        }
    }
}
