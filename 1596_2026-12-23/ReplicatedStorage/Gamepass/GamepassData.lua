local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.App.RunConsts)
require(ReplicatedStorage.App.RunUtils)

return {
    {
        Title = "PremiumGarage",
        DisplayName = "Pro Garage",
        Text = "Tired of going to the garage? Customize and spawn vehicles ANYWHERE with this Premium Garage gamepass!",
        PassId = 2725211,
        GiftProductId = 3482276416
    },
    {
        Title = "DuffelBag",
        DisplayName = "Duffel Bag",
        Text = "Buy this to be able to carry more cash during robberies!",
        PassId = 2219040,
        GiftProductId = 3482273423
    },
    {
        Title = "SWAT",
        DisplayName = "SWAT Team",
        Text = "Buy this to unlock the riot wall and SWAT van.\nMachine gun, riot shield (25% MORE health), clothing, 20% larger paycheck, and more!",
        PassId = 2070427,
        GiftProductId = 3482274242
    },
    {
        Title = "Stereo",
        DisplayName = "Car Stereo",
        Text = "Buy this to play the radio on foot, add your own songs to a custom playlist, and unlock Heist Radio!",
        PassId = 2218187,
        GiftProductId = 3482275097
    },
    {
        Title = "BOSS",
        DisplayName = "Crime Boss",
        Text = "Buy this to unlock the Wraith super sedan, with minigun on top,\nand notifications when robberies open up! Plus more clothing options.",
        PassId = 4974038,
        GiftProductId = 3482277130
    },
    {
        Title = "VIP",
        DisplayName = "VIP",
        Text = "Unique chat color, 20% more cash, chrome color, daily rocket fuel + cash, & more!",
        PassId = 2296901,
        GiftProductId = 3482276114
    },
    {
        Title = "Stash",
        Text = "Buy this to unlock two extra drawers under your bed to hide items!",
        PassId = 2068240
    },
    {
        Title = "TradingVIP",
        DisplayName = "VIP Trading",
        Text = "Buy this to get an instant-teleport button to go to the Trade World, rainbow trading tags, trade server hopping,\n\t\tgold chat color, longer lasting trade requests, and a unique trade request bar so people know you're serious!",
        PassId = 56149618,
        GiftProductId = 3482275722
    },
    {
        Title = "Walmart",
        Text = "Buy this to get the Blue Portal Rims, 1 year of daily Rocket Fuel, and $30,000 Cash!",
        PassId = 1142100573,
        HideFromUI = true
    }
}
