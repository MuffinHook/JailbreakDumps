return function()
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local RadioConsts = require(ReplicatedStorage.Radio.RadioConsts)
    local RadioHosts = require(ReplicatedStorage.Radio.RadioHosts)
    local RadioStation = require(ReplicatedStorage.Radio.RadioStation)
    local RadioStations = require(ReplicatedStorage.Radio.RadioStations)

    describe("pickTrack", function()
        it("picks only the least played songs", function()
            local t1 = {
                [1846368080] = 3,
                [1845756489] = 1,
                [1842211523] = 1
            }

            for i = 1, 30 do
                local v1 = RadioStation.pickTrack({ 1846368080, 1845756489, 1842211523 }, nil, t1, {}, Random.new(i))
                local v2 = v1 == 1845756489 or v1 == 1842211523

                expect(v2).to.equal(true)
            end
        end)
        it("never repeats the excluded song while another is available", function()
            for i = 1, 30 do
                expect(RadioStation.pickTrack({ 1846368080, 1845756489 }, 1846368080, {}, {}, Random.new(i))).to.equal(1845756489)
            end
        end)
        it("skips bad songs", function()
            local pickTrack = RadioStation.pickTrack
            local t2 = { 1846368080, 1845756489, 1842211523 }
            local t3 = {}
            local t4 = {
                [1846368080] = true,
                [1845756489] = true
            }

            expect(pickTrack(t2, nil, t3, t4, Random.new(1))).to.equal(1842211523)
        end)
        it("repeats the only song left rather than stopping", function()
            expect(RadioStation.pickTrack({ 1846368080 }, 1846368080, {}, {}, Random.new(1))).to.equal(1846368080)
        end)
        it("returns nil when every song is bad or the list is empty", function()
            local pickTrack = RadioStation.pickTrack
            local t5 = { 1846368080, 1845756489 }
            local t6 = {}
            local t7 = {
                [1846368080] = true,
                [1845756489] = true
            }

            expect(pickTrack(t5, nil, t6, t7, Random.new(1))).to.equal(nil)
            expect(RadioStation.pickTrack({}, nil, {}, {}, Random.new(1))).to.equal(nil)
        end)
    end)
    describe("pickHostLine", function()
        local Kreek = RadioHosts.get("Kreek")
        local v3

        for v4, line in Kreek.lines do
            if line.when == "JewelryOpen" then
                v3 = v4
            end
        end

        it("never picks a line whose condition isn't met", function()
            local t8 = {}

            for i = 1, 200 do
                local v5 = RadioStation.pickHostLine(Kreek, t8, function()
                    return false
                end, Random.new(i))

                expect(v5).never.to.equal(v3)
            end
        end)
        it("can pick a line whose condition is met", function()
            local v6 = false

            for i = 1, 300 do
                local v7 = RadioStation.pickHostLine(Kreek, {}, function(p1)
                    return p1 == "JewelryOpen"
                end, Random.new(i))

                v6 = v6 or v7 == v3
            end

            expect(v6).to.equal(true)
        end)
        it("doesn't repeat a line within half of the eligible lines", function()
            local t9 = {}
            local random = Random.new(7)
            local v8 = math.floor((#Kreek.lines - 1) / 2)
            local t10 = {}

            for _ = 1, 200 do
                table.insert(t10, RadioStation.pickHostLine(Kreek, t9, nil, random))
            end

            for i = 2, #t10 do
                for j = math.max(1, i - v8), i - 1 do
                    expect(t10[i]).never.to.equal(t10[j])
                end
            end

            local v9 = #t9 <= #Kreek.lines

            expect(v9).to.equal(true)
        end)
    end)
    describe("sanitizeState", function()
        local function valid()
            return {
                station = "Drive",
                upcoming = 1842211523,
                current = {
                    track = 1846368080,
                    startedAt = 999970,
                    fade = 4
                },
                next = {
                    track = 1845756489,
                    startedAt = 1000006,
                    fade = 1.5,
                    hostLine = 2,
                    hostAt = 1000002
                }
            }
        end

        it("keeps a valid state", function()
            local v10 = RadioStation.sanitizeState(valid(), 1000000)

            expect(v10).to.be.ok()
            expect(v10.station).to.equal("Drive")
            expect(v10.current.track).to.equal(1846368080)
            expect(v10.next.hostLine).to.equal(2)
            expect(v10.upcoming).to.equal(1842211523)
            expect(v10.paused).to.equal(nil)
        end)
        it("only copies known fields", function()
            local v11 = valid()

            v11.extra = "x"
            v11.current.extra = "y"
            v11.paused = "yes"

            local v12 = RadioStation.sanitizeState(v11, 1000000)

            expect(v12.extra).to.equal(nil)
            expect(v12.current.extra).to.equal(nil)
            expect(v12.paused).to.equal(nil)
        end)
        it("clamps fades and fills a missing one", function()
            local v13 = valid()

            v13.current.fade = 999
            v13.next.fade = nil

            local v14 = RadioStation.sanitizeState(v13, 1000000)

            expect(v14.current.fade).to.equal(RadioConsts.CROSSFADE)
            expect(v14.next.fade).to.equal(RadioConsts.CROSSFADE)
            v13.current.fade = -5
            expect(RadioStation.sanitizeState(v13, 1000000).current.fade).to.equal(0)
        end)
        it("drops host fields on current instead of rejecting them", function()
            local v15 = valid()

            v15.station = "Heist"
            v15.next.hostLine = nil
            v15.next.hostAt = nil
            v15.current.hostLine = 99
            v15.current.hostAt = (0/0)

            local v16 = RadioStation.sanitizeState(v15, 1000000)

            expect(v16).to.be.ok()
            expect(v16.current.track).to.equal(1846368080)
            expect(v16.current.hostLine).to.equal(nil)
            expect(v16.current.hostAt).to.equal(nil)
        end)
        it("drops a song that must already be over, but keeps the rest", function()
            local v17 = valid()

            v17.current.startedAt = 1000000 - RadioConsts.MAX_TRACK_SECONDS - 1

            local v18 = RadioStation.sanitizeState(v17, 1000000)

            expect(v18).to.be.ok()
            expect(v18.current).to.equal(nil)
            expect(v18.next).to.be.ok()
        end)

        for _, v19 in {
            {
                "not a table",
                function()
                    return "Drive"
                end
            },
            {
                "unknown station",
                function(p2)
                    p2.station = "Nope"
                end
            },
            {
                "station not a string",
                function(p3)
                    p3.station = 5
                end
            },
            {
                "very long station",
                function(p4)
                    p4.station = string.rep("D", 1000)
                end
            },
            {
                "NaN track",
                function(p5)
                    p5.current.track = (0/0)
                end
            },
            {
                "infinite track",
                function(p6)
                    p6.current.track = (1/0)
                end
            },
            {
                "fractional track",
                function(p7)
                    p7.current.track = 1.5
                end
            },
            {
                "zero track",
                function(p8)
                    p8.current.track = 0
                end
            },
            {
                "string track",
                function(p9)
                    p9.current.track = tostring(1846368080)
                end
            },
            {
                "huge track",
                function(p10)
                    p10.current.track = 1.152921504606847e18
                end
            },
            {
                "NaN startedAt",
                function(p11)
                    p11.next.startedAt = (0/0)
                end
            },
            {
                "infinite startedAt",
                function(p12)
                    p12.next.startedAt = (1/0)
                end
            },
            {
                "scheduled too far ahead",
                function(p13)
                    p13.next.startedAt = 1000000 + RadioConsts.MAX_SCHEDULE_AHEAD + 1
                end
            },
            {
                "entry not a table",
                function(p14)
                    p14.next = 5
                end
            },
            {
                "host line on a station without a host",
                function(p15)
                    p15.station = "Heist"
                end
            },
            {
                "host line out of range",
                function(p16)
                    p16.next.hostLine = 99
                end
            },
            {
                "negative host line",
                function(p17)
                    p17.next.hostLine = -1
                end
            },
            {
                "fractional host line",
                function(p18)
                    p18.next.hostLine = 1.5
                end
            },
            {
                "NaN host line",
                function(p19)
                    p19.next.hostLine = (0/0)
                end
            },
            {
                "infinite host line",
                function(p20)
                    p20.next.hostLine = (1/0)
                end
            },
            {
                "NaN hostAt",
                function(p21)
                    p21.next.hostAt = (0/0)
                end
            },
            {
                "hostAt far from the song",
                function(p22)
                    p22.next.hostAt = 999500
                end
            },
            {
                "bad upcoming",
                function(p23)
                    p23.upcoming = 0.5
                end
            }
        } do
            it("rejects " .. v19[1], function()
                local v20 = valid()
                local v21 = v19[2](v20)

                if v21 ~= nil then
                    v20 = v21
                end

                expect(RadioStation.sanitizeState(v20, 1000000)).to.equal(nil)
            end)
        end

        it("rejects a NaN clock", function()
            expect(RadioStation.sanitizeState(valid(), (0/0))).to.equal(nil)
        end)
    end)
    describe("station data", function()
        it("has valid, unique track ids and a working host", function()
            for _, value in RadioStations.LIST do
                local seen = {}

                for _, track in value.trackIds do
                    local sanitizeState = RadioStation.sanitizeState
                    local t11 = {
                        station = value.id,
                        current = {
                            startedAt = 1000000,
                            track = track
                        }
                    }

                    expect(sanitizeState(t11, 1000000)).to.be.ok()
                    expect(seen[track]).to.equal(nil)
                    seen[track] = true
                end

                if value.host then
                    local v22 = RadioHosts.get(value.host)

                    expect(v22).to.be.ok()
                    expect(RadioHosts.getLine(v22, 0)).to.be.ok()

                    for _, line in v22.lines do
                        local v23 = line.region.Max > line.region.Min

                        expect(v23).to.equal(true)
                    end
                end
            end
        end)
    end)
    describe("on a fake rig (switching and debug controls)", function()
        local Signal = require(ReplicatedStorage.Std.Signal)

        local function fakeRig()
            return {
                clock = 1000000,
                played = {},
                hostLines = {},
                hostStops = {},
                TrackFailed = Signal.new(),
                TrackLoaded = Signal.new(),
                TrackEnded = Signal.new(),
                now = function(p24)
                    return p24.clock
                end,
                playTrack = function(p25, track, startedAt, fade)
                    table.insert(p25.played, {
                        track = track,
                        startedAt = startedAt,
                        fade = fade
                    })

                    return true
                end,
                playHostLine = function(p26, _, region, startedAt, volume, cut)
                    table.insert(p26.hostLines, {
                        region = region,
                        startedAt = startedAt,
                        volume = volume,
                        cut = cut
                    })

                    return startedAt + (region.Max - region.Min)
                end,
                stopHostLine = function(p28, hostStop)
                    table.insert(p28.hostStops, hostStop)
                end,
                preload = function()
                end,
                preloadHost = function()
                end,
                pause = function()
                end,
                stop = function()
                end,
                getTrack = function()
                    return nil
                end,
                getPosition = function()
                    return nil
                end,
                getTimeLength = function()
                    return nil
                end
            }
        end

        local v24, radioStation

        beforeEach(function()
            RadioStation.resetSession("all")
            v24 = fakeRig()
            radioStation = RadioStation.new(v24, {
                role = "driver"
            })
        end)
        afterEach(function()
            radioStation:Destroy()
        end)

        local function hostOf(p29)
            return RadioHosts.get(RadioStations.BY_ID[p29].host)
        end

        it("cuts to the old station's song into the intro, then cuts on the next station switch", function()
            radioStation:tune("Classical")
            v24.clock = 1000030
            expect(radioStation:tune("Drive")).to.equal(true)

            local hostLine = v24.hostLines[#v24.hostLines]

            expect(hostLine.cut).to.equal(true)
            expect(hostLine.startedAt).to.equal(1000030 + RadioConsts.INTRO_LEAD)
            v24.clock = 1000031
            expect(radioStation:tune("Classical")).to.equal(true)

            local v25 = v24.played[#v24.played]

            expect(v25.startedAt).to.equal(1000031)
            expect(v25.fade).to.equal(0)
            expect(v24.hostStops[#v24.hostStops]).to.equal(1000031)
        end)
        it("cuts when picking or skipping a song", function()
            radioStation:tune("Classical")

            local trackIds = RadioStations.BY_ID.Classical.trackIds

            v24.clock = 1000020

            local v26 = if radioStation:getState().next.track == trackIds[1] then trackIds[2] else trackIds[1]

            expect(radioStation:playTrack(v26)).to.equal(true)
            expect(v24.played[#v24.played].track).to.equal(v26)
            expect(v24.played[#v24.played].fade).to.equal(0)
            v24.clock = 1000040
            radioStation:skip()
            expect(v24.played[#v24.played].track).to.never.equal(v26)
            expect(v24.played[#v24.played].fade).to.equal(0)
        end)
        it("still crossfades and ducks between songs on their own", function()
            radioStation:tune("Drive")
            v24.clock = 1000060
            radioStation:switchNow()
            expect(v24.hostLines[#v24.hostLines].cut).to.equal(false)
            expect(radioStation:getState().next.fade).to.equal(RadioConsts.HOST_OVERLAP)

            local numHostStops = #v24.hostStops

            radioStation:tune("Classical")
            v24.clock = 1000200
            radioStation:switchNow()
            expect(radioStation:getState().next.fade).to.equal(RadioConsts.CROSSFADE)
            expect(#v24.hostStops).to.equal(numHostStops + 1)
        end)
        it("fades a listener into a song that was cut to long ago", function()
            local radioStation = RadioStation.new(v24, {})

            radioStation:apply({
                station = "Classical",
                current = {
                    startedAt = 999970,
                    fade = 0,
                    track = RadioStations.BY_ID.Classical.trackIds[1]
                }
            })
            expect(v24.played[#v24.played].fade).to.equal(RadioConsts.JOIN_FADE)
            radioStation:apply({
                station = "Classical",
                current = {
                    startedAt = 999999.7,
                    fade = 0,
                    track = RadioStations.BY_ID.Classical.trackIds[2]
                }
            })
            expect(v24.played[#v24.played].fade).to.equal(0)
            radioStation:Destroy()
        end)
        it("seek moves the song's start and drops a scheduled switch", function()
            expect(radioStation:tune("Classical")).to.equal(true)

            local track = radioStation:getState().next.track

            v24.clock = 1000020
            expect(radioStation:seek(90)).to.equal(true)

            local state = radioStation:getState()

            expect(state.current.track).to.equal(track)
            expect(state.current.startedAt).to.equal(999930)
            expect(state.next).to.equal(nil)
            expect(v24.played[#v24.played].startedAt).to.equal(999930)
            expect(radioStation:getPosition()).to.equal(90)
        end)
        it("seek while paused moves where it resumes", function()
            radioStation:tune("Classical")
            v24.clock = 1000005
            radioStation:pause()
            expect(radioStation:seek(42)).to.equal(true)
            expect(radioStation:getPosition()).to.equal(42)
            v24.clock = 1000100
            radioStation:resume()
            expect(radioStation:getState().current.startedAt).to.equal(1000058)
        end)
        it("seek does nothing with the radio off", function()
            expect(radioStation:seek(10)).to.equal(false)
        end)
        it("plays a forced host line once, then goes back to random", function()
            radioStation:tune("Drive")
            v24.clock = 1000060
            radioStation:forceHostLine(6)
            expect(radioStation:switchNow()).to.equal(true)

            local next = radioStation:getState().next
            local line = RadioHosts.getLine(RadioHosts.get(RadioStations.BY_ID.Drive.host), 6)

            expect(next.hostLine).to.equal(6)
            expect(next.hostAt).to.equal(1000060)
            expect(next.startedAt).to.equal(1000060 + (line.region.Max - line.region.Min) - RadioConsts.HOST_OVERLAP)
            expect(radioStation:getForcedHostLine()).to.equal(nil)

            local hostLine = v24.hostLines[#v24.hostLines]

            expect(hostLine.startedAt).to.equal(1000060)
            expect(hostLine.volume).to.equal(RadioStations.BY_ID.Drive.hostVolume)
            expect(hostLine.volume).to.equal(1.5)
        end)
        it("can force the intro (line 0)", function()
            radioStation:tune("Drive")
            v24.clock = 1000060
            radioStation:forceHostLine(0)
            radioStation:switchNow()

            local intro = RadioHosts.get(RadioStations.BY_ID.Drive.host).intro
            local next = radioStation:getState().next

            expect(next.hostLine).to.equal(0)
            expect(next.startedAt).to.equal(1000060 + (intro.region.Max - intro.region.Min) - RadioConsts.HOST_OVERLAP)
        end)
        it("ignores a forced line the station's host doesn't have", function()
            radioStation:tune("Drive")
            v24.clock = 1000060
            radioStation:forceHostLine(999)
            radioStation:switchNow()

            local next = radioStation:getState().next

            expect(next.hostLine).to.never.equal(999)
            expect(RadioHosts.getLine(RadioHosts.get(RadioStations.BY_ID.Drive.host), next.hostLine)).to.be.ok()
            expect(radioStation:getForcedHostLine()).to.equal(nil)
        end)
        it("skips the host line after a very short song, unless one is forced", function()
            radioStation:tune("Drive")
            v24.clock = 1000010
            expect(radioStation:switchNow()).to.equal(true)

            local next = radioStation:getState().next

            expect(next.hostLine).to.equal(nil)
            expect(next.fade).to.equal(RadioConsts.CROSSFADE)
            v24.clock = 1000010 + RadioConsts.HOST_LINE_SPACING
            radioStation:switchNow()
            expect(radioStation:getState().next.hostLine).to.be.ok()

            local hostAt = radioStation:getState().next.hostAt

            v24.clock = radioStation:getState().next.startedAt + 1

            local v27 = v24.clock - hostAt < RadioConsts.HOST_LINE_SPACING

            expect(v27).to.equal(true)
            radioStation:forceHostLine(4)
            radioStation:switchNow()
            expect(radioStation:getState().next.hostLine).to.equal(4)
        end)
        it("tunes to a given song without the intro", function()
            local track = RadioStations.BY_ID.Drive.trackIds[5]
            local v28 = radioStation
            local t12 = {
                intro = false,
                track = track
            }

            expect(v28:tune("Drive", t12)).to.equal(true)

            local next = radioStation:getState().next

            expect(next.track).to.equal(track)
            expect(next.hostLine).to.equal(nil)
            expect(next.startedAt).to.equal(1000000)
            expect(#v24.hostLines).to.equal(0)
            expect(RadioStation.getSessionInfo().introPlayed.Drive).to.equal(nil)
            v24.clock = 1000030

            local v29 = radioStation
            local t13 = {
                intro = false,
                track = track
            }

            expect(v29:tune("Classical", t13)).to.equal(true)
            expect(table.find(RadioStations.BY_ID.Classical.trackIds, radioStation:getState().next.track)).to.be.ok()
        end)
        it("switchNow refuses while a switch is coming up or the radio is off", function()
            local v30, v32 = radioStation:switchNow()

            expect(v30).to.equal(false)
            expect(v32).to.equal("off")
            radioStation:tune("Drive")
            v24.clock = 1000030
            radioStation:switchNow()

            local v31, v33 = radioStation:switchNow()

            expect(v31).to.equal(false)
            expect(v33).to.equal("scheduled")
        end)
    end)
end
