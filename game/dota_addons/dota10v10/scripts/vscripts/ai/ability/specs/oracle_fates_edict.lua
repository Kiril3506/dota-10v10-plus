--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 神谕者 - 命运敕令：UNIT_TARGET，敌我都能放。
-- 
-- 只给交战中残血的队友挡法术伤害，之后可以接涤罪之焰纯治疗；不对敌人放。
____exports.SPECS = {{abilityName = "oracle_fates_edict", targetSide = TargetSide.FriendlyHero, condition = {self = {enemyHeroInRange = 1200}, target = {unitCondition = {healthPercent = {lte = 40}, noModifier = {"modifier_oracle_fates_edict"}}}}}}
return ____exports
