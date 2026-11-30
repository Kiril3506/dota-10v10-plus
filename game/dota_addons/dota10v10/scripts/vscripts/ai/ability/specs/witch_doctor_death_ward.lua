--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 巫医 - 死亡守卫：POINT | CHANNELLED。
-- 
-- 引导会被打断、目标会走出守卫射程，要有队友在且目标跑不动才放。
____exports.SPECS = {{abilityName = "witch_doctor_death_ward", targetSide = TargetSide.EnemyHero, condition = {self = {allyHeroInRange = 1200}, target = {unitCondition = {disabled = "movement"}}}}}
return ____exports
