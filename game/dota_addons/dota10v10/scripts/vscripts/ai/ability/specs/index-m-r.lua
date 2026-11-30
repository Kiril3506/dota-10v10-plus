--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____medusa_gorgon_grasp = require("ai.ability.specs.medusa_gorgon_grasp")
local medusaGorgonGrasp = ____medusa_gorgon_grasp.SPECS
local ____medusa_mystic_snake = require("ai.ability.specs.medusa_mystic_snake")
local medusaMysticSnake = ____medusa_mystic_snake.SPECS
local ____medusa_split_shot = require("ai.ability.specs.medusa_split_shot")
local medusaSplitShot = ____medusa_split_shot.SPECS
local ____medusa_stone_gaze = require("ai.ability.specs.medusa_stone_gaze")
local medusaStoneGaze = ____medusa_stone_gaze.SPECS
local ____miku_dance = require("ai.ability.specs.miku_dance")
local mikuDance = ____miku_dance.SPECS
local ____miku_hadouken = require("ai.ability.specs.miku_hadouken")
local mikuHadouken = ____miku_hadouken.SPECS
local ____necrolyte_death_pulse = require("ai.ability.specs.necrolyte_death_pulse")
local necrolyteDeathPulse = ____necrolyte_death_pulse.SPECS
local ____necrolyte_death_seeker = require("ai.ability.specs.necrolyte_death_seeker")
local necrolyteDeathSeeker = ____necrolyte_death_seeker.SPECS
local ____necrolyte_ghost_shroud = require("ai.ability.specs.necrolyte_ghost_shroud")
local necrolyteGhostShroud = ____necrolyte_ghost_shroud.SPECS
local ____necrolyte_reapers_scythe = require("ai.ability.specs.necrolyte_reapers_scythe")
local necrolyteReapersScythe = ____necrolyte_reapers_scythe.SPECS
local ____nevermore_frenzy = require("ai.ability.specs.nevermore_frenzy")
local nevermoreFrenzy = ____nevermore_frenzy.SPECS
local ____nevermore_requiem = require("ai.ability.specs.nevermore_requiem")
local nevermoreRequiem = ____nevermore_requiem.SPECS
local ____nevermore_shadowraze1 = require("ai.ability.specs.nevermore_shadowraze1")
local nevermoreShadowraze1 = ____nevermore_shadowraze1.SPECS
local ____nevermore_shadowraze2 = require("ai.ability.specs.nevermore_shadowraze2")
local nevermoreShadowraze2 = ____nevermore_shadowraze2.SPECS
local ____nevermore_shadowraze3 = require("ai.ability.specs.nevermore_shadowraze3")
local nevermoreShadowraze3 = ____nevermore_shadowraze3.SPECS
local ____ogre_magi_bloodlust = require("ai.ability.specs.ogre_magi_bloodlust")
local ogreMagiBloodlust = ____ogre_magi_bloodlust.SPECS
local ____ogre_magi_fireblast = require("ai.ability.specs.ogre_magi_fireblast")
local ogreMagiFireblast = ____ogre_magi_fireblast.SPECS
local ____ogre_magi_ignite = require("ai.ability.specs.ogre_magi_ignite")
local ogreMagiIgnite = ____ogre_magi_ignite.SPECS
local ____ogre_magi_smash = require("ai.ability.specs.ogre_magi_smash")
local ogreMagiSmash = ____ogre_magi_smash.SPECS
local ____ogre_magi_unrefined_fireblast = require("ai.ability.specs.ogre_magi_unrefined_fireblast")
local ogreMagiUnrefinedFireblast = ____ogre_magi_unrefined_fireblast.SPECS
local ____omniknight_angelic_flight = require("ai.ability.specs.omniknight_angelic_flight")
local omniknightAngelicFlight = ____omniknight_angelic_flight.SPECS
local ____omniknight_guardian_angel = require("ai.ability.specs.omniknight_guardian_angel")
local omniknightGuardianAngel = ____omniknight_guardian_angel.SPECS
local ____omniknight_hammer_of_purity = require("ai.ability.specs.omniknight_hammer_of_purity")
local omniknightHammerOfPurity = ____omniknight_hammer_of_purity.SPECS
local ____omniknight_martyr = require("ai.ability.specs.omniknight_martyr")
local omniknightMartyr = ____omniknight_martyr.SPECS
local ____omniknight_purification = require("ai.ability.specs.omniknight_purification")
local omniknightPurification = ____omniknight_purification.SPECS
local ____oracle_false_promise = require("ai.ability.specs.oracle_false_promise")
local oracleFalsePromise = ____oracle_false_promise.SPECS
local ____oracle_fates_edict = require("ai.ability.specs.oracle_fates_edict")
local oracleFatesEdict = ____oracle_fates_edict.SPECS
local ____oracle_fortunes_end = require("ai.ability.specs.oracle_fortunes_end")
local oracleFortunesEnd = ____oracle_fortunes_end.SPECS
local ____oracle_purifying_flames = require("ai.ability.specs.oracle_purifying_flames")
local oraclePurifyingFlames = ____oracle_purifying_flames.SPECS
local ____phantom_assassin_blur = require("ai.ability.specs.phantom_assassin_blur")
local phantomAssassinBlur = ____phantom_assassin_blur.SPECS
local ____phantom_assassin_fan_of_knives = require("ai.ability.specs.phantom_assassin_fan_of_knives")
local phantomAssassinFanOfKnives = ____phantom_assassin_fan_of_knives.SPECS
local ____phantom_assassin_phantom_strike = require("ai.ability.specs.phantom_assassin_phantom_strike")
local phantomAssassinPhantomStrike = ____phantom_assassin_phantom_strike.SPECS
local ____pudge_dismember = require("ai.ability.specs.pudge_dismember")
local pudgeDismember = ____pudge_dismember.SPECS
local ____pudge_flesh_heap = require("ai.ability.specs.pudge_flesh_heap")
local pudgeFleshHeap = ____pudge_flesh_heap.SPECS
local ____pudge_rot = require("ai.ability.specs.pudge_rot")
local pudgeRot = ____pudge_rot.SPECS
local ____razor_plasma_field = require("ai.ability.specs.razor_plasma_field")
local razorPlasmaField = ____razor_plasma_field.SPECS
local ____riki_blink_strike = require("ai.ability.specs.riki_blink_strike")
local rikiBlinkStrike = ____riki_blink_strike.SPECS
local ____riki_smoke_screen = require("ai.ability.specs.riki_smoke_screen")
local rikiSmokeScreen = ____riki_smoke_screen.SPECS
local ____riki_tricks_of_the_trade = require("ai.ability.specs.riki_tricks_of_the_trade")
local rikiTricksOfTheTrade = ____riki_tricks_of_the_trade.SPECS
function ____exports.registerAbilitySpecsMToR(self)
    AbilityRegistry:registerAll(medusaGorgonGrasp)
    AbilityRegistry:registerAll(medusaMysticSnake)
    AbilityRegistry:registerAll(medusaSplitShot)
    AbilityRegistry:registerAll(medusaStoneGaze)
    AbilityRegistry:registerAll(mikuDance)
    AbilityRegistry:registerAll(mikuHadouken)
    AbilityRegistry:registerAll(necrolyteDeathPulse)
    AbilityRegistry:registerAll(necrolyteDeathSeeker)
    AbilityRegistry:registerAll(necrolyteGhostShroud)
    AbilityRegistry:registerAll(necrolyteReapersScythe)
    AbilityRegistry:registerAll(nevermoreFrenzy)
    AbilityRegistry:registerAll(nevermoreRequiem)
    AbilityRegistry:registerAll(nevermoreShadowraze1)
    AbilityRegistry:registerAll(nevermoreShadowraze2)
    AbilityRegistry:registerAll(nevermoreShadowraze3)
    AbilityRegistry:registerAll(ogreMagiBloodlust)
    AbilityRegistry:registerAll(ogreMagiFireblast)
    AbilityRegistry:registerAll(ogreMagiIgnite)
    AbilityRegistry:registerAll(ogreMagiSmash)
    AbilityRegistry:registerAll(ogreMagiUnrefinedFireblast)
    AbilityRegistry:registerAll(omniknightAngelicFlight)
    AbilityRegistry:registerAll(omniknightGuardianAngel)
    AbilityRegistry:registerAll(omniknightHammerOfPurity)
    AbilityRegistry:registerAll(omniknightMartyr)
    AbilityRegistry:registerAll(omniknightPurification)
    AbilityRegistry:registerAll(oracleFalsePromise)
    AbilityRegistry:registerAll(oracleFatesEdict)
    AbilityRegistry:registerAll(oracleFortunesEnd)
    AbilityRegistry:registerAll(oraclePurifyingFlames)
    AbilityRegistry:registerAll(phantomAssassinBlur)
    AbilityRegistry:registerAll(phantomAssassinFanOfKnives)
    AbilityRegistry:registerAll(phantomAssassinPhantomStrike)
    AbilityRegistry:registerAll(pudgeDismember)
    AbilityRegistry:registerAll(pudgeFleshHeap)
    AbilityRegistry:registerAll(pudgeRot)
    AbilityRegistry:registerAll(razorPlasmaField)
    AbilityRegistry:registerAll(rikiBlinkStrike)
    AbilityRegistry:registerAll(rikiSmokeScreen)
    AbilityRegistry:registerAll(rikiTricksOfTheTrade)
end
return ____exports
