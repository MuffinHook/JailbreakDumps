local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)
local list = {
    {
        id = "Drive",
        name = "Drive Radio",
        host = "Kreek",
        hostVolume = 1.5,
        image = "rbxassetid://125582036372579",
        tracks = {
            {
                id = 111774023572311
            },
            {
                id = 130747147984645
            },
            {
                id = 139238324127335,
                name = "The Heist 2"
            },
            {
                id = 127720761795815
            },
            {
                id = 139421275515323
            },
            {
                id = 140018651136724
            },
            {
                id = 1846368080
            },
            {
                id = 129019824895316
            },
            {
                id = 1845756489
            },
            {
                id = 1842211523
            },
            {
                id = 137567984065219
            },
            {
                id = 1838028467
            },
            {
                id = 122265241439949
            },
            {
                id = 95063717715550
            }
        }
    },
    {
        id = "LawnReality",
        name = "Lawn Reality",
        image = "rbxassetid://5410892392",
        requiresPass = true,
        tracks = {
            {
                id = 138525035364893,
                name = "First Snowfall"
            },
            {
                id = 113854165465632,
                name = "New Worlds"
            },
            {
                id = 82175148493184,
                name = "World Ender"
            },
            {
                id = 17046617226,
                name = "Lurking"
            },
            {
                id = 17046620172,
                name = "Alien Battles"
            },
            {
                id = 17046629351,
                name = "Motherships"
            },
            {
                id = 17046627090,
                name = "A New Dream"
            },
            {
                id = 9177289707,
                name = "New Adventures"
            },
            {
                id = 9177293105,
                name = "In the Dark"
            },
            {
                id = 9177294673,
                name = "Deep in the Catacombs"
            },
            {
                id = 9062937002,
                name = "The Passage of Time"
            },
            {
                id = 9062987838,
                name = "Midnight"
            },
            {
                id = 9062971296,
                name = "Eternal Haunting"
            },
            {
                id = 9063004589,
                name = "Spectrum"
            },
            {
                id = 9063115823,
                name = "Safehouse"
            },
            {
                id = 5411347344,
                name = "Doing Well"
            },
            {
                id = 9062888789,
                name = "Hoverbike Escape"
            },
            {
                id = 5411346383,
                name = "Night"
            },
            {
                id = 5411345631,
                name = "Living Dream"
            },
            {
                id = 9062904818,
                name = "Cold Nights"
            },
            {
                id = 9062913444,
                name = "Lonely Voyage"
            },
            {
                id = 9062922824,
                name = "Summer Nights"
            },
            {
                id = 9062946210,
                name = "The Day's Beginning"
            },
            {
                id = 5411340544,
                name = "A Night Away"
            },
            {
                id = 9062955202,
                name = "Awakening Moonlight"
            },
            {
                id = 5411339477,
                name = "The Champion"
            }
        }
    },
    {
        id = "Classical",
        name = "Classical",
        image = "rbxassetid://5410891846",
        tracks = {
            {
                id = 1840142606
            },
            {
                id = 9045764969
            },
            {
                id = 1848060768
            },
            {
                id = 1844296191
            },
            {
                id = 1842150616
            },
            {
                id = 1836282153
            },
            {
                id = 9046649425
            },
            {
                id = 1837477614
            },
            {
                id = 1848053699
            },
            {
                id = 1848052142
            },
            {
                id = 1846271108
            }
        }
    },
    {
        id = "Heist",
        name = "Heist Radio",
        image = "rbxassetid://5410892184",
        requiresPass = true,
        tracks = {
            {
                id = 1842889775
            },
            {
                id = 1837303739
            },
            {
                id = 1837463238
            },
            {
                id = 1836782568
            },
            {
                id = 1845219771
            },
            {
                id = 1837825257,
                name = "Tech War"
            },
            {
                id = 1836781594
            },
            {
                id = 1841825097,
                name = "The Robbery"
            },
            {
                id = 1837327837
            },
            {
                id = 1837315896
            },
            {
                id = 1837697591,
                name = "Oil Rig"
            }
        }
    },
    {
        id = "Custom",
        name = "Custom",
        image = "rbxassetid://5410892616",
        requiresPass = true,
        custom = true,
        tracks = {}
    }
}
local byId = {}

for index, value in list do
    value.index = index
    value.trackIds = {}

    for _, track in value.tracks do
        table.insert(value.trackIds, track.id)
    end

    byId[value.id] = value
end

return TableUtils.requireValidIndexAndFreeze({
    CUSTOM_ID = "Custom",
    LIST = list,
    BY_ID = byId
})
