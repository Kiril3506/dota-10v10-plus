--[[ Generated with https://github.com/TypeScriptToLua/TypeScriptToLua ]]
local ____exports = {}
local ____ability_2Dspec = require("ai.ability.ability-spec")
local TargetSide = ____ability_2Dspec.TargetSide
--- 斯温 - 神之力量：NO_TARGET 自身增益。
-- 
-- 近战，敌人靠近时开。
____exports.SPECS = {{abilityName = "sven_gods_strength", targetSide = TargetSide.EnemyHero, condition = {target = {range = {lte = 600}}}}}
return ____exports
