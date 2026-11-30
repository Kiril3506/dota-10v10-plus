--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____sandking_burrowstrike = require("ai.ability.specs.sandking_burrowstrike")
local sandkingBurrowstrike = ____sandking_burrowstrike.SPECS
local ____sandking_epicenter = require("ai.ability.specs.sandking_epicenter")
local sandkingEpicenter = ____sandking_epicenter.SPECS
local ____sandking_sand_storm = require("ai.ability.specs.sandking_sand_storm")
local sandkingSandStorm = ____sandking_sand_storm.SPECS
local ____sandking_scorpion_strike = require("ai.ability.specs.sandking_scorpion_strike")
local sandkingScorpionStrike = ____sandking_scorpion_strike.SPECS
local ____shadow_shaman_ether_shock = require("ai.ability.specs.shadow_shaman_ether_shock")
local shadowShamanEtherShock = ____shadow_shaman_ether_shock.SPECS
local ____shadow_shaman_mass_serpent_ward = require("ai.ability.specs.shadow_shaman_mass_serpent_ward")
local shadowShamanMassSerpentWard = ____shadow_shaman_mass_serpent_ward.SPECS
local ____shadow_shaman_shackles = require("ai.ability.specs.shadow_shaman_shackles")
local shadowShamanShackles = ____shadow_shaman_shackles.SPECS
local ____shadow_shaman_urnaconda = require("ai.ability.specs.shadow_shaman_urnaconda")
local shadowShamanUrnaconda = ____shadow_shaman_urnaconda.SPECS
local ____shadow_shaman_voodoo = require("ai.ability.specs.shadow_shaman_voodoo")
local shadowShamanVoodoo = ____shadow_shaman_voodoo.SPECS
local ____silencer_glaives_of_wisdom = require("ai.ability.specs.silencer_glaives_of_wisdom")
local silencerGlaivesOfWisdom = ____silencer_glaives_of_wisdom.SPECS
local ____skeleton_king_hellfire_blast = require("ai.ability.specs.skeleton_king_hellfire_blast")
local skeletonKingHellfireBlast = ____skeleton_king_hellfire_blast.SPECS
local ____skywrath_mage_concussive_shot = require("ai.ability.specs.skywrath_mage_concussive_shot")
local skywrathMageConcussiveShot = ____skywrath_mage_concussive_shot.SPECS
local ____skywrath_mage_mystic_flare = require("ai.ability.specs.skywrath_mage_mystic_flare")
local skywrathMageMysticFlare = ____skywrath_mage_mystic_flare.SPECS
local ____slark_saltwater_shiv = require("ai.ability.specs.slark_saltwater_shiv")
local slarkSaltwaterShiv = ____slark_saltwater_shiv.SPECS
local ____sniper_assassinate = require("ai.ability.specs.sniper_assassinate")
local sniperAssassinate = ____sniper_assassinate.SPECS
local ____sniper_shrapnel = require("ai.ability.specs.sniper_shrapnel")
local sniperShrapnel = ____sniper_shrapnel.SPECS
local ____sniper_take_aim = require("ai.ability.specs.sniper_take_aim")
local sniperTakeAim = ____sniper_take_aim.SPECS
local ____spectre_spectral_dagger = require("ai.ability.specs.spectre_spectral_dagger")
local spectreSpectralDagger = ____spectre_spectral_dagger.SPECS
local ____sven_gods_strength = require("ai.ability.specs.sven_gods_strength")
local svenGodsStrength = ____sven_gods_strength.SPECS
local ____sven_warcry = require("ai.ability.specs.sven_warcry")
local svenWarcry = ____sven_warcry.SPECS
local ____tinker_deploy_turrets = require("ai.ability.specs.tinker_deploy_turrets")
local tinkerDeployTurrets = ____tinker_deploy_turrets.SPECS
local ____tinker_laser = require("ai.ability.specs.tinker_laser")
local tinkerLaser = ____tinker_laser.SPECS
local ____tinker_march_of_the_machines = require("ai.ability.specs.tinker_march_of_the_machines")
local tinkerMarchOfTheMachines = ____tinker_march_of_the_machines.SPECS
local ____tinker_rearm_lua = require("ai.ability.specs.tinker_rearm_lua")
local tinkerRearmLua = ____tinker_rearm_lua.SPECS
local ____tinker_warp_grenade = require("ai.ability.specs.tinker_warp_grenade")
local tinkerWarpGrenade = ____tinker_warp_grenade.SPECS
local ____tiny_avalanche = require("ai.ability.specs.tiny_avalanche")
local tinyAvalanche = ____tiny_avalanche.SPECS
local ____tiny_toss = require("ai.ability.specs.tiny_toss")
local tinyToss = ____tiny_toss.SPECS
local ____tiny_tree_grab = require("ai.ability.specs.tiny_tree_grab")
local tinyTreeGrab = ____tiny_tree_grab.SPECS
local ____tusk_walrus_punch = require("ai.ability.specs.tusk_walrus_punch")
local tuskWalrusPunch = ____tusk_walrus_punch.SPECS
local ____vengefulspirit_nether_swap = require("ai.ability.specs.vengefulspirit_nether_swap")
local vengefulspiritNetherSwap = ____vengefulspirit_nether_swap.SPECS
local ____vengefulspirit_wave_of_terror = require("ai.ability.specs.vengefulspirit_wave_of_terror")
local vengefulspiritWaveOfTerror = ____vengefulspirit_wave_of_terror.SPECS
local ____venomancer_venomous_gale = require("ai.ability.specs.venomancer_venomous_gale")
local venomancerVenomousGale = ____venomancer_venomous_gale.SPECS
local ____viper_nethertoxin = require("ai.ability.specs.viper_nethertoxin")
local viperNethertoxin = ____viper_nethertoxin.SPECS
local ____viper_nose_dive = require("ai.ability.specs.viper_nose_dive")
local viperNoseDive = ____viper_nose_dive.SPECS
local ____viper_poison_attack = require("ai.ability.specs.viper_poison_attack")
local viperPoisonAttack = ____viper_poison_attack.SPECS
local ____viper_viper_strike = require("ai.ability.specs.viper_viper_strike")
local viperViperStrike = ____viper_viper_strike.SPECS
local ____warlock_rain_of_chaos = require("ai.ability.specs.warlock_rain_of_chaos")
local warlockRainOfChaos = ____warlock_rain_of_chaos.SPECS
local ____warlock_upheaval = require("ai.ability.specs.warlock_upheaval")
local warlockUpheaval = ____warlock_upheaval.SPECS
local ____windrunner_focusfire = require("ai.ability.specs.windrunner_focusfire")
local windrunnerFocusfire = ____windrunner_focusfire.SPECS
local ____windrunner_powershot = require("ai.ability.specs.windrunner_powershot")
local windrunnerPowershot = ____windrunner_powershot.SPECS
local ____windrunner_whirlwind_custom = require("ai.ability.specs.windrunner_whirlwind_custom")
local windrunnerWhirlwindCustom = ____windrunner_whirlwind_custom.SPECS
local ____windrunner_windrun = require("ai.ability.specs.windrunner_windrun")
local windrunnerWindrun = ____windrunner_windrun.SPECS
local ____winter_wyvern_arctic_burn = require("ai.ability.specs.winter_wyvern_arctic_burn")
local winterWyvernArcticBurn = ____winter_wyvern_arctic_burn.SPECS
local ____winter_wyvern_splinter_blast = require("ai.ability.specs.winter_wyvern_splinter_blast")
local winterWyvernSplinterBlast = ____winter_wyvern_splinter_blast.SPECS
local ____witch_doctor_death_ward = require("ai.ability.specs.witch_doctor_death_ward")
local witchDoctorDeathWard = ____witch_doctor_death_ward.SPECS
local ____witch_doctor_paralyzing_cask = require("ai.ability.specs.witch_doctor_paralyzing_cask")
local witchDoctorParalyzingCask = ____witch_doctor_paralyzing_cask.SPECS
local ____witch_doctor_voodoo_restoration = require("ai.ability.specs.witch_doctor_voodoo_restoration")
local witchDoctorVoodooRestoration = ____witch_doctor_voodoo_restoration.SPECS
local ____witch_doctor_voodoo_switcheroo = require("ai.ability.specs.witch_doctor_voodoo_switcheroo")
local witchDoctorVoodooSwitcheroo = ____witch_doctor_voodoo_switcheroo.SPECS
local ____zuus_arc_lightning = require("ai.ability.specs.zuus_arc_lightning")
local zuusArcLightning = ____zuus_arc_lightning.SPECS
local ____zuus_cloud = require("ai.ability.specs.zuus_cloud")
local zuusCloud = ____zuus_cloud.SPECS
local ____zuus_heavenly_jump = require("ai.ability.specs.zuus_heavenly_jump")
local zuusHeavenlyJump = ____zuus_heavenly_jump.SPECS
local ____zuus_lightning_bolt = require("ai.ability.specs.zuus_lightning_bolt")
local zuusLightningBolt = ____zuus_lightning_bolt.SPECS
local ____zuus_thundergods_wrath = require("ai.ability.specs.zuus_thundergods_wrath")
local zuusThundergodsWrath = ____zuus_thundergods_wrath.SPECS
function ____exports.registerAbilitySpecsSToZ(self)
    AbilityRegistry:registerAll(sandkingBurrowstrike)
    AbilityRegistry:registerAll(sandkingEpicenter)
    AbilityRegistry:registerAll(sandkingSandStorm)
    AbilityRegistry:registerAll(sandkingScorpionStrike)
    AbilityRegistry:registerAll(shadowShamanEtherShock)
    AbilityRegistry:registerAll(shadowShamanMassSerpentWard)
    AbilityRegistry:registerAll(shadowShamanShackles)
    AbilityRegistry:registerAll(shadowShamanUrnaconda)
    AbilityRegistry:registerAll(shadowShamanVoodoo)
    AbilityRegistry:registerAll(silencerGlaivesOfWisdom)
    AbilityRegistry:registerAll(skeletonKingHellfireBlast)
    AbilityRegistry:registerAll(skywrathMageConcussiveShot)
    AbilityRegistry:registerAll(skywrathMageMysticFlare)
    AbilityRegistry:registerAll(slarkSaltwaterShiv)
    AbilityRegistry:registerAll(sniperAssassinate)
    AbilityRegistry:registerAll(sniperShrapnel)
    AbilityRegistry:registerAll(sniperTakeAim)
    AbilityRegistry:registerAll(spectreSpectralDagger)
    AbilityRegistry:registerAll(svenGodsStrength)
    AbilityRegistry:registerAll(svenWarcry)
    AbilityRegistry:registerAll(tinkerDeployTurrets)
    AbilityRegistry:registerAll(tinkerLaser)
    AbilityRegistry:registerAll(tinkerMarchOfTheMachines)
    AbilityRegistry:registerAll(tinkerRearmLua)
    AbilityRegistry:registerAll(tinkerWarpGrenade)
    AbilityRegistry:registerAll(tinyAvalanche)
    AbilityRegistry:registerAll(tinyToss)
    AbilityRegistry:registerAll(tinyTreeGrab)
    AbilityRegistry:registerAll(tuskWalrusPunch)
    AbilityRegistry:registerAll(vengefulspiritNetherSwap)
    AbilityRegistry:registerAll(vengefulspiritWaveOfTerror)
    AbilityRegistry:registerAll(venomancerVenomousGale)
    AbilityRegistry:registerAll(viperNethertoxin)
    AbilityRegistry:registerAll(viperNoseDive)
    AbilityRegistry:registerAll(viperPoisonAttack)
    AbilityRegistry:registerAll(viperViperStrike)
    AbilityRegistry:registerAll(warlockRainOfChaos)
    AbilityRegistry:registerAll(warlockUpheaval)
    AbilityRegistry:registerAll(windrunnerFocusfire)
    AbilityRegistry:registerAll(windrunnerPowershot)
    AbilityRegistry:registerAll(windrunnerWhirlwindCustom)
    AbilityRegistry:registerAll(windrunnerWindrun)
    AbilityRegistry:registerAll(winterWyvernArcticBurn)
    AbilityRegistry:registerAll(winterWyvernSplinterBlast)
    AbilityRegistry:registerAll(witchDoctorDeathWard)
    AbilityRegistry:registerAll(witchDoctorParalyzingCask)
    AbilityRegistry:registerAll(witchDoctorVoodooRestoration)
    AbilityRegistry:registerAll(witchDoctorVoodooSwitcheroo)
    AbilityRegistry:registerAll(zuusArcLightning)
    AbilityRegistry:registerAll(zuusCloud)
    AbilityRegistry:registerAll(zuusHeavenlyJump)
    AbilityRegistry:registerAll(zuusLightningBolt)
    AbilityRegistry:registerAll(zuusThundergodsWrath)
end
return ____exports
