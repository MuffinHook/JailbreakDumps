local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ClanConsts = require(ReplicatedStorage.Clan.ClanConsts)
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local CrewLeaderboard = require(script.Parent.CrewLeaderboard)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)
    local PersistentCrewBattleConsts = require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)

    function App.init(self)
        self.aspectRatio = 1.5
        self.leaderboardInfo = {
            {
                ownerUserId = 2837719,
                clanName = "Good Gang",
                ownerName = "Xikk",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2837719,
                clanName = "Nice",
                ownerName = "Asimo",
                clanRating = tostring(2200),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2025110,
                clanName = "Faze",
                ownerName = "Badcc",
                clanRating = tostring(2100),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 1,
                clanName = "Baboyz",
                ownerName = "CritStyx",
                clanRating = tostring(1600),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            },
            {
                ownerUserId = 2,
                clanName = "CeilingFanCrew",
                ownerName = "CritStyx",
                clanRating = tostring(1500),
                clanFlagColor = ClanConsts.CLAN_COLORS[math.random(1, #ClanConsts.CLAN_COLORS)].color
            }
        }
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement("Frame", {
                Size = UDim2.fromScale(1, 1)
            }, {
                x = Roact.createElement(CrewLeaderboard, {
                    leaderboardInfo = self.leaderboardInfo,
                    aspectRatio = self.aspectRatio,
                    displayType = PersistentCrewBattleConsts.LEADERBOARD_DISPLAY_TYPE_ENUM.CrewsInServer,
                    attemptViewClanId = function()
                        print("attempting join")
                    end
                }),
                Aspect = Roact.createElement("UIAspectRatioConstraint", {
                    AspectRatio = self.aspectRatio
                })
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
