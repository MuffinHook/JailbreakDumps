local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local RoactRodux = require(ReplicatedStorage.RoactRodux)

return function(parent)
    local App = Roact.Component:extend("App")
    local Info = require(script.Parent.Info)
    local persistentCrewStore = require(ReplicatedStorage.PersistentCrew.persistentCrewStore)

    function App.init(self)
        self.members = {
            {
                id = 2025110,
                userId = 2025110,
                displayName = "badcc",
                isAdmin = true,
                showKick = true,
                showAdmin = true,
                showUnAdmin = true,
                battlesPlayed = 1,
                battlesWon = 1
            }
        }
        self.attemptBattleClanId = function(p2)
            print("player wants to clan", p2)
        end
        self.attemptViewUserIdClan = function(p3)
            print("player wants to view clan of user", p3)
        end
        self.onClickAdmin = function(p4)
            print("wants to admin", p4)
        end
        self.onClickUnAdmin = function(p5)
            print("wants to UNadmin", p5)
        end
        self.onClickKick = function(p6)
            print("wants to kick", p6)
        end
        self.onClickToggleRequests = function(_)
            print("toggle requests")
        end
        self.onClickRenameCrew = function(p8)
            print("wants to rename", p8)
        end
        self.isReadiedUp = false
        self.joinRequests = {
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
    end

    function App.render(self)
        return Roact.createElement(RoactRodux.StoreProvider, {
            store = persistentCrewStore
        }, {
            Roact.createElement(Info, {
                aspectRatio = 1.7777777777777777,
                verticalPaddingRatio = 128,
                playersClanId = nil,
                isPlayersClan = false,
                isAdminOfViewingClan = true,
                isAdminOfCurrentClan = true,
                clanName = "Baboyz",
                clanDisplayRating = "1500",
                leaderboardRank = 10,
                battlesPlayed = 425,
                battlesWLRatio = 2.13,
                numMembersOnline = 10,
                playerDisplayRating = "1600",
                attemptLeave = self.props.attemptLeave,
                members = self.members,
                joinRequests = self.joinRequests,
                isReadiedUp = self.isReadiedUp,
                attemptBattleUserId = self.attemptBattleUserId,
                attemptViewUserIdClan = self.attemptViewUserIdClan,
                onClickAdmin = self.onClickAdmin,
                onClickUnAdmin = self.onClickUnAdmin,
                onClickKick = self.onClickKick,
                onClickToggleRequests = self.onClickToggleRequests,
                onClickRenameCrew = self.onClickRenameCrew
            })
        })
    end

    local handle = Roact.mount(Roact.createElement(App), parent)

    return function()
        Roact.unmount(handle)
    end
end
