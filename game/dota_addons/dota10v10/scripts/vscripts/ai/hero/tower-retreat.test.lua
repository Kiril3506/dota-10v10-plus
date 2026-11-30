local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____tower_2Dretreat = require("ai.hero.tower-retreat")
local canDiveTower = ____tower_2Dretreat.canDiveTower
local canOutlastTower = ____tower_2Dretreat.canOutlastTower
local retreatPointFromTowers = ____tower_2Dretreat.retreatPointFromTowers
describe(
    nil,
    "canOutlastTower",
    function()
        local input = {
            heroHealth = 6000,
            heroReserve = 1000,
            towerDpsOnHero = 250,
            towerHealth = 3000,
            teamDpsOnTower = 400
        }
        it(
            nil,
            "keeps hitting a tower it can outlast",
            function()
                expect(
                    nil,
                    canOutlastTower(nil, input)
                ):toBe(true)
            end
        )
        it(
            nil,
            "leaves when the tower would kill it first",
            function()
                expect(
                    nil,
                    canOutlastTower(
                        nil,
                        __TS__ObjectAssign({}, input, {heroHealth = 2500})
                    )
                ):toBe(false)
                expect(
                    nil,
                    canOutlastTower(
                        nil,
                        __TS__ObjectAssign({}, input, {teamDpsOnTower = 50})
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "never dives when nobody can hurt the tower",
            function()
                expect(
                    nil,
                    canOutlastTower(
                        nil,
                        __TS__ObjectAssign({}, input, {teamDpsOnTower = 0})
                    )
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "tower retreat point",
    function()
        it(
            nil,
            "moves directly away from a single tower toward home",
            function()
                expect(
                    nil,
                    retreatPointFromTowers(
                        nil,
                        {x = 0, y = 0},
                        {{x = 100, y = 0}},
                        {x = -1000, y = 0},
                        250
                    )
                ):toEqual({x = -250, y = 0})
            end
        )
        it(
            nil,
            "heads home when caught between two towers instead of bouncing between them",
            function()
                local towers = {{x = -500, y = 0}, {x = 500, y = 0}}
                local point = retreatPointFromTowers(
                    nil,
                    {x = 0, y = 0},
                    towers,
                    {x = 0, y = -3000},
                    300
                )
                expect(nil, point.x):toBeCloseTo(0)
                expect(nil, point.y):toBeCloseTo(-300)
            end
        )
        it(
            nil,
            "uses the fountain direction when hero and tower positions overlap",
            function()
                expect(
                    nil,
                    retreatPointFromTowers(
                        nil,
                        {x = 100, y = 100},
                        {{x = 100, y = 100}},
                        {x = 0, y = 100},
                        200
                    )
                ):toEqual({x = -100, y = 100})
            end
        )
    end
)
describe(
    nil,
    "canDiveTower",
    function()
        local dive = {enemyHealth = 3000, teamDps = 600, towerDps = 200, diverHealth = 2000}
        it(
            nil,
            "dives when the target dies before the tower kills one diver",
            function()
                expect(
                    nil,
                    canDiveTower(nil, dive)
                ):toBe(true)
            end
        )
        it(
            nil,
            "stays out when the tower would kill a diver first",
            function()
                expect(
                    nil,
                    canDiveTower(
                        nil,
                        __TS__ObjectAssign({}, dive, {towerDps = 500})
                    )
                ):toBe(false)
                expect(
                    nil,
                    canDiveTower(
                        nil,
                        __TS__ObjectAssign({}, dive, {teamDps = 200})
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "never dives with no damage and always dives a harmless tower",
            function()
                expect(
                    nil,
                    canDiveTower(
                        nil,
                        __TS__ObjectAssign({}, dive, {teamDps = 0})
                    )
                ):toBe(false)
                expect(
                    nil,
                    canDiveTower(
                        nil,
                        __TS__ObjectAssign({}, dive, {towerDps = 0})
                    )
                ):toBe(true)
            end
        )
    end
)
return ____exports
