--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 环月：受伤且有敌人进入飞刃碰撞范围时施放。
____exports.SPECS = {{abilityName = "luna_lunar_orbit", targetSide = TargetSide.EnemyHero, condition = {target = {rangeFromAbilityValue = "rotating_glaives_hit_radius"}, self = {unitCondition = {healthPercent = {lte = 95}}}}}}
return ____exports
