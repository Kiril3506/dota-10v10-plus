--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 水晶室女 - 极寒领域：NO_TARGET | CHANNELLED。
-- 
-- 引导期间站桩，有队友在才护得住并把敌人留在圈里。
____exports.SPECS = {{abilityName = "crystal_maiden_freezing_field", targetSide = TargetSide.EnemyHero, condition = {self = {allyHeroInRange = 1200}, target = {rangeFromAbilityValue = "radius"}}}}
return ____exports
