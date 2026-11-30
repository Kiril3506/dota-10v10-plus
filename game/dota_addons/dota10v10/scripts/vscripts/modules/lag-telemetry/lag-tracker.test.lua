local ____lualib = require("lualib_bundle")
local __TS__New = ____lualib.__TS__New
local __TS__ArrayMap = ____lualib.__TS__ArrayMap
local ____exports = {}
local ____lag_2Dtracker = require("modules.lag-telemetry.lag-tracker")
local LagTracker = ____lag_2Dtracker.LagTracker
local MAX_SEGMENTS = ____lag_2Dtracker.MAX_SEGMENTS
local SEGMENT_DOTA_SEC = ____lag_2Dtracker.SEGMENT_DOTA_SEC
local function counts()
    return {units = 100, modifiers = 900}
end
local function run(self, tracker, clock, seconds, realStep, dotaStep, paused)
    if paused == nil then
        paused = false
    end
    do
        local i = 0
        while i < seconds do
            clock.real = clock.real + realStep
            clock.dota = clock.dota + dotaStep
            tracker:tick(clock.real, clock.dota, paused, counts)
            i = i + 1
        end
    end
end
describe(
    nil,
    "LagTracker",
    function()
        it(
            nil,
            "accumulates real time and emits one segment per full segment of dota time",
            function()
                local clock = {real = 1000, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                run(
                    nil,
                    tracker,
                    clock,
                    SEGMENT_DOTA_SEC * 2 + 30,
                    1.1,
                    1
                )
                expect(nil, tracker.realSec):toBeCloseTo((SEGMENT_DOTA_SEC * 2 + 30) * 1.1)
                expect(nil, tracker.segments):toEqual({{ratio = 1.1, units = 100, modifiers = 900}, {ratio = 1.1, units = 100, modifiers = 900}})
            end
        )
        it(
            nil,
            "reports about 0.5 when the game runs at double speed",
            function()
                local clock = {real = 0, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                run(
                    nil,
                    tracker,
                    clock,
                    SEGMENT_DOTA_SEC / 2,
                    1,
                    2
                )
                expect(
                    nil,
                    __TS__ArrayMap(
                        tracker.segments,
                        function(____, s) return s.ratio end
                    )
                ):toEqual({0.5})
            end
        )
        it(
            nil,
            "leaves out real time spent paused",
            function()
                local clock = {real = 0, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                run(
                    nil,
                    tracker,
                    clock,
                    100,
                    1,
                    1
                )
                run(
                    nil,
                    tracker,
                    clock,
                    600,
                    1,
                    0,
                    true
                )
                run(
                    nil,
                    tracker,
                    clock,
                    SEGMENT_DOTA_SEC - 100,
                    1,
                    1
                )
                expect(nil, tracker.realSec):toBeCloseTo(SEGMENT_DOTA_SEC)
                expect(
                    nil,
                    __TS__ArrayMap(
                        tracker.segments,
                        function(____, s) return s.ratio end
                    )
                ):toEqual({1})
            end
        )
        it(
            nil,
            "divides by the dota time actually covered when a tick overshoots the boundary",
            function()
                local clock = {real = 0, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                run(
                    nil,
                    tracker,
                    clock,
                    99,
                    4,
                    3
                )
                run(
                    nil,
                    tracker,
                    clock,
                    2,
                    4,
                    3
                )
                expect(
                    nil,
                    __TS__ArrayMap(
                        tracker.segments,
                        function(____, s) return s.ratio end
                    )
                ):toEqual({1.333})
            end
        )
        it(
            nil,
            "stops adding segments at the cap but keeps counting real time",
            function()
                local clock = {real = 0, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                run(
                    nil,
                    tracker,
                    clock,
                    SEGMENT_DOTA_SEC * (MAX_SEGMENTS + 2),
                    1,
                    1
                )
                expect(nil, tracker.segments):toHaveLength(MAX_SEGMENTS)
                expect(nil, tracker.realSec):toBeCloseTo(SEGMENT_DOTA_SEC * (MAX_SEGMENTS + 2))
            end
        )
        it(
            nil,
            "counts units only when a segment closes",
            function()
                local clock = {real = 0, dota = 0}
                local tracker = __TS__New(LagTracker, clock.real)
                local spy = jest:fn(counts)
                do
                    local i = 0
                    while i < SEGMENT_DOTA_SEC + 10 do
                        clock.real = clock.real + 1
                        clock.dota = clock.dota + 1
                        tracker:tick(clock.real, clock.dota, false, spy)
                        i = i + 1
                    end
                end
                expect(nil, spy):toHaveBeenCalledTimes(1)
            end
        )
    end
)
return ____exports
