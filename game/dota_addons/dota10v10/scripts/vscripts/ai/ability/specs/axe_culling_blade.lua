--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____dragon_2Dwish_2Dfilter = require("modules.filter.dragon-wish-filter")
local AEON_DISK_BUFF = ____dragon_2Dwish_2Dfilter.AEON_DISK_BUFF
local IMMORTALITY_MODIFIER = ____dragon_2Dwish_2Dfilter.IMMORTALITY_MODIFIER
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 淘汰之刃：UNIT_TARGET / ENEMY / HERO，可无视魔法免疫（KV 含 MAGIC_IMMUNE_ENEMIES）。
-- 
-- 仅在敌方英雄血量 ≤ 当前等级 damage（含天赋 + 法术强度加成）时施放，确保一击必杀。
____exports.SPECS = {{abilityName = "axe_culling_blade", targetSide = TargetSide.EnemyHero, condition = {target = {unitCondition = {healthAbilityValue = {key = "damage", lte = true, includeSpellAmp = true}, noModifier = {IMMORTALITY_MODIFIER, AEON_DISK_BUFF}}}}}}
return ____exports
