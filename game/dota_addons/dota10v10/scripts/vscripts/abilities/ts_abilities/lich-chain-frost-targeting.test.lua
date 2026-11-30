--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____lich_2Dchain_2Dfrost_2Dtargeting = require("abilities.ts_abilities.lich-chain-frost-targeting")
local selectChainFrostNextTarget = ____lich_2Dchain_2Dfrost_2Dtargeting.selectChainFrostNextTarget
local function candidate(self, id, distance, kind, current, valid)
    if current == nil then
        current = false
    end
    if valid == nil then
        valid = true
    end
    return {
        id = id,
        distance = distance,
        current = current,
        valid = valid,
        realHero = kind == "hero",
        illusion = kind == "illusion",
        iceSpire = kind == "spire",
        ordinary = kind == "ordinary" or kind == "illusion"
    }
end
describe(
    nil,
    "selectChainFrostNextTarget",
    function()
        it(
            nil,
            "chooses another real hero instead of closer ordinary units when two heroes are reachable",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(
                            nil,
                            1,
                            0,
                            "hero",
                            true
                        ),
                        candidate(nil, 2, 500, "hero"),
                        candidate(nil, 3, 100, "ordinary"),
                        candidate(nil, 4, 200, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(2)
            end
        )
        it(
            nil,
            "keeps a two-hero chain bouncing back to the previous hero",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(nil, 1, 400, "hero"),
                        candidate(
                            nil,
                            2,
                            0,
                            "hero",
                            true
                        ),
                        candidate(nil, 3, 50, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(1)
            end
        )
        it(
            nil,
            "chooses Ice Spire over ordinary units when only one real hero is reachable",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(
                            nil,
                            1,
                            0,
                            "hero",
                            true
                        ),
                        candidate(nil, 2, 600, "spire"),
                        candidate(nil, 3, 50, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(2)
            end
        )
        it(
            nil,
            "returns from Ice Spire to the single real hero",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(nil, 1, 450, "hero"),
                        candidate(
                            nil,
                            2,
                            0,
                            "spire",
                            true
                        ),
                        candidate(nil, 3, 50, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(1)
            end
        )
        it(
            nil,
            "allows ordinary units after the only real hero when no Ice Spire exists",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(
                            nil,
                            1,
                            0,
                            "hero",
                            true
                        ),
                        candidate(nil, 2, 300, "ordinary"),
                        candidate(nil, 3, 100, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(3)
            end
        )
        it(
            nil,
            "returns from an ordinary unit to the single reachable real hero",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(nil, 1, 300, "hero"),
                        candidate(
                            nil,
                            2,
                            0,
                            "ordinary",
                            true
                        ),
                        candidate(nil, 3, 100, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(1)
            end
        )
        it(
            nil,
            "uses ordinary units when no real hero is reachable",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(
                            nil,
                            1,
                            0,
                            "ordinary",
                            true
                        ),
                        candidate(nil, 2, 300, "ordinary"),
                        candidate(nil, 3, 100, "ordinary"),
                        candidate(nil, 4, 50, "spire")
                    }
                )
                expect(nil, result and result.id):toBe(3)
            end
        )
        it(
            nil,
            "ignores illusions for hero-count priority and never selects invalid/current candidates",
            function()
                local result = selectChainFrostNextTarget(
                    nil,
                    {
                        candidate(
                            nil,
                            1,
                            0,
                            "hero",
                            true
                        ),
                        candidate(
                            nil,
                            2,
                            25,
                            "hero",
                            false,
                            false
                        ),
                        candidate(nil, 3, 50, "illusion"),
                        candidate(nil, 4, 100, "ordinary")
                    }
                )
                expect(nil, result and result.id):toBe(3)
            end
        )
    end
)
return ____exports
