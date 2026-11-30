--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 战争饥渴：DOTA_ABILITY_BEHAVIOR_UNIT_TARGET / ENEMY / HERO | BASIC，不穿魔法免疫。
-- 
-- 无额外条件，施法范围内第一个可见敌方英雄即施放。
____exports.SPECS = {{abilityName = "axe_battle_hunger", targetSide = TargetSide.EnemyHero}}
return ____exports
