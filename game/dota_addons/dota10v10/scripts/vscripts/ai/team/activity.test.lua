local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__New = ____lualib.__TS__New
local Set = ____lualib.Set
local ____exports = {}
local ____activity = require("ai.team.activity")
local ACTIVITY_LIMIT = ____activity.ACTIVITY_LIMIT
local ACTIVITY_REST = ____activity.ACTIVITY_REST
local ActivityTracker = ____activity.ActivityTracker
local function counts(____, entries)
    return __TS__New(Map, entries)
end
local none = __TS__New(Set)
describe(
    nil,
    "ActivityTracker",
    function()
        local function run(____, tracker, activity, from, to)
            do
                local now = from
                while now <= to do
                    tracker:Update(
                        counts(nil, {{activity, 6}}),
                        10,
                        none,
                        now
                    )
                    now = now + 1
                end
            end
        end
        it(
            nil,
            "rests an activity the team has been stuck on too long",
            function()
                local tracker = __TS__New(ActivityTracker)
                run(
                    nil,
                    tracker,
                    "fight",
                    0,
                    ACTIVITY_LIMIT.fight - 1
                )
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight - 1):has("fight")
                ):toBe(false)
                run(
                    nil,
                    tracker,
                    "fight",
                    ACTIVITY_LIMIT.fight,
                    ACTIVITY_LIMIT.fight
                )
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight):has("fight")
                ):toBe(true)
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight + ACTIVITY_REST):has("fight")
                ):toBe(false)
            end
        )
        it(
            nil,
            "keeps going while the activity makes progress",
            function()
                local tracker = __TS__New(ActivityTracker)
                do
                    local now = 0
                    while now <= ACTIVITY_LIMIT.push * 2 do
                        local progress = now % 60 == 0 and __TS__New(Set, {"push"}) or none
                        tracker:Update(
                            counts(nil, {{"push", 6}}),
                            10,
                            progress,
                            now
                        )
                        now = now + 1
                    end
                end
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.push * 2):has("push")
                ):toBe(false)
            end
        )
        it(
            nil,
            "only counts what at least half the team is doing",
            function()
                local tracker = __TS__New(ActivityTracker)
                do
                    local now = 0
                    while now <= ACTIVITY_LIMIT.fight * 2 do
                        tracker:Update(
                            counts(nil, {{"fight", 4}}),
                            10,
                            none,
                            now
                        )
                        now = now + 1
                    end
                end
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight * 2):has("fight")
                ):toBe(false)
            end
        )
        it(
            nil,
            "does not restart the clock on a short switch",
            function()
                local tracker = __TS__New(ActivityTracker)
                run(
                    nil,
                    tracker,
                    "fight",
                    0,
                    30
                )
                tracker:Update(
                    counts(nil, {{"push", 6}}),
                    10,
                    none,
                    31
                )
                run(
                    nil,
                    tracker,
                    "fight",
                    32,
                    ACTIVITY_LIMIT.fight
                )
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight):has("fight")
                ):toBe(true)
            end
        )
        it(
            nil,
            "starts over after the team did something else for a while",
            function()
                local tracker = __TS__New(ActivityTracker)
                run(
                    nil,
                    tracker,
                    "fight",
                    0,
                    30
                )
                run(
                    nil,
                    tracker,
                    "push",
                    31,
                    60
                )
                run(
                    nil,
                    tracker,
                    "fight",
                    61,
                    ACTIVITY_LIMIT.fight + 30
                )
                expect(
                    nil,
                    tracker:Resting(ACTIVITY_LIMIT.fight + 30):has("fight")
                ):toBe(false)
            end
        )
    end
)
return ____exports
