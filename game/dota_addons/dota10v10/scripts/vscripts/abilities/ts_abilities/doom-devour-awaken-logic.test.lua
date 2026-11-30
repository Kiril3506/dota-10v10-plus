--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____doom_2Ddevour_2Dawaken_2Dlogic = require("abilities.ts_abilities.doom-devour-awaken-logic")
local getDevourAbilityHighestDeclaredLevel = ____doom_2Ddevour_2Dawaken_2Dlogic.getDevourAbilityHighestDeclaredLevel
local getUniqueDevourAbilityNames = ____doom_2Ddevour_2Dawaken_2Dlogic.getUniqueDevourAbilityNames
local selectTrackedDevourAbilityEntityIndexes = ____doom_2Ddevour_2Dawaken_2Dlogic.selectTrackedDevourAbilityEntityIndexes
describe(
    nil,
    "Doom awakened Devour grant tracking",
    function()
        it(
            nil,
            "deduplicates captured creep ability names and drops empty slots",
            function()
                expect(
                    nil,
                    getUniqueDevourAbilityNames(nil, {"centaur_khan_war_stomp", "", "centaur_khan_war_stomp", "centaur_khan_endurance_aura"})
                ):toEqual({"centaur_khan_war_stomp", "centaur_khan_endurance_aura"})
            end
        )
        it(
            nil,
            "selects every current ability whose name belongs to the latest Devour target",
            function()
                expect(
                    nil,
                    selectTrackedDevourAbilityEntityIndexes(nil, {"centaur_khan_war_stomp", "centaur_khan_endurance_aura"}, {{name = "lottery_spell", entityIndex = 10}, {name = "centaur_khan_war_stomp", entityIndex = 21}, {name = "centaur_khan_endurance_aura", entityIndex = 22}})
                ):toEqual({21, 22})
            end
        )
        it(
            nil,
            "keeps selecting a same-name ability even when Devour reuses its existing handle",
            function()
                expect(
                    nil,
                    selectTrackedDevourAbilityEntityIndexes(nil, {"ogre_bruiser_ogre_smash"}, {{name = "ogre_bruiser_ogre_smash", entityIndex = 40}})
                ):toEqual({40})
            end
        )
        it(
            nil,
            "deduplicates entity indexes and ignores unrelated abilities",
            function()
                expect(
                    nil,
                    selectTrackedDevourAbilityEntityIndexes(nil, {"satyr_hellcaller_shockwave"}, {{name = "satyr_hellcaller_shockwave", entityIndex = 50}, {name = "satyr_hellcaller_shockwave", entityIndex = 50}, {name = "unrelated_new_spell", entityIndex = 51}})
                ):toEqual({50})
            end
        )
    end
)
describe(
    nil,
    "getDevourAbilityHighestDeclaredLevel",
    function()
        it(
            nil,
            "uses the longest declared AbilityValues level list when native MaxLevel is only one",
            function()
                expect(
                    nil,
                    getDevourAbilityHighestDeclaredLevel(nil, {MaxLevel = "1", AbilityValues = {magic_resistance = {value = "10 12 14 16"}, aura_radius = "1200"}})
                ):toBe(4)
            end
        )
        it(
            nil,
            "keeps the declared MaxLevel when it is already higher than the special-value lists",
            function()
                expect(
                    nil,
                    getDevourAbilityHighestDeclaredLevel(nil, {MaxLevel = 5, AbilityValues = {damage = "80 95 110 125"}})
                ):toBe(5)
            end
        )
        it(
            nil,
            "falls back to one for missing or malformed native KV",
            function()
                expect(
                    nil,
                    getDevourAbilityHighestDeclaredLevel(nil, nil)
                ):toBe(1)
                expect(
                    nil,
                    getDevourAbilityHighestDeclaredLevel(nil, {MaxLevel = "bad"})
                ):toBe(1)
            end
        )
    end
)
return ____exports
