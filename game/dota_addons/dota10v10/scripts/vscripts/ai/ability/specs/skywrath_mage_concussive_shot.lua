--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 天怒法师 - 震荡光弹：NO_TARGET，自动打最近的敌方英雄。
-- 
-- 范围内没有英雄时会打到小兵，所以要求范围内有敌方英雄。
____exports.SPECS = {{abilityName = "skywrath_mage_concussive_shot", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "launch_radius"}}}}
return ____exports
