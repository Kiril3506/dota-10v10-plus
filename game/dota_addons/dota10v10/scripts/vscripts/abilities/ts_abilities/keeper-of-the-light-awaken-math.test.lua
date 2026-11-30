--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath = require("abilities.ts_abilities.keeper-of-the-light-awaken-math")
local calculateAwakenedIlluminateDamage = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateAwakenedIlluminateDamage
local calculateFocusDamagePctPerStack = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateFocusDamagePctPerStack
local calculateFocusTotalDamagePct = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateFocusTotalDamagePct
local calculateIlluminateMaxChannelTime = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateIlluminateMaxChannelTime
local calculateIlluminateRadius = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateIlluminateRadius
local calculateIlluminateRange = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.calculateIlluminateRange
local clampFocusStacks = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.clampFocusStacks
local getFocusDuration = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.getFocusDuration
local isEligibleFocusHit = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.isEligibleFocusHit
local isKeeperIlluminateSpecial = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.isKeeperIlluminateSpecial
local resolveFocusStacksForOverride = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.resolveFocusStacksForOverride
local resolveSpellAmplificationForOverride = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.resolveSpellAmplificationForOverride
local shouldCastIlluminateEnd = ____keeper_2Dof_2Dthe_2Dlight_2Dawaken_2Dmath.shouldCastIlluminateEnd
describe(
    nil,
    "Keeper of the Light awakening math",
    function()
        it:each({
            {-3, 0},
            {0, 0},
            {2.8, 2},
            {5, 5},
            {8, 5}
        })(
            nil,
            "clamps focus stacks %s to %s",
            function(____, stacks, expected)
                expect(
                    nil,
                    clampFocusStacks(nil, stacks)
                ):toBe(expected)
            end
        )
        it:each({
            {185, 285},
            {290, 390},
            {395, 495},
            {500, 600},
            {605, 705}
        })(
            nil,
            "adds exactly 100 damage at every Illuminate level before Focus",
            function(____, baseDamage, expected)
                expect(
                    nil,
                    calculateAwakenedIlluminateDamage(
                        nil,
                        baseDamage,
                        0,
                        100,
                        25,
                        5.5,
                        10,
                        600
                    )
                ):toBe(expected)
            end
        )
        it:each({
            {0, 25},
            {-0.5, 25},
            {1, 35},
            {5.5, 80},
            {6, 85},
            {9, 85}
        })(
            nil,
            "scales each Focus stack with capped spell amplification %s",
            function(____, spellAmp, expected)
                expect(
                    nil,
                    calculateFocusDamagePctPerStack(
                        nil,
                        25,
                        spellAmp,
                        10,
                        600
                    )
                ):toBe(expected)
            end
        )
        it:each({
            {0, 5, 125},
            {1, 5, 175},
            {5.5, 5, 400},
            {9, 5, 425},
            {5.5, 99, 400}
        })(
            nil,
            "calculates the total Focus damage bonus for tooltip display",
            function(____, spellAmp, stacks, expected)
                expect(
                    nil,
                    calculateFocusTotalDamagePct(
                        nil,
                        stacks,
                        25,
                        spellAmp,
                        10,
                        600
                    )
                ):toBe(expected)
            end
        )
        it:each({
            {185, 0, 0, 285},
            {290, 1, 0, 487.5},
            {395, 3, 1, 1014.75},
            {500, 5, 5.5, 3000},
            {605, 5, 5.5, 3525},
            {605, 5, 9, 3701.25}
        })(
            nil,
            "adds 100 base damage plus spell-amplification-scaled Focus at spell amp %s",
            function(____, baseDamage, stacks, spellAmp, expected)
                expect(
                    nil,
                    calculateAwakenedIlluminateDamage(
                        nil,
                        baseDamage,
                        stacks,
                        100,
                        25,
                        spellAmp,
                        10,
                        600
                    )
                ):toBeCloseTo(expected)
            end
        )
        it:each({
            {0, 3},
            {1, 2.65},
            {3, 1.95},
            {5, 1.25},
            {99, 1.25}
        })(
            nil,
            "reduces full-charge time by 0.35 seconds per stack",
            function(____, stacks, expected)
                expect(
                    nil,
                    calculateIlluminateMaxChannelTime(nil, 3, stacks, 0.35)
                ):toBeCloseTo(expected)
            end
        )
        it(
            nil,
            "adds distance and radius from the same clamped snapshot",
            function()
                expect(
                    nil,
                    calculateIlluminateRange(nil, 1550, 4, 200)
                ):toBe(2350)
                expect(
                    nil,
                    calculateIlluminateRadius(nil, 400, 4, 60)
                ):toBe(640)
                expect(
                    nil,
                    calculateIlluminateRange(nil, 1550, 20, 200)
                ):toBe(2550)
                expect(
                    nil,
                    calculateIlluminateRadius(nil, 400, 20, 60)
                ):toBe(700)
            end
        )
        it:each({
            {0, 0},
            {1, 10},
            {2, 15},
            {3, 20},
            {4, 25},
            {5, 25}
        })(
            nil,
            "maps spirit-form level %s to focus duration %s",
            function(____, level, expected)
                expect(
                    nil,
                    getFocusDuration(nil, level, {10, 15, 20, 25})
                ):toBe(expected)
            end
        )
        it:each({
            {{
                isEnemy = true,
                isRealHero = true,
                isIllusion = false,
                isClone = false,
                alreadyHit = false
            }, true},
            {{
                isEnemy = false,
                isRealHero = true,
                isIllusion = false,
                isClone = false,
                alreadyHit = false
            }, false},
            {{
                isEnemy = true,
                isRealHero = false,
                isIllusion = false,
                isClone = false,
                alreadyHit = false
            }, false},
            {{
                isEnemy = true,
                isRealHero = true,
                isIllusion = true,
                isClone = false,
                alreadyHit = false
            }, false},
            {{
                isEnemy = true,
                isRealHero = true,
                isIllusion = false,
                isClone = true,
                alreadyHit = false
            }, false},
            {{
                isEnemy = true,
                isRealHero = true,
                isIllusion = false,
                isClone = false,
                alreadyHit = true
            }, false}
        })(
            nil,
            "accepts only a new enemy real hero hit: %o",
            function(____, candidate, expected)
                expect(
                    nil,
                    isEligibleFocusHit(nil, candidate)
                ):toBe(expected)
            end
        )
        it:each({
            {"total_damage", true},
            {"max_channel_time", true},
            {"range", true},
            {"radius", true},
            {"speed", false}
        })(
            nil,
            "recognizes supported Illuminate special %s",
            function(____, specialName, expected)
                expect(
                    nil,
                    isKeeperIlluminateSpecial(nil, "keeper_of_the_light_illuminate", specialName)
                ):toBe(expected)
            end
        )
        it(
            nil,
            "rejects the same special on an unrelated ability",
            function()
                expect(
                    nil,
                    isKeeperIlluminateSpecial(nil, "keeper_of_the_light_chakra_magic", "range")
                ):toBe(false)
            end
        )
        it(
            nil,
            "uses the live server spell amplification on the server",
            function()
                expect(
                    nil,
                    resolveSpellAmplificationForOverride(nil, {isServer = true, serverSpellAmplification = 5.5, replicatedSpellAmplification = 1.25})
                ):toBe(5.5)
            end
        )
        it(
            nil,
            "uses replicated spell amplification when the client cannot call the server-only API",
            function()
                expect(
                    nil,
                    resolveSpellAmplificationForOverride(nil, {isServer = false, replicatedSpellAmplification = 5.5})
                ):toBe(5.5)
            end
        )
        it:each({{-1, 0}, {0 / 0, 0}})(
            nil,
            "sanitizes replicated spell amplification %s to %s",
            function(____, replicatedSpellAmp, expected)
                expect(
                    nil,
                    resolveSpellAmplificationForOverride(nil, {isServer = false, replicatedSpellAmplification = replicatedSpellAmp})
                ):toBe(expected)
            end
        )
        it:each({{
            true,
            true,
            4,
            2,
            2
        }, {
            true,
            false,
            4,
            2,
            4
        }, {
            false,
            true,
            4,
            2,
            4
        }, {
            false,
            false,
            7,
            2,
            5
        }})(
            nil,
            "uses the server cast snapshot only while active, otherwise the replicated controller stacks",
            function(____, isServer, snapshotActive, replicatedStacks, snapshotStacks, expected)
                expect(
                    nil,
                    resolveFocusStacksForOverride(nil, {isServer = isServer, snapshotActive = snapshotActive, replicatedStacks = replicatedStacks, snapshotStacks = snapshotStacks})
                ):toBe(expected)
            end
        )
        it:each({{true, true, true}, {true, false, false}, {false, true, false}, {false, false, false}})(
            nil,
            "casts Illuminate End only when the sub-ability exists and is activated",
            function(____, hasEndAbility, isActivated, expected)
                expect(
                    nil,
                    shouldCastIlluminateEnd(nil, hasEndAbility, isActivated)
                ):toBe(expected)
            end
        )
    end
)
return ____exports
