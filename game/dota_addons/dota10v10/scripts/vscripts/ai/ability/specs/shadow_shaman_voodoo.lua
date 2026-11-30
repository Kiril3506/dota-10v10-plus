--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 暗影萨满 - 妖术：UNIT_TARGET / ENEMY / HERO | BASIC。
-- 
-- 跳过已被控制的目标，避免在眩晕/变形等状态下浪费变羊。
____exports.SPECS = {{abilityName = "shadow_shaman_voodoo", targetSide = TargetSide.EnemyHero, control = true, condition = {target = {unitCondition = {notActionable = true}}}}}
return ____exports
