--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____mobility_2Dlanding = require("ai.hero.mobility-landing")
local engageLanding = ____mobility_2Dlanding.engageLanding
local landingToward = ____mobility_2Dlanding.landingToward
describe(
    nil,
    "landingToward",
    function()
        it(
            nil,
            "moves a full range toward the destination",
            function()
                expect(
                    nil,
                    landingToward(nil, {x = 0, y = 0}, {x = 3000, y = 0}, 1200)
                ):toEqual({x = 1200, y = 0})
            end
        )
        it(
            nil,
            "keeps the move when the rest of the way is shorter than one full range",
            function()
                expect(
                    nil,
                    landingToward(nil, {x = 0, y = 0}, {x = 1000, y = 0}, 1200)
                ):toBeUndefined()
            end
        )
        it(
            nil,
            "skips a range too short to be real",
            function()
                expect(
                    nil,
                    landingToward(nil, {x = 0, y = 0}, {x = 3000, y = 0}, 300)
                ):toBeUndefined()
            end
        )
    end
)
describe(
    nil,
    "engageLanding",
    function()
        it(
            nil,
            "lands on a melee target",
            function()
                expect(
                    nil,
                    engageLanding(
                        nil,
                        {x = 0, y = 0},
                        {x = 1000, y = 0},
                        1200,
                        0
                    )
                ):toEqual({x = 1000, y = 0})
            end
        )
        it(
            nil,
            "keeps a ranged hero at its stand-off distance",
            function()
                expect(
                    nil,
                    engageLanding(
                        nil,
                        {x = 0, y = 0},
                        {x = 1400, y = 0},
                        1200,
                        600
                    )
                ):toEqual({x = 800, y = 0})
            end
        )
        it(
            nil,
            "skips targets already close or out of reach",
            function()
                expect(
                    nil,
                    engageLanding(
                        nil,
                        {x = 0, y = 0},
                        {x = 400, y = 0},
                        1200,
                        0
                    )
                ):toBeUndefined()
                expect(
                    nil,
                    engageLanding(
                        nil,
                        {x = 0, y = 0},
                        {x = 2000, y = 0},
                        1200,
                        0
                    )
                ):toBeUndefined()
            end
        )
    end
)
return ____exports
