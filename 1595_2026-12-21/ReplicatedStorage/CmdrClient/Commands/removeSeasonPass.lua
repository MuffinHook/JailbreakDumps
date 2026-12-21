return {
    Name = "removeSeasonPass",
    Description = "Removes season pass from player with given PlayerName (not display name)",
    Group = "DefaultAdmin",
    Args = {
        {
            Type = "string",
            Name = "PlayerName",
            Description = "The PlayerName (not display name) to remove the season pass from."
        }
    }
}
