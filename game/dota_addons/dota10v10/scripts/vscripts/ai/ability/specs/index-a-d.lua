--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dregistry = require("ai.ability.ability-registry")
local AbilityRegistry = ____ability_2Dregistry.AbilityRegistry
local ____abaddon_aphotic_shield = require("ai.ability.specs.abaddon_aphotic_shield")
local abaddonAphoticShield = ____abaddon_aphotic_shield.SPECS
local ____abaddon_borrowed_time = require("ai.ability.specs.abaddon_borrowed_time")
local abaddonBorrowedTime = ____abaddon_borrowed_time.SPECS
local ____abaddon_death_coil = require("ai.ability.specs.abaddon_death_coil")
local abaddonDeathCoil = ____abaddon_death_coil.SPECS
local ____ancient_apparition_chilling_touch = require("ai.ability.specs.ancient_apparition_chilling_touch")
local ancientApparitionChillingTouch = ____ancient_apparition_chilling_touch.SPECS
local ____axe_battle_hunger = require("ai.ability.specs.axe_battle_hunger")
local axeBattleHunger = ____axe_battle_hunger.SPECS
local ____axe_berserkers_call = require("ai.ability.specs.axe_berserkers_call")
local axeBerserkersCall = ____axe_berserkers_call.SPECS
local ____axe_culling_blade = require("ai.ability.specs.axe_culling_blade")
local axeCullingBlade = ____axe_culling_blade.SPECS
local ____bane_fiends_grip = require("ai.ability.specs.bane_fiends_grip")
local baneFiendsGrip = ____bane_fiends_grip.SPECS
local ____bane_nightmare = require("ai.ability.specs.bane_nightmare")
local baneNightmare = ____bane_nightmare.SPECS
local ____bloodseeker_blood_bath = require("ai.ability.specs.bloodseeker_blood_bath")
local bloodseekerBloodBath = ____bloodseeker_blood_bath.SPECS
local ____bloodseeker_bloodrage = require("ai.ability.specs.bloodseeker_bloodrage")
local bloodseekerBloodrage = ____bloodseeker_bloodrage.SPECS
local ____bloodseeker_rupture = require("ai.ability.specs.bloodseeker_rupture")
local bloodseekerRupture = ____bloodseeker_rupture.SPECS
local ____bounty_hunter_jinada = require("ai.ability.specs.bounty_hunter_jinada")
local bountyHunterJinada = ____bounty_hunter_jinada.SPECS
local ____bounty_hunter_track = require("ai.ability.specs.bounty_hunter_track")
local bountyHunterTrack = ____bounty_hunter_track.SPECS
local ____bounty_hunter_wind_walk = require("ai.ability.specs.bounty_hunter_wind_walk")
local bountyHunterWindWalk = ____bounty_hunter_wind_walk.SPECS
local ____bristleback_quill_spray = require("ai.ability.specs.bristleback_quill_spray")
local bristlebackQuillSpray = ____bristleback_quill_spray.SPECS
local ____chibi_hit = require("ai.ability.specs.chibi_hit")
local chibiHit = ____chibi_hit.SPECS
local ____chibi_monster = require("ai.ability.specs.chibi_monster")
local chibiMonster = ____chibi_monster.SPECS
local ____crystal_maiden_crystal_nova = require("ai.ability.specs.crystal_maiden_crystal_nova")
local crystalMaidenCrystalNova = ____crystal_maiden_crystal_nova.SPECS
local ____crystal_maiden_freezing_field = require("ai.ability.specs.crystal_maiden_freezing_field")
local crystalMaidenFreezingField = ____crystal_maiden_freezing_field.SPECS
local ____crystal_maiden_frostbite = require("ai.ability.specs.crystal_maiden_frostbite")
local crystalMaidenFrostbite = ____crystal_maiden_frostbite.SPECS
local ____dazzle_poison_touch = require("ai.ability.specs.dazzle_poison_touch")
local dazzlePoisonTouch = ____dazzle_poison_touch.SPECS
local ____dazzle_shadow_wave = require("ai.ability.specs.dazzle_shadow_wave")
local dazzleShadowWave = ____dazzle_shadow_wave.SPECS
local ____dazzle_shallow_grave = require("ai.ability.specs.dazzle_shallow_grave")
local dazzleShallowGrave = ____dazzle_shallow_grave.SPECS
local ____death_prophet_carrion_swarm = require("ai.ability.specs.death_prophet_carrion_swarm")
local deathProphetCarrionSwarm = ____death_prophet_carrion_swarm.SPECS
local ____death_prophet_exorcism = require("ai.ability.specs.death_prophet_exorcism")
local deathProphetExorcism = ____death_prophet_exorcism.SPECS
local ____death_prophet_spirit_siphon = require("ai.ability.specs.death_prophet_spirit_siphon")
local deathProphetSpiritSiphon = ____death_prophet_spirit_siphon.SPECS
local ____doom_bringer_infernal_blade = require("ai.ability.specs.doom_bringer_infernal_blade")
local doomBringerInfernalBlade = ____doom_bringer_infernal_blade.SPECS
local ____dragon_knight_breathe_fire = require("ai.ability.specs.dragon_knight_breathe_fire")
local dragonKnightBreatheFire = ____dragon_knight_breathe_fire.SPECS
local ____dragon_knight_dragon_tail = require("ai.ability.specs.dragon_knight_dragon_tail")
local dragonKnightDragonTail = ____dragon_knight_dragon_tail.SPECS
local ____dragon_knight_elder_dragon_form = require("ai.ability.specs.dragon_knight_elder_dragon_form")
local dragonKnightElderDragonForm = ____dragon_knight_elder_dragon_form.SPECS
local ____dragon_knight_fireball = require("ai.ability.specs.dragon_knight_fireball")
local dragonKnightFireball = ____dragon_knight_fireball.SPECS
local ____drow_ranger_frost_arrows = require("ai.ability.specs.drow_ranger_frost_arrows")
local drowRangerFrostArrows = ____drow_ranger_frost_arrows.SPECS
local ____drow_ranger_glacier = require("ai.ability.specs.drow_ranger_glacier")
local drowRangerGlacier = ____drow_ranger_glacier.SPECS
local ____drow_ranger_multishot = require("ai.ability.specs.drow_ranger_multishot")
local drowRangerMultishot = ____drow_ranger_multishot.SPECS
local ____drow_ranger_wave_of_silence = require("ai.ability.specs.drow_ranger_wave_of_silence")
local drowRangerWaveOfSilence = ____drow_ranger_wave_of_silence.SPECS
function ____exports.registerAbilitySpecsAToD(self)
    AbilityRegistry:registerAll(abaddonAphoticShield)
    AbilityRegistry:registerAll(abaddonBorrowedTime)
    AbilityRegistry:registerAll(abaddonDeathCoil)
    AbilityRegistry:registerAll(ancientApparitionChillingTouch)
    AbilityRegistry:registerAll(axeBattleHunger)
    AbilityRegistry:registerAll(axeBerserkersCall)
    AbilityRegistry:registerAll(axeCullingBlade)
    AbilityRegistry:registerAll(baneFiendsGrip)
    AbilityRegistry:registerAll(baneNightmare)
    AbilityRegistry:registerAll(bloodseekerBloodBath)
    AbilityRegistry:registerAll(bloodseekerBloodrage)
    AbilityRegistry:registerAll(bloodseekerRupture)
    AbilityRegistry:registerAll(bountyHunterJinada)
    AbilityRegistry:registerAll(bountyHunterTrack)
    AbilityRegistry:registerAll(bountyHunterWindWalk)
    AbilityRegistry:registerAll(bristlebackQuillSpray)
    AbilityRegistry:registerAll(chibiHit)
    AbilityRegistry:registerAll(chibiMonster)
    AbilityRegistry:registerAll(crystalMaidenCrystalNova)
    AbilityRegistry:registerAll(crystalMaidenFreezingField)
    AbilityRegistry:registerAll(crystalMaidenFrostbite)
    AbilityRegistry:registerAll(dazzlePoisonTouch)
    AbilityRegistry:registerAll(dazzleShadowWave)
    AbilityRegistry:registerAll(dazzleShallowGrave)
    AbilityRegistry:registerAll(deathProphetCarrionSwarm)
    AbilityRegistry:registerAll(deathProphetExorcism)
    AbilityRegistry:registerAll(deathProphetSpiritSiphon)
    AbilityRegistry:registerAll(doomBringerInfernalBlade)
    AbilityRegistry:registerAll(dragonKnightBreatheFire)
    AbilityRegistry:registerAll(dragonKnightDragonTail)
    AbilityRegistry:registerAll(dragonKnightElderDragonForm)
    AbilityRegistry:registerAll(dragonKnightFireball)
    AbilityRegistry:registerAll(drowRangerFrostArrows)
    AbilityRegistry:registerAll(drowRangerGlacier)
    AbilityRegistry:registerAll(drowRangerMultishot)
    AbilityRegistry:registerAll(drowRangerWaveOfSilence)
end
return ____exports
