local MansionRobberyConsts = require(script.Parent.MansionRobberyConsts)
local cutsceneDialogue1Data = {
    {
        IsPlayer = true,
        Text = "Look! The CE- I mean, Mr. Vice President!",
        PauseDuration = 3,
        Events = { "IntroCurve" }
    },
    {
        IsBoss = true,
        Text = "VP: Wha- You think you can defeat me?!",
        PauseDuration = 2,
        TURN_AROUND = true,
        GRAB_CAMERA = true
    },
    {
        IsPlayer = true,
        Text = "We have defeated you! And we're here now to do it again.",
        PauseDuration = 2
    },
    {
        IsPlayer = true,
        Text = "And we'll never stop fighting for Jailbreak. Past, present, or future!",
        PauseDuration = 2.5
    },
    {
        Text = "",
        PauseDuration = 0,
        NOW_END = true
    }
}

for _, value in cutsceneDialogue1Data do
    value.Duration = value.PauseDuration + utf8.len(value.Text) / MansionRobberyConsts.CHAR_PER_SECOND
end

return cutsceneDialogue1Data
