--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 变羊：UNIT_TARGET / ENEMY / HERO。
-- 
-- 对任意可见敌方英雄施放，不加额外限制。
____exports.SPECS = {{abilityName = "lion_voodoo", targetSide = TargetSide.EnemyHero, control = true, condition = {target = {unitCondition = {notActionable = true}}}}}
return ____exports
