local ____lualib = require("lualib_bundle")
local __TS__ArrayFilter = ____lualib.__TS__ArrayFilter
local ____exports = {}
local ____awaken_2Dconfig = require("modules.awaken.awaken-config")
local ABILITY_REPLACEMENTS = ____awaken_2Dconfig.ABILITY_REPLACEMENTS
local getAwakenHeroNames = ____awaken_2Dconfig.getAwakenHeroNames
describe(
    nil,
    "Abaddon awakening configuration",
    function()
        it(
            nil,
            "grants only the scripted Quickening awakening ability",
            function()
                local replacements = __TS__ArrayFilter(
                    ABILITY_REPLACEMENTS,
                    function(____, ____bindingPattern0)
                        local heroName
                        heroName = ____bindingPattern0.heroName
                        return heroName == "npc_dota_hero_abaddon"
                    end
                )
                expect(nil, replacements):toEqual({{heroName = "npc_dota_hero_abaddon", newAbility = "special_bonus_unique_abaddon_quickening_awaken", newLevel = 1}})
                expect(
                    nil,
                    __TS__ArrayFilter(
                        getAwakenHeroNames(nil),
                        function(____, heroName) return heroName == "npc_dota_hero_abaddon" end
                    )
                ):toHaveLength(1)
            end
        )
    end
)
return ____exports
