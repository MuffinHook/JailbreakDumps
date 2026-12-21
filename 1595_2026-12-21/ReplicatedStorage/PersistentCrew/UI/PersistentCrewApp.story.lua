local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)
require(ReplicatedStorage.PersistentCrewBattle.PersistentCrewBattleConsts)

return function(parent)
    local App = Roact.Component:extend("App")
    local PersistentCrewApp = require(script.Parent.PersistentCrewApp)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)

    persistentCrewStore:dispatch({
        type = "setGroupVisible",
        value = true
    })
    persistentCrewStore:dispatch({
        type = "setRobberiesCompleted",
        value = {
            {
                robberyType = 1,
                robberyCompleted = false
            },
            {
                robberyType = 2,
                robberyCompleted = true
            },
            {
                robberyType = 3,
                robberyCompleted = true
            },
            {
                robberyType = 8,
                robberyCompleted = false
            }
        }
    })
    persistentCrewStore:dispatch({
        type = "setClanName",
        clanId = "aaa",
        value = "Baboyz"
    })
    persistentCrewStore:dispatch({
        type = "setClanName",
        clanId = "bbb",
        value = "Goonz"
    })
    persistentCrewStore:dispatch({
        type = "setViewingClanInfo",
        value = {
            ClanId = "aaa",
            ClanName = "Baboyz",
            DisplayRating = 1500,
            BattlesPlayed = 100,
            BattlesWon = 50,
            AdminIdMap = {}
        }
    })
    persistentCrewStore:dispatch({
        type = "setAttackingClanId",
        value = "bbb"
    })
    persistentCrewStore:dispatch({
        type = "setBattleResponseData",
        value = {
            BattleUniqueId = "123",
            NumPlayersPerTeam = 4,
            OurClanInfo = {
                ClanId = "aaa",
                ClanName = "Baboyz",
                FlagColorStr = "#00FF00",
                OwnerUserId = 1,
                RatingData = {
                    LastBattle = 0,
                    Rating = 1500,
                    RatingDeviation = 10,
                    Sigma = 1
                }
            },
            TheirClanInfo = {
                ClanId = "bbb",
                ClanName = "GoodGoonz",
                FlagColorStr = "#FF0000",
                OwnerUserId = 1,
                RatingData = {
                    LastBattle = 0,
                    Rating = 1500,
                    RatingDeviation = 10,
                    Sigma = 1
                }
            },
            OurClanAccepted = {
                {
                    UserId = 2025110,
                    IsAdmin = true
                },
                {
                    UserId = 2837719,
                    IsAdmin = false
                },
                {
                    UserId = 2829005475,
                    IsAdmin = false
                },
                {
                    UserId = 820499,
                    IsAdmin = true
                }
            },
            TheirClanAccepted = {
                {
                    UserId = 147296825,
                    IsAdmin = true
                },
                {
                    UserId = 1721673063,
                    IsAdmin = true
                }
            }
        }
    })

    function App.init(self)
        self.attemptLeave = function()
            persistentCrewStore:dispatch({
                type = "setViewingClanInfo",
                value = nil
            })
        end
        self.attemptCreate = function(_)
            persistentCrewStore:dispatch({
                type = "setViewingClanInfo",
                value = {
                    ClanName = "Baboyz",
                    DisplayRating = 1500,
                    BattlesPlayed = 100,
                    BattlesWon = 50
                }
            })
            persistentCrewStore:dispatch({
                type = "setMembers",
                value = {
                    {
                        displayName = "badcc",
                        isAdmin = true,
                        userId = 2025110
                    },
                    {
                        displayName = "CritStyx",
                        userId = 12345,
                        showAdmin = true
                    },
                    {
                        displayName = "asimo3089",
                        showUnAdmin = true,
                        isAdmin = true,
                        userId = 5678
                    },
                    {
                        displayName = "asimo3089",
                        showKick = true,
                        userId = 692671
                    },
                    {
                        displayName = "asimo3089"
                    },
                    {
                        displayName = "asimo3089"
                    },
                    {
                        displayName = "asimo3089"
                    },
                    {
                        displayName = "badcc"
                    },
                    {
                        displayName = "CritStyx"
                    },
                    {
                        displayName = "asimo3089"
                    }
                }
            })
            persistentCrewStore:dispatch({
                type = "setJoinRequests",
                value = {
                    {
                        displayName = "badcc",
                        showRequestAccept = true,
                        showRequestDeny = true
                    },
                    {
                        displayName = "CritStyx",
                        showRequestAccept = true,
                        showRequestDeny = true
                    },
                    {
                        displayName = "asimo3089",
                        showRequestAccept = true,
                        showRequestDeny = true
                    }
                }
            })
        end
        self.attemptJoinUserId = function(p3)
            print("player wants to request to join", p3)
        end
        self.attemptBattleUserId = function(p4)
            print("player wants to battle", p4, "crew")
        end
        self.attemptKick = function(p5)
            print("player wants to kick", p5)
        end
        self.attemptAdmin = function(p6)
            print("player wants to admin", p6)
        end
        self.attemptUnAdmin = function(p7)
            print("player wants to UNadmin", p7)
        end
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement(PersistentCrewApp, {
                numMembersOnline = 11,
                attemptLeave = self.attemptLeave,
                attemptCreate = self.attemptCreate,
                attemptJoinUserId = self.attemptJoinUserId,
                attemptBattleUserId = self.attemptBattleUserId,
                attemptKick = self.attemptKick,
                attemptAdmin = self.attemptAdmin,
                attemptUnAdmin = self.attemptUnAdmin,
                attemptReportCrew = function(p9, p10, p11)
                    print("player wants to report", p9, p10, p11)
                end
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
