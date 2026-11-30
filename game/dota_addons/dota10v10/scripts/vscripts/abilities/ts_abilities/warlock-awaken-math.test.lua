local ____lualib = require("lualib_bundle")
local __TS__ObjectAssign = ____lualib.__TS__ObjectAssign
local ____exports = {}
local ____warlock_2Dawaken_2Dmath = require("abilities.ts_abilities.warlock-awaken-math")
local calculateWarlockAwakenDamagePerSecond = ____warlock_2Dawaken_2Dmath.calculateWarlockAwakenDamagePerSecond
local calculateWarlockImmolationDamage = ____warlock_2Dawaken_2Dmath.calculateWarlockImmolationDamage
local isWarlockImmolationDamageSpecial = ____warlock_2Dawaken_2Dmath.isWarlockImmolationDamageSpecial
local isOwnedWarlockInfernalCandidate = ____warlock_2Dawaken_2Dmath.isOwnedWarlockInfernalCandidate
local isWarlockInfernalUnitName = ____warlock_2Dawaken_2Dmath.isWarlockInfernalUnitName
describe(
    nil,
    "calculateWarlockAwakenDamagePerSecond",
    function()
        it(
            nil,
            "uses 150% of health and mana regeneration",
            function()
                expect(
                    nil,
                    calculateWarlockAwakenDamagePerSecond(nil, 40, 20, 150)
                ):toBe(90)
            end
        )
        it(
            nil,
            "supports the configured conversion percentage",
            function()
                expect(
                    nil,
                    calculateWarlockAwakenDamagePerSecond(nil, 40, 20, 90)
                ):toBe(54)
            end
        )
        it(
            nil,
            "does not produce negative damage when regeneration is negative",
            function()
                expect(
                    nil,
                    calculateWarlockAwakenDamagePerSecond(nil, -40, -20, 100)
                ):toBe(0)
            end
        )
    end
)
describe(
    nil,
    "calculateWarlockImmolationDamage",
    function()
        it(
            nil,
            "adds 150% of Warlock health and mana regeneration to the native damage",
            function()
                expect(
                    nil,
                    calculateWarlockImmolationDamage(
                        nil,
                        75,
                        40,
                        20,
                        150
                    )
                ):toBe(165)
            end
        )
        it(
            nil,
            "keeps the native damage when the regeneration sum is negative",
            function()
                expect(
                    nil,
                    calculateWarlockImmolationDamage(
                        nil,
                        75,
                        -40,
                        -20,
                        100
                    )
                ):toBe(75)
            end
        )
    end
)
describe(
    nil,
    "isWarlockImmolationDamageSpecial",
    function()
        it(
            nil,
            "matches only Permanent Immolation aura_damage",
            function()
                expect(
                    nil,
                    isWarlockImmolationDamageSpecial(nil, "warlock_golem_permanent_immolation", "aura_damage")
                ):toBe(true)
            end
        )
        it:each({{"warlock_golem_permanent_immolation", "aura_radius"}, {"warlock_rain_of_chaos", "aura_damage"}, {"custom_permanent_immolation", "aura_damage"}})(
            nil,
            "rejects unrelated ability special %s.%s",
            function(____, abilityName, specialName)
                expect(
                    nil,
                    isWarlockImmolationDamageSpecial(nil, abilityName, specialName)
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "isWarlockInfernalUnitName",
    function()
        it:each({
            "npc_dota_warlock_golem",
            "npc_dota_warlock_golem_1",
            "npc_dota_warlock_golem_3",
            "npc_dota_warlock_golem_scepter_1",
            "npc_dota_warlock_golem_scepter_3"
        })(
            nil,
            "accepts the runtime Warlock Infernal variant %s",
            function(____, unitName)
                expect(
                    nil,
                    isWarlockInfernalUnitName(nil, unitName)
                ):toBe(true)
            end
        )
        it(
            nil,
            "rejects unrelated units",
            function()
                expect(
                    nil,
                    isWarlockInfernalUnitName(nil, "npc_dota_neutral_mud_golem")
                ):toBe(false)
            end
        )
    end
)
describe(
    nil,
    "isOwnedWarlockInfernalCandidate",
    function()
        local baseCandidate = {
            unitName = "npc_dota_warlock_golem_1",
            hasPermanentImmolation = true,
            ownerEntityIndex = 101,
            warlockEntityIndex = 101,
            unitPlayerOwnerId = 3,
            warlockPlayerOwnerId = 3
        }
        it:each({"npc_dota_warlock_golem", "npc_dota_warlock_golem_3", "npc_dota_warlock_golem_scepter_3"})(
            nil,
            "accepts an owned Infernal variant with Permanent Immolation: %s",
            function(____, unitName)
                expect(
                    nil,
                    isOwnedWarlockInfernalCandidate(
                        nil,
                        __TS__ObjectAssign({}, baseCandidate, {unitName = unitName})
                    )
                ):toBe(true)
            end
        )
        it(
            nil,
            "rejects an Infernal owned by another entity even when PlayerID matches",
            function()
                expect(
                    nil,
                    isOwnedWarlockInfernalCandidate(
                        nil,
                        __TS__ObjectAssign({}, baseCandidate, {ownerEntityIndex = 202})
                    )
                ):toBe(false)
            end
        )
        it(
            nil,
            "falls back to a valid matching PlayerID only when owner entity is unavailable",
            function()
                expect(
                    nil,
                    isOwnedWarlockInfernalCandidate(
                        nil,
                        __TS__ObjectAssign({}, baseCandidate, {ownerEntityIndex = nil})
                    )
                ):toBe(true)
            end
        )
        it:each({{ownerEntityIndex = nil, unitPlayerOwnerId = -1, warlockPlayerOwnerId = -1}, {ownerEntityIndex = nil, unitPlayerOwnerId = 4, warlockPlayerOwnerId = 3}, {hasPermanentImmolation = false}, {unitName = "npc_dota_neutral_mud_golem"}})(
            nil,
            "rejects an invalid candidate: %o",
            function(____, overrides)
                expect(
                    nil,
                    isOwnedWarlockInfernalCandidate(
                        nil,
                        __TS__ObjectAssign({}, baseCandidate, overrides)
                    )
                ):toBe(false)
            end
        )
    end
)
return ____exports
