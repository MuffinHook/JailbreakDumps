local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TableUtils = require(ReplicatedStorage.Std.TableUtils)

local function line(p1, p2, text, when)
    return {
        region = NumberRange.new(p1, p2),
        text = text,
        when = when
    }
end

local t1 = {
    Kreek = {
        asset = 92528048314187,
        intro = {
            text = "Kreek history/introduction",
            when = nil,
            region = NumberRange.new(0, 10)
        },
        lines = {
            {
                text = "You're listening to Drive Radio, with KreekCraft.",
                when = nil,
                region = NumberRange.new(11, 15)
            },
            {
                text = "Ok chat, I mean listeners.",
                when = nil,
                region = NumberRange.new(16, 21)
            },
            {
                text = "Honk twice if you're enjoying the music.",
                when = nil,
                region = NumberRange.new(22, 25)
            },
            {
                text = "Traffic report",
                when = nil,
                region = NumberRange.new(26, 33)
            },
            {
                text = "Back with more music.",
                when = nil,
                region = NumberRange.new(35, 39)
            },
            {
                text = "Word on the street the Jewelry Store is open.",
                when = "JewelryOpen",
                region = NumberRange.new(40, 46)
            },
            {
                text = "Let's listen to our next track.",
                when = nil,
                region = NumberRange.new(47, 51)
            },
            {
                text = "Streaming from your mom's basement.",
                when = nil,
                region = NumberRange.new(51, 56)
            },
            {
                text = "It's a beautiful day outside.",
                when = nil,
                region = NumberRange.new(57, 64)
            },
            {
                text = "This is my favorite song, if you don't like it...",
                when = nil,
                region = NumberRange.new(65, 73)
            },
            {
                text = "Wow it's pretty chilly here in my basement.",
                when = nil,
                region = NumberRange.new(75, 80)
            },
            {
                text = "Did you wash my underpants?",
                when = nil,
                region = NumberRange.new(81, 89)
            },
            {
                text = "Mmm.. Pizza.",
                when = nil,
                region = NumberRange.new(91, 101)
            },
            {
                text = "Airplane noises",
                when = nil,
                region = NumberRange.new(102, 109)
            }
        }
    }
}
local RadioHosts = {}

function RadioHosts.get(p3)
    return t1[p3]
end

function RadioHosts.getLine(p4, p5)
    if p5 == 0 then
        return p4.intro
    end

    return p4.lines[p5]
end

return TableUtils.requireValidIndexAndFreeze(RadioHosts)
