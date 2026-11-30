local ____lualib = require("lualib_bundle")
local Map = ____lualib.Map
local __TS__Spread = ____lualib.__TS__Spread
local __TS__Iterator = ____lualib.__TS__Iterator
local ____exports = {}
local ____formation = require("ai.team.formation")
local arcSlots = ____formation.arcSlots
local lineSlots = ____formation.lineSlots
local ____lane_2Dgeometry = require("ai.team.lane-geometry")
local distance = ____lane_2Dgeometry.distance
local function member(____, id, x, y, melee)
    return {id = id, pos = {x = x, y = y}, melee = melee}
end
local function minGap(____, slots)
    local points = {__TS__Spread(slots:values())}
    local gap = math.huge
    do
        local i = 0
        while i < #points do
            do
                local j = i + 1
                while j < #points do
                    gap = math.min(
                        gap,
                        distance(nil, points[i + 1], points[j + 1])
                    )
                    j = j + 1
                end
            end
            i = i + 1
        end
    end
    return gap
end
describe(
    nil,
    "formation",
    function()
        local members = {
            member(
                nil,
                1,
                0,
                0,
                true
            ),
            member(
                nil,
                2,
                0,
                0,
                false
            ),
            member(
                nil,
                3,
                0,
                0,
                true
            ),
            member(
                nil,
                4,
                0,
                0,
                false
            ),
            member(
                nil,
                5,
                0,
                0,
                false
            )
        }
        it(
            nil,
            "lines up across the enemy direction with melee in front and spacing kept",
            function()
                local slots = lineSlots(
                    nil,
                    {x = 0, y = 0},
                    {x = 1, y = 0},
                    members,
                    350
                )
                expect(nil, slots.size):toBe(5)
                expect(
                    nil,
                    minGap(nil, slots)
                ):toBeGreaterThanOrEqual(349)
                expect(
                    nil,
                    slots:get(1).x
                ):toBeGreaterThan(slots:get(2).x)
                expect(
                    nil,
                    slots:get(3).x
                ):toBeGreaterThan(slots:get(4).x)
            end
        )
        it(
            nil,
            "keeps each bot on the side it is already standing",
            function()
                local spread = {
                    member(
                        nil,
                        1,
                        0,
                        1000,
                        false
                    ),
                    member(
                        nil,
                        2,
                        0,
                        -1000,
                        false
                    )
                }
                local slots = lineSlots(
                    nil,
                    {x = 0, y = 0},
                    {x = 1, y = 0},
                    spread,
                    350
                )
                expect(
                    nil,
                    slots:get(1).y
                ):toBeGreaterThan(slots:get(2).y)
            end
        )
        it(
            nil,
            "spreads fighters on an arc on our side with ranged on the wings",
            function()
                local slots = arcSlots(
                    nil,
                    {x = 0, y = 0},
                    {x = -1, y = 0},
                    members,
                    600,
                    350
                )
                expect(
                    nil,
                    minGap(nil, slots)
                ):toBeGreaterThanOrEqual(349)
                for ____, slot in __TS__Iterator(slots:values()) do
                    expect(nil, slot.x):toBeLessThan(1)
                end
                local function wing(____, id)
                    return math.abs(slots:get(id).y)
                end
                expect(
                    nil,
                    math.max(
                        wing(nil, 1),
                        wing(nil, 3)
                    )
                ):toBeLessThan(math.max(
                    wing(nil, 2),
                    wing(nil, 4),
                    wing(nil, 5)
                ))
            end
        )
    end
)
return ____exports
