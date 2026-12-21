local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Roact = require(ReplicatedStorage.Roact)
local createElement = Roact.createElement

return function(parent)
    local TeamSelect = require(script.Parent.TeamSelect)
    local handle = Roact.mount(
        createElement(TeamSelect, {
            onTeamSelected = function(p1)
                print("team selected!", p1)
            end,
            serverButtons = {
                {
                    text = "OG JAILBREAK",
                    onClicked = function()
                        print("CLICKED")
                    end,
                    textColor = Color3.fromHex("e88839")
                },
                {
                    text = "VOICECHAT SERVER",
                    onClicked = function()
                        print("CLICKED")
                    end
                },
                {
                    text = "TRADE WORLD",
                    onClicked = function()
                        print("CLICKED")
                    end
                }
            }
        }),
        parent
    )

    return function()
        Roact.unmount(handle)
    end
end
